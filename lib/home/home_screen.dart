import 'package:flutter/material.dart';

import '../data/database.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Data Saver')),
      body: Center(
        child: FutureBuilder(
          future: AppDatabase.instance.activeBundles(),
          builder: (context, snap) {
            if (!snap.hasData) return const CircularProgressIndicator();
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, size: 64, color: Colors.green),
                const SizedBox(height: 12),
                const Text('Setup complete'),
                Text('Active bundles: ${snap.data!.length}'),
                const SizedBox(height: 8),
                const Text('Dashboard coming next'),
              ],
            );
          },
        ),
      ),
    );
  }
}
