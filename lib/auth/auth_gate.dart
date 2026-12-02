import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

/// Locks the app behind the phone's own security: fingerprint, face,
/// or the screen-lock PIN / pattern / password.
class AuthGate extends StatefulWidget {
  final Widget child;
  const AuthGate({super.key, required this.child});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> with WidgetsBindingObserver {
  static const _grace = Duration(seconds: 30);

  final _auth = LocalAuthentication();
  bool _unlocked = false;
  bool _authenticating = false;
  String? _error;
  DateTime? _pausedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _authenticate();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_authenticating) return;
    if (state == AppLifecycleState.paused) {
      _pausedAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      final away = _pausedAt;
      _pausedAt = null;
      if (_unlocked && away != null && DateTime.now().difference(away) > _grace) {
        setState(() => _unlocked = false);
        _authenticate();
      }
    }
  }

  Future<void> _authenticate() async {
    if (_authenticating) return;
    _authenticating = true;
    String? error;
    try {
      final supported = await _auth.isDeviceSupported();
      if (!supported) {
        error = 'Set a screen lock (fingerprint, face, PIN or password) '
            'on this phone to use Data Saver.';
      } else {
        final ok = await _auth.authenticate(
          localizedReason: 'Unlock Data Saver',
          options: const AuthenticationOptions(
            biometricOnly: false,
            stickyAuth: true,
          ),
        );
        if (ok) {
          _authenticating = false;
          if (mounted) {
            setState(() {
              _unlocked = true;
              _error = null;
            });
          }
          return;
        }
        error = 'Authentication was cancelled.';
      }
    } on PlatformException catch (e) {
      error = e.message ?? 'Authentication failed.';
    }
    _authenticating = false;
    if (mounted) setState(() => _error = error);
  }

  @override
  Widget build(BuildContext context) {
    if (_unlocked) return widget.child;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline, size: 72),
                const SizedBox(height: 16),
                Text('Data Saver is locked',
                    style: Theme.of(context).textTheme.headlineSmall),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!, textAlign: TextAlign.center),
                ],
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _authenticate,
                  icon: const Icon(Icons.fingerprint),
                  label: const Text('Unlock'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
