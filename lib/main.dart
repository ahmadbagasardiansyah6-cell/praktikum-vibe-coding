import 'package:flutter/material.dart';

import 'screens/kasir_screen.dart';

void main() {
  runApp(const KasirMiniApp());
}

class KasirMiniApp extends StatelessWidget {
  const KasirMiniApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kasir Mini UMKM',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: const KasirScreen(),
    );
  }
}
