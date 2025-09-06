import 'package:flutter/material.dart';
import 'services/items_api.dart';
import 'services/mock_items_api.dart';
import 'services/http_items_api.dart';
import 'pages/splash_screen.dart';

void main() {
  const bool useMock = true; // set to false when your API is ready
  final ItemsApi api = useMock ? MockItemsApi() : HttpItemsApi();
  runApp(MyApp(api: api));
}

class MyApp extends StatelessWidget {
  final ItemsApi api;
  const MyApp({super.key, required this.api});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'API Base App',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: SplashScreen(api: api),
      debugShowCheckedModeBanner: false,
    );
  }
}
