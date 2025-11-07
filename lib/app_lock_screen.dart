import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

class AppLockScreen extends StatefulWidget {
  final Widget child;

  const AppLockScreen({required this.child, super.key});

  @override
  State<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends State<AppLockScreen> {
  final auth = LocalAuthentication();
  bool _unlocked = false;

  @override
  void initState() {
    super.initState();
    _authenticate();
  }

  Future<void> _authenticate() async {
    try {
      final canAuth =
          await auth.canCheckBiometrics || await auth.isDeviceSupported();
      if (!canAuth) return;

      final didAuth = await auth.authenticate(
        localizedReason: 'الرجاء التحقق لفتح التطبيق',
        options: const AuthenticationOptions(
          useErrorDialogs: true,
          biometricOnly: false,
          stickyAuth: true,
        ),
      );

      if (didAuth) {
        setState(() => _unlocked = true);
      }
    } catch (e) {
      debugPrint('Auth error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 0,
      color: Colors.transparent,
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          if (!_unlocked)
            AbsorbPointer(
              absorbing: true,

              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),

                child: SizedBox.expand(),
              ),
            ),
          if (!_unlocked)
            Container(
              height: 120,
              width: 120,
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 8,
                children: [
                  Image.asset('assets/logo.png', height: 200),
                  ElevatedButton.icon(
                    onPressed: _authenticate,
                    icon: const Icon(Icons.lock_open),
                    label: const Text('افتح التطبيق'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
