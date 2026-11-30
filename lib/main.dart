
import 'package:flutter/material.dart';
import 'screens/space_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CosmoViewApp());
}

class CosmoViewApp extends StatelessWidget {
  const CosmoViewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CosmoView',
      home: SpaceScreen(),
    );
  }
}
