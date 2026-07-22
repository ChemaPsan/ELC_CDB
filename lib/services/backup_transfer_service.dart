import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:cryptography/cryptography.dart';

import '../data/database/local_storage_service.dart';
import 'catalog_image_service.dart';

class BackupTransferException implements Exception {
  final String code;

  const BackupTransferException(this.code);

  @override
  String toString() => code;
}

class BackupTransferService {
  static const backupVersion = '1.0.0';
  static const _appId = 'CDB';
  static const _format = 'cdb.encrypted.backup';
  static const _kdfIterations = 210000;

  const BackupTransferService();

  Future<Uint8List> createBackupBytes({
    required PersistedAppState state,
    required String password,
    required String appVersion,
  }) async {
    final cleanPassword = password.trim();
    if (cleanPassword.length < 4) {
      throw const BackupTransferException('weakPassword');
    }

    final payload = <String, dynamic>{
      'app': _appId,
      'backupVersion': backupVersion,
      'createdAt': DateTime.now().toIso8601String(),
      'appVersion': appVersion,
      'data': state.toJson(),
      'catalogImages': await _catalogImagesForBackup(state),
    };

    final plainBytes = utf8.encode(jsonEncode(payload));
    final compressedBytes = GZipEncoder().encode(plainBytes);
    if (compressedBytes == null) {
      throw const BackupTransferException('compressionFailed');
    }

    final salt = _secureRandomBytes(16);
    final nonce = _secureRandomBytes(12);
    final secretKey = await _deriveKey(cleanPassword, salt);
    final box = await AesGcm.with256bits().encrypt(
      compressedBytes,
      secretKey: secretKey,
      nonce: nonce,
    );

    final envelope = <String, dynamic>{
      'format': _format,
      'app': _appId,
      'backupVersion': backupVersion,
      'createdAt': payload['createdAt'],
      'kdf': {
        'algorithm': 'pbkdf2-hmac-sha256',
        'iterations': _kdfIterations,
        'salt': base64Encode(salt),
      },
      'cipher': {
        'algorithm': 'aes-256-gcm',
        'nonce': base64Encode(box.nonce),
        'mac': base64Encode(box.mac.bytes),
        'data': base64Encode(box.cipherText),
      },
    };

    return Uint8List.fromList(utf8.encode(jsonEncode(envelope)));
  }

  Future<PersistedAppState> restoreBackupBytes({
    required Uint8List bytes,
    required String password,
  }) async {
    final cleanPassword = password.trim();
    if (cleanPassword.isEmpty) {
      throw const BackupTransferException('passwordRequired');
    }

    try {
      final envelope = jsonDecode(utf8.decode(bytes));
      if (envelope is! Map) {
        throw const BackupTransferException('invalidFile');
      }

      final map = Map<String, dynamic>.from(envelope);
      if (map['format'] != _format || map['app'] != _appId) {
        throw const BackupTransferException('invalidFile');
      }
      if (map['backupVersion'] != backupVersion) {
        throw const BackupTransferException('unsupportedVersion');
      }

      final kdf = Map<String, dynamic>.from(map['kdf'] as Map);
      final cipher = Map<String, dynamic>.from(map['cipher'] as Map);
      final iterations = kdf['iterations'] as int? ?? 0;
      if (iterations != _kdfIterations) {
        throw const BackupTransferException('unsupportedVersion');
      }

      final salt = base64Decode(kdf['salt'] as String);
      final nonce = base64Decode(cipher['nonce'] as String);
      final mac = Mac(base64Decode(cipher['mac'] as String));
      final cipherText = base64Decode(cipher['data'] as String);
      final secretKey = await _deriveKey(cleanPassword, salt);
      final compressedBytes = await AesGcm.with256bits().decrypt(
        SecretBox(cipherText, nonce: nonce, mac: mac),
        secretKey: secretKey,
      );
      final plainBytes = GZipDecoder().decodeBytes(compressedBytes);
      final payload = jsonDecode(utf8.decode(plainBytes));
      if (payload is! Map) {
        throw const BackupTransferException('invalidFile');
      }

      final payloadMap = Map<String, dynamic>.from(payload);
      if (payloadMap['app'] != _appId ||
          payloadMap['backupVersion'] != backupVersion ||
          payloadMap['data'] is! Map) {
        throw const BackupTransferException('invalidFile');
      }

      final restoredState = PersistedAppState.fromJson(
        Map<String, dynamic>.from(payloadMap['data'] as Map),
      );
      final catalogImages = payloadMap['catalogImages'];
      if (catalogImages is Map) {
        return _restoreCatalogImages(
          restoredState,
          Map<String, dynamic>.from(catalogImages),
        );
      }

      return restoredState;
    } on BackupTransferException {
      rethrow;
    } on SecretBoxAuthenticationError {
      throw const BackupTransferException('wrongPassword');
    } on FormatException {
      throw const BackupTransferException('invalidFile');
    } catch (_) {
      throw const BackupTransferException('invalidFile');
    }
  }

  Future<SecretKey> _deriveKey(String password, List<int> salt) {
    return Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: _kdfIterations,
      bits: 256,
    ).deriveKey(secretKey: SecretKey(utf8.encode(password)), nonce: salt);
  }

  List<int> _secureRandomBytes(int length) {
    final random = Random.secure();
    return List<int>.generate(length, (_) => random.nextInt(256));
  }

  Future<Map<String, String>> _catalogImagesForBackup(
    PersistedAppState state,
  ) async {
    final images = <String, String>{};

    for (final item in state.catalogItems) {
      final imagePath = item.imagePath;
      if (imagePath == null || imagePath.isEmpty) continue;

      final file = File(imagePath);
      if (!await file.exists()) continue;

      images[item.id] = base64Encode(await file.readAsBytes());
    }

    return images;
  }

  Future<PersistedAppState> _restoreCatalogImages(
    PersistedAppState state,
    Map<String, dynamic> catalogImages,
  ) async {
    if (catalogImages.isEmpty) return state;

    final directory = await CatalogImageService.catalogImageDirectory();
    final restoredItems = <dynamic>[];

    for (final item in state.catalogItems) {
      final rawImage = catalogImages[item.id] as String?;
      if (rawImage == null || rawImage.isEmpty) {
        restoredItems.add(item.toJson());
        continue;
      }

      final bytes = base64Decode(rawImage);
      final file = File(
        '${directory.path}/catalog_${item.id}_${DateTime.now().microsecondsSinceEpoch}.jpg',
      );
      await file.writeAsBytes(bytes, flush: true);

      final json = item.toJson();
      json['imagePath'] = file.path;
      restoredItems.add(json);
    }

    final json = state.toJson();
    json['catalogItems'] = restoredItems;
    return PersistedAppState.fromJson(json);
  }
}
