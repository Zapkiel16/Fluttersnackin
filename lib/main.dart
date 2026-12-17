import 'package:flutter/material.dart';

import 'core/theme.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'state/shop_controller.dart';

void main() => runApp(const SnackApp());

class SnackApp extends StatefulWidget {
  const SnackApp({super.key});

  @override
  State<SnackApp> createState() => _SnackAppState();
}

class _SnackAppState extends State<SnackApp> {
  final _shop = ShopController();

  @override
  void dispose() {
    _shop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SnackinAja',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: ListenableBuilder(
        listenable: _shop,
        builder: (context, _) => _shop.user == null
            ? LoginScreen(shop: _shop)
            : HomeShell(shop: _shop),
      ),
    );
  }
}
