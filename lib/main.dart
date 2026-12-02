import 'package:flutter/material.dart';

import 'auth/auth_gate.dart';
import 'root.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DataSaverApp());
}

class DataSaverApp extends StatelessWidget {
  const DataSaverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Data Saver',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.green, useMaterial3: true),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.green,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      home: const AuthGate(child: Root()),
    );
  }
}
