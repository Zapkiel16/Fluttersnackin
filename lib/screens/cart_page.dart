import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../state/shop_controller.dart';
import '../widgets/common.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key, required this.shop, required this.onPaid});

  final ShopController shop;

  /// Dipanggil setelah checkout selesai (mis. pindah ke tab transaksi).
  final VoidCallback onPaid;

  @override
  Widget build(BuildContext context) {
    return PageList(
      title: 'Keranjang & Pembayaran',
      children: [
        if (shop.cart.isEmpty)
          const EmptyState(
            icon: Icons.shopping_bag_outlined,
            title: 'Keranjang kosong',
            desc: 'Pilih produk dari halaman toko.',
          )
        else ...[
          for (final entry in shop.cart.entries) _cartItem(context, entry),
          _summary(context),
          const Text(
            'Pembayaran ini simulasi untuk pengujian status berhasil/gagal.',
            style: captionStyle,
          ),
        ],
      ],
    );
  }

  Widget _cartItem(BuildContext context, MapEntry<int, int> entry) {
    final p = shop.productById(entry.key);
    final qty = entry.value;

    void change(int delta) {
      final error = shop.changeCartQty(p, delta);
      if (error != null) showToast(context, error);
    }

    return Card(
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: ProductImage(url: p.imageUrl, width: 54, height: 54),
        ),
        title: Text(p.name),
        subtitle: Text('${money(p.price)} × $qty = ${money(p.price * qty)}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: () => change(-1),
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Text('$qty'),
            IconButton(
              onPressed: () => change(1),
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summary(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Total pembayaran',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  money(shop.cartTotal),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: brown,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => _pay(context),
                child: const Text('Bayar Sekarang'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pay(BuildContext context) async {
    if (shop.cart.isEmpty) return showToast(context, 'Keranjang kosong.');

    final approved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: cream,
        title: const Text('Simulasi pembayaran'),
        content: Text('Total ${money(shop.cartTotal)}. Pilih hasil pembayaran.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Gagal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Berhasil'),
          ),
        ],
      ),
    );
    if (approved == null || !context.mounted) return;

    final tx = shop.checkout(paymentApproved: approved);
    showToast(context, 'Transaksi ${tx.status.label}.');
    onPaid();
  }
}
