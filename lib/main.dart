import 'package:flutter/material.dart';
import 'views/home_view.dart';

void main() {
  runApp(const CazuelaChapinaApp());
}

class CazuelaChapinaApp extends StatelessWidget {
  const CazuelaChapinaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cazuela Chapina',
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        colorScheme: const ColorScheme.dark(primary: Colors.orangeAccent),
      ),
      home: const HomeView(),
    );
  }
}
