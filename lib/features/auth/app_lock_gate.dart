import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_text.dart';

class AppLockGate extends StatefulWidget {
  final Widget child;

  const AppLockGate({super.key, required this.child});

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> with WidgetsBindingObserver {
  static const Duration _inactivityTimeout = Duration(minutes: 5);

  final LocalAuthentication _auth = LocalAuthentication();

  bool _isAuthenticated = false;
  bool _isChecking = true;
  bool _isAuthenticating = false;
  DateTime? _lastAuthSuccessAt;
  DateTime? _lastActivityAt;
  DateTime? _backgroundedAt;
  Timer? _inactivityTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    if (kIsWeb) {
      _isAuthenticated = true;
      _isChecking = false;
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _authenticate();
    });
  }

  @override
  void dispose() {
    _inactivityTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (kIsWeb) return;

    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _backgroundedAt = DateTime.now();
      _inactivityTimer?.cancel();
      return;
    }

    if (state != AppLifecycleState.resumed) return;

    final now = DateTime.now();
    final backgroundedAt = _backgroundedAt;
    _backgroundedAt = null;

    if (_lastAuthSuccessAt != null &&
        now.difference(_lastAuthSuccessAt!) < const Duration(seconds: 2)) {
      _scheduleInactivityTimer();
      return;
    }

    final lastActivityAt = _lastActivityAt ?? backgroundedAt;
    if (lastActivityAt != null &&
        now.difference(lastActivityAt) >= _inactivityTimeout) {
      _lockAndAuthenticate();
      return;
    }

    if (_isAuthenticated) {
      _markUserActivity();
    }
  }

  void _markUserActivity() {
    if (!_isAuthenticated || _isChecking || _isAuthenticating) return;

    _lastActivityAt = DateTime.now();
    _scheduleInactivityTimer();
  }

  void _scheduleInactivityTimer() {
    _inactivityTimer?.cancel();

    if (!_isAuthenticated) return;

    final lastActivityAt = _lastActivityAt ?? _lastAuthSuccessAt;
    if (lastActivityAt == null) return;

    final elapsed = DateTime.now().difference(lastActivityAt);
    final remaining = _inactivityTimeout - elapsed;

    if (remaining <= Duration.zero) {
      _lockForInactivity();
      return;
    }

    _inactivityTimer = Timer(remaining, _lockForInactivity);
  }

  void _lockForInactivity() {
    if (!mounted || !_isAuthenticated || _isAuthenticating) return;

    setState(() {
      _isAuthenticated = false;
      _isChecking = false;
    });

    _inactivityTimer?.cancel();
  }

  Future<void> _lockAndAuthenticate() async {
    if (!mounted || _isAuthenticating) return;

    setState(() {
      _isAuthenticated = false;
      _isChecking = true;
    });

    _inactivityTimer?.cancel();
    await _authenticate();
  }

  Future<void> _authenticate() async {
    if (kIsWeb) {
      if (!mounted) return;
      setState(() {
        _isAuthenticated = true;
        _isChecking = false;
      });
      return;
    }

    if (_isAuthenticating) return;

    _isAuthenticating = true;
    final authReason = AppText.read(context).unlockReason;

    try {
      final canBiometric = await _auth.canCheckBiometrics;
      final isSupported = await _auth.isDeviceSupported();

      if (!canBiometric && !isSupported) {
        if (!mounted) return;
        setState(() {
          _isAuthenticated = true;
          _isChecking = false;
          _lastAuthSuccessAt = DateTime.now();
          _lastActivityAt = _lastAuthSuccessAt;
        });
        _scheduleInactivityTimer();
        return;
      }

      final didAuthenticate = await _auth.authenticate(
        localizedReason: authReason,
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );

      if (!mounted) return;

      setState(() {
        _isAuthenticated = didAuthenticate;
        _isChecking = false;

        if (didAuthenticate) {
          _lastAuthSuccessAt = DateTime.now();
          _lastActivityAt = _lastAuthSuccessAt;
        }
      });

      if (didAuthenticate) {
        _scheduleInactivityTimer();
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('AUTH ERROR: $e');
      }

      if (!mounted) return;

      setState(() {
        _isAuthenticated = false;
        _isChecking = false;
      });
    } finally {
      _isAuthenticating = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);

    if (kIsWeb) {
      return widget.child;
    }

    if (_isChecking) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_isAuthenticated) {
      return Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => _markUserActivity(),
        onPointerMove: (_) => _markUserActivity(),
        onPointerSignal: (_) => _markUserActivity(),
        child: widget.child,
      );
    }

    return Scaffold(
      backgroundColor: CdbColors.pageOf(context),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 420),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: CdbColors.panelOf(context),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: CdbColors.lineOf(context)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 24,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: CdbColors.subtlePurple,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.lock_open_rounded,
                      size: 34,
                      color: CdbColors.brand,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    text.appLocked,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    text.unlockHelp,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: CdbColors.textMutedOf(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _authenticate,
                      icon: const Icon(Icons.fingerprint),
                      label: Text(text.unlockApp),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: CdbColors.brand,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
