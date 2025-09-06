import 'package:flutter/material.dart';
import '../services/items_api.dart';
import 'home_page.dart';

class SplashScreen extends StatefulWidget {
  final ItemsApi api;
  const SplashScreen({super.key, required this.api});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => HomePage(api: widget.api)),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: Colors.indigo.shade200,
        alignment: Alignment.center,
        child: const Icon(Icons.pets, size: 120),
      ),
    );
  }
}
