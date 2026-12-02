import 'package:flutter/material.dart';

import 'home/home_screen.dart';
import 'permissions/permission_service.dart';
import 'permissions/permissions_screen.dart';

/// Shows the permissions flow until the required permissions are granted,
/// then the main app.
class Root extends StatefulWidget {
  const Root({super.key});

  @override
  State<Root> createState() => _RootState();
}

class _RootState extends State<Root> {
  bool? _ready;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final ok = await PermissionService.requiredGranted();
    if (mounted) setState(() => _ready = ok);
  }

  @override
  Widget build(BuildContext context) {
    if (_ready == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_ready == true) return const HomeScreen();
    return PermissionsScreen(onReady: () => setState(() => _ready = true));
  }
}
