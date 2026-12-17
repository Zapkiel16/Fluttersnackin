import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../state/shop_controller.dart';
import '../widgets/common.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    required this.shop,
    required this.onOpenStock,
  });

  final ShopController shop;
  final VoidCallback onOpenStock;

  @override
  Widget build(BuildContext context) {
    final user = shop.user!;
    return PageList(
      title: 'Profil Pengguna',
      children: [
        _header(user.name, user.email, user.isAdmin),
        const SizedBox(height: 12),
        _InfoTile(icon: Icons.email_outlined, title: 'Email', value: user.email),
        _InfoTile(icon: Icons.phone_outlined, title: 'Nomor HP', value: user.phone),
        if (user.isAdmin)
          Card(
            child: ListTile(
              leading: const Icon(Icons.inventory_2_outlined, color: brown),
              title: const Text('Pembaruan Stok'),
              subtitle: const Text('Khusus admin'),
              trailing: const Icon(Icons.chevron_right),
              onTap: onOpenStock,
            ),
          ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.logout, color: red),
            title: const Text(
              'Logout',
              style: TextStyle(color: red, fontWeight: FontWeight.bold),
            ),
            onTap: shop.logout,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Data profil berasal dari akun demo. Integrasi Laravel diperlukan '
          'untuk menggunakan akun sebenarnya.',
          style: captionStyle,
        ),
      ],
    );
  }

  Widget _header(String name, String email, bool isAdmin) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: brown,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 28,
              backgroundColor: beige,
              child: Icon(Icons.person, color: brown, size: 30),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(email, style: const TextStyle(color: beige)),
                  Text(
                    isAdmin ? 'Administrator' : 'Pengguna',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: brown),
        title: Text(title, style: captionStyle),
        subtitle: Text(
          value,
          style: const TextStyle(color: brown, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
