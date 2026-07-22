import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppFeature {
  agenda,
  savings,
  receivables,
  sales,
  catalog,
  statements,
  backup,
}

class EntitlementService extends ChangeNotifier {
  EntitlementService();

  static const plusProductId = 'cdb_plus_lifetime';
  static const _plusUnlockedKey = 'cdb_plus_lifetime_unlocked';
  static const _debugPlusOverride = bool.fromEnvironment(
    'CDB_DEBUG_PLUS',
    defaultValue: false,
  );

  StreamSubscription<List<PurchaseDetails>>? _purchaseSubscription;
  ProductDetails? _plusProduct;
  bool _isInitialized = false;
  bool _isStoreAvailable = false;
  bool _isPlusUnlocked = false;
  bool _isLoading = false;
  bool _isPurchasing = false;
  String? _lastError;

  ProductDetails? get plusProduct => _plusProduct;
  bool get isInitialized => _isInitialized;
  bool get isStoreAvailable => _isStoreAvailable;
  bool get isPlusUnlocked => _isPlusUnlocked;
  bool get isLoading => _isLoading;
  bool get isPurchasing => _isPurchasing;
  String? get lastError => _lastError;
  String? get plusPrice => _plusProduct?.price;

  bool get _supportsInAppPurchase {
    if (kIsWeb) return false;

    return switch (defaultTargetPlatform) {
      TargetPlatform.android ||
      TargetPlatform.iOS ||
      TargetPlatform.macOS => true,
      TargetPlatform.fuchsia ||
      TargetPlatform.linux ||
      TargetPlatform.windows => false,
    };
  }

  InAppPurchase get _iap => InAppPurchase.instance;

  bool canUse(AppFeature feature) {
    return switch (feature) {
      AppFeature.agenda ||
      AppFeature.savings ||
      AppFeature.receivables ||
      AppFeature.sales ||
      AppFeature.catalog ||
      AppFeature.statements ||
      AppFeature.backup => _isPlusUnlocked,
    };
  }

  bool get requiresPlus => !_isPlusUnlocked;

  Future<void> initialize() async {
    if (_isInitialized || _isLoading) return;

    _setLoading(true);
    final prefs = await SharedPreferences.getInstance();
    _isPlusUnlocked = prefs.getBool(_plusUnlockedKey) ?? false;
    if (kDebugMode && _debugPlusOverride) {
      _isPlusUnlocked = true;
    }

    if (!_supportsInAppPurchase) {
      _isStoreAvailable = false;
      _isInitialized = true;
      _setLoading(false);
      return;
    }

    _purchaseSubscription = _iap.purchaseStream.listen(
      _handlePurchaseUpdates,
      onError: (Object error) {
        _lastError = error.toString();
        _isPurchasing = false;
        notifyListeners();
      },
    );

    try {
      _isStoreAvailable = await _iap.isAvailable();
      if (_isStoreAvailable) {
        await loadProduct();
        await restorePurchases(silent: true);
      }
    } catch (error) {
      _lastError = error.toString();
    } finally {
      _isInitialized = true;
      _setLoading(false);
    }
  }

  Future<void> loadProduct() async {
    if (!_supportsInAppPurchase) return;

    final response = await _iap.queryProductDetails({plusProductId});
    if (response.error != null) {
      _lastError = response.error!.message;
    }

    if (response.productDetails.isNotEmpty) {
      _plusProduct = response.productDetails.first;
      _lastError = null;
    } else if (response.notFoundIDs.contains(plusProductId)) {
      _lastError = 'Producto no disponible: $plusProductId';
    }

    notifyListeners();
  }

  Future<bool> purchasePlus() async {
    _lastError = null;

    if (_isPlusUnlocked) return true;
    if (!_supportsInAppPurchase) {
      _lastError = 'Google Play no esta disponible.';
      notifyListeners();
      return false;
    }

    if (!_isStoreAvailable) {
      _lastError = 'Google Play no esta disponible.';
      notifyListeners();
      return false;
    }

    if (_plusProduct == null) {
      await loadProduct();
    }

    final product = _plusProduct;
    if (product == null) {
      _lastError = 'No se pudo cargar CDB Plus desde Google Play.';
      notifyListeners();
      return false;
    }

    _isPurchasing = true;
    notifyListeners();

    try {
      final purchaseParam = PurchaseParam(productDetails: product);
      final started = await _iap.buyNonConsumable(purchaseParam: purchaseParam);
      if (!started) {
        _isPurchasing = false;
        _lastError = 'No se pudo iniciar la compra.';
        notifyListeners();
      }
      return started;
    } catch (error) {
      _isPurchasing = false;
      _lastError = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> restorePurchases({bool silent = false}) async {
    if (!_supportsInAppPurchase) return;
    if (!_isStoreAvailable) return;

    if (!silent) {
      _lastError = null;
      _setLoading(true);
    }

    try {
      await _iap.restorePurchases();
    } catch (error) {
      _lastError = error.toString();
    } finally {
      if (!silent) _setLoading(false);
    }
  }

  Future<void> _handlePurchaseUpdates(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (purchase.productID != plusProductId) {
        if (purchase.pendingCompletePurchase) {
          await _iap.completePurchase(purchase);
        }
        continue;
      }

      switch (purchase.status) {
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await _unlockPlus();
          break;
        case PurchaseStatus.pending:
          _isPurchasing = true;
          break;
        case PurchaseStatus.error:
          _lastError = purchase.error?.message ?? 'Error en la compra.';
          _isPurchasing = false;
          break;
        case PurchaseStatus.canceled:
          _isPurchasing = false;
          break;
      }

      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }
    }

    notifyListeners();
  }

  Future<void> _unlockPlus() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_plusUnlockedKey, true);
    _isPlusUnlocked = true;
    _isPurchasing = false;
    _lastError = null;
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _purchaseSubscription?.cancel();
    super.dispose();
  }
}
