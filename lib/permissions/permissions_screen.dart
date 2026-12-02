import 'package:flutter/material.dart';

import 'native_bridge.dart';
import 'permission_service.dart';

class _Item {
  final AppPermission permission;
  final IconData icon;
  final String title;
  final String why;
  const _Item(this.permission, this.icon, this.title, this.why);
}

const _items = [
  _Item(AppPermission.usageAccess, Icons.data_usage, 'Usage access',
      'Lets the app see how much mobile data each app uses.'),
  _Item(AppPermission.overlay, Icons.layers_outlined, 'Display over other apps',
      'Lets the app show big warnings on top of other apps.'),
  _Item(AppPermission.sms, Icons.sms_outlined, 'Read SMS (recommended)',
      'Detects your MTN / Airtel data purchase messages automatically.'),
  _Item(AppPermission.phone, Icons.sim_card_outlined, 'SIM info (recommended)',
      'Shows which SIM each bundle belongs to.'),
  _Item(AppPermission.notifications, Icons.notifications_outlined,
      'Notifications', 'Shows usage warnings and bundle updates.'),
  _Item(AppPermission.battery, Icons.battery_charging_full,
      'Run in background (recommended)',
      'Stops Samsung from putting the app to sleep so limits keep working.'),
];

class PermissionsScreen extends StatefulWidget {
  final VoidCallback onReady;
  const PermissionsScreen({super.key, required this.onReady});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen>
    with WidgetsBindingObserver {
  final Map<AppPermission, bool> _status = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    final next = <AppPermission, bool>{};
    for (final i in _items) {
      next[i.permission] = await PermissionService.isGranted(i.permission);
    }
    if (mounted) {
      setState(() {
        _status
          ..clear()
          ..addAll(next);
      });
    }
  }

  Future<void> _request(AppPermission p) async {
    await PermissionService.request(p);
    await _refresh();
  }

  bool get _requiredOk =>
      PermissionService.required.every((p) => _status[p] == true);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Set up permissions')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final i in _items)
                    Card(
                      child: ListTile(
                        leading: Icon(i.icon),
                        title: Text(i.title),
                        subtitle: Text(i.why),
                        trailing: _status[i.permission] == true
                            ? const Icon(Icons.check_circle, color: Colors.green)
                            : FilledButton(
                                onPressed: () => _request(i.permission),
                                child: const Text('Allow'),
                              ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Card(
                    color: Theme.of(context).colorScheme.secondaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'SMS option greyed out or blocked?',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Android blocks some permissions for apps installed '
                            'outside the Play Store. Open App info, tap the '
                            '⋮ menu (top right), choose "Allow restricted '
                            'settings", then come back and tap Allow.',
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton(
                            onPressed: NativeBridge.openAppInfo,
                            child: const Text('Open App info'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _requiredOk ? widget.onReady : null,
                  child: Text(_requiredOk
                      ? 'Continue'
                      : 'Allow usage access and display over apps to continue'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
