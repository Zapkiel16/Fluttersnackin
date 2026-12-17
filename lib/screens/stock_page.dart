import 'package:flutter/material.dart';

import '../core/format.dart';
import '../state/shop_controller.dart';
import '../widgets/common.dart';

class StockPage extends StatelessWidget {
  const StockPage({super.key, required this.shop});

  final ShopController shop;

  @override
  Widget build(BuildContext context) {
    return PageList(
      title: 'Pembaruan Stok',
      subtitle: 'Akses hanya tersedia untuk akun admin demo.',
      children: [
        for (final p in shop.products)
          Card(
            child: ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: ProductImage(url: p.imageUrl, width: 54, height: 54),
              ),
              title: Text(p.name),
              subtitle: Text('${money(p.price)} · Stok ${p.stock}'),
              trailing: Wrap(
                children: [
                  IconButton(
                    onPressed:
                        p.stock > 0 ? () => shop.adjustStock(p, -1) : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  IconButton(
                    onPressed: () => shop.adjustStock(p, 1),
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
