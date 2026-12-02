import 'package:flutter/material.dart';

import '../bundles/add_bundle_screen.dart';
import '../data/bundle_repository.dart';
import '../data/models.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Bundle>? _bundles;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final b = await BundleRepository.active();
    if (mounted) setState(() => _bundles = b);
  }

  Future<void> _add() async {
    final added = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddBundleScreen()),
    );
    if (added == true) _load();
  }

  String _expiryText(Bundle b) {
    final e = b.expiryAt;
    if (e == null) return 'No expiry';
    final days = e.difference(DateTime.now()).inDays;
    if (days <= 0) return 'Expires today';
    return 'Expires in $days day${days == 1 ? '' : 's'}';
  }

  @override
  Widget build(BuildContext context) {
    final bundles = _bundles;
    return Scaffold(
      appBar: AppBar(title: const Text('Data Saver')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.add),
        label: const Text('Add bundle'),
      ),
      body: bundles == null
          ? const Center(child: CircularProgressIndicator())
          : bundles.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                      'No active bundle yet.\nTap "Add bundle" after you buy data.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    for (final b in bundles)
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.sim_card_outlined),
                          title: Text(
                              '${b.carrier} · SIM ${b.simSlot + 1} · ${formatBytes(b.totalBytes)}'),
                          subtitle: Text(
                              '${_expiryText(b)} · added ${b.source == 'sms' ? 'from SMS' : 'manually'}'),
                          trailing: PopupMenuButton<String>(
                            onSelected: (v) async {
                              if (v == 'finish') {
                                await BundleRepository.finish(b.id);
                                _load();
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: 'finish',
                                child: Text('Mark as finished'),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
    );
  }
}
