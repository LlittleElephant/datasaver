import 'package:flutter/material.dart';

import '../data/bundle_repository.dart';
import '../data/models.dart';
import '../permissions/native_bridge.dart';

class AddBundleScreen extends StatefulWidget {
  const AddBundleScreen({super.key});

  @override
  State<AddBundleScreen> createState() => _AddBundleScreenState();
}

class _AddBundleScreenState extends State<AddBundleScreen> {
  static const _carriers = ['MTN', 'Airtel', 'Glo', '9mobile', 'Other'];

  String _carrier = 'MTN';
  List<SimInfo> _sims = [];
  int _simSlot = 0;
  bool _gb = true;
  bool _saving = false;
  final _size = TextEditingController();
  final _days = TextEditingController(text: '30');

  @override
  void initState() {
    super.initState();
    _loadSims();
  }

  @override
  void dispose() {
    _size.dispose();
    _days.dispose();
    super.dispose();
  }

  String? _guessCarrier(String name) {
    final n = name.toLowerCase();
    if (n.contains('mtn')) return 'MTN';
    if (n.contains('airtel')) return 'Airtel';
    if (n.contains('glo')) return 'Glo';
    if (n.contains('9mobile') || n.contains('etisalat')) return '9mobile';
    return null;
  }

  Future<void> _loadSims() async {
    List<SimInfo> sims = [];
    try {
      sims = await NativeBridge.getSims();
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _sims = sims;
      if (sims.isNotEmpty) {
        _simSlot = sims.first.slot;
        _carrier = _guessCarrier(sims.first.carrier) ?? _carrier;
      }
    });
  }

  void _pickSim(int slot) {
    setState(() {
      _simSlot = slot;
      final match = _sims.where((s) => s.slot == slot);
      if (match.isNotEmpty) {
        _carrier = _guessCarrier(match.first.carrier) ?? _carrier;
      }
    });
  }

  Future<void> _save() async {
    final size = double.tryParse(_size.text.trim().replaceAll(',', '.'));
    if (size == null || size <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter the bundle size, e.g. 2.5')),
      );
      return;
    }
    final bytes = (size * (_gb ? 1024 * 1024 * 1024 : 1024 * 1024)).round();
    final days = int.tryParse(_days.text.trim());
    setState(() => _saving = true);
    await BundleRepository.add(
      carrier: _carrier,
      simSlot: _simSlot,
      totalBytes: bytes,
      validityDays: (days == null || days <= 0) ? null : days,
    );
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final simChoices = _sims.isNotEmpty
        ? [for (final s in _sims) (s.slot, s.label)]
        : [(0, 'SIM 1'), (1, 'SIM 2')];

    return Scaffold(
      appBar: AppBar(title: const Text('Add bundle')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Which SIM?', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final c in simChoices)
                ChoiceChip(
                  label: Text(c.$2),
                  selected: _simSlot == c.$1,
                  onSelected: (_) => _pickSim(c.$1),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Network', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final c in _carriers)
                ChoiceChip(
                  label: Text(c),
                  selected: _carrier == c,
                  onSelected: (_) => setState(() => _carrier = c),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Bundle size', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _size,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'e.g. 2.5',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: true, label: Text('GB')),
                  ButtonSegment(value: false, label: Text('MB')),
                ],
                selected: {_gb},
                onSelectionChanged: (s) => setState(() => _gb = s.first),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Valid for (days)',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _days,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              helperText: 'Leave empty if the bundle has no expiry',
            ),
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: const Text('Start tracking this bundle'),
          ),
        ],
      ),
    );
  }
}
