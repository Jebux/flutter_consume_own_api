import 'package:flutter/material.dart';
import 'services/items_api.dart';
import 'services/http_items_api.dart';
import 'pages/splash_screen.dart';

void main() {
  final ItemsApi api = HttpItemsApi(
    // If you insist on HTTPS on Android and trust the dev cert:
    // allowSelfSignedDevCert: true,
  );
  runApp(MyApp(api: api));
}

class MyApp extends StatelessWidget {
  final ItemsApi api;
  const MyApp({super.key, required this.api});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Products',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: SplashScreen(api: api),
      debugShowCheckedModeBanner: false,
    );
  }
}
