import 'package:flutter/material.dart';
import 'app_info.dart';
import 'pages/home_page.dart';
void main() {
  runApp(const GaleriApp());
}

class GaleriApp extends StatelessWidget {
  const GaleriApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appTitle,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const HomePage(),
    );
  }
}