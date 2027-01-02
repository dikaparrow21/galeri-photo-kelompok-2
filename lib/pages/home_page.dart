import 'package:flutter/material.dart';
import '../app_info.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(appTitle)),
      body: const Center(child: Text('Halaman galeri dibuat di Minggu 2')),
    );
  }
}