import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../state/shop_controller.dart';
import 'cart_page.dart';
import 'profile_page.dart';
import 'stock_page.dart';
import 'store_page.dart';
import 'transactions_page.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.shop});

  final ShopController shop;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _transactionsTab = 2;
  static const _stockTab = 4;

  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final shop = widget.shop;
    final isAdmin = shop.user!.isAdmin;

    final pages = <Widget>[
      StorePage(shop: shop),
      CartPage(shop: shop, onPaid: () => setState(() => _tab = _transactionsTab)),
      TransactionsPage(shop: shop),
      ProfilePage(shop: shop, onOpenStock: () => setState(() => _tab = _stockTab)),
      if (isAdmin) StockPage(shop: shop),
    ];

    final destinations = <NavigationDestination>[
      const NavigationDestination(
        icon: Icon(Icons.storefront_outlined),
        label: 'Produk',
      ),
      NavigationDestination(
        icon: Badge(
          isLabelVisible: shop.cartCount > 0,
          label: Text('${shop.cartCount}'),
          child: const Icon(Icons.shopping_cart_outlined),
        ),
        label: 'Keranjang',
      ),
      const NavigationDestination(
        icon: Icon(Icons.receipt_long_outlined),
        label: 'Transaksi',
      ),
      const NavigationDestination(
        icon: Icon(Icons.person_outline),
        label: 'Profil',
      ),
      if (isAdmin)
        const NavigationDestination(
          icon: Icon(Icons.inventory_2_outlined),
          label: 'Stok',
        ),
    ];

    final tab = _tab < pages.length ? _tab : 0;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            CircleAvatar(
              backgroundColor: brown,
              child: Icon(Icons.cookie_outlined, color: cream),
            ),
            SizedBox(width: 10),
            Text('SnackinAja', style: TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Center(
              child: Text(
                isAdmin ? 'ADMIN' : 'USER',
                style: const TextStyle(
                  color: muted,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(child: pages[tab]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        backgroundColor: Colors.white,
        indicatorColor: beige.withValues(alpha: .55),
        destinations: destinations,
      ),
    );
  }
}
