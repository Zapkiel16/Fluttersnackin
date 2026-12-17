import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../state/shop_controller.dart';
import '../widgets/common.dart';

class TransactionsPage extends StatelessWidget {
  const TransactionsPage({super.key, required this.shop});

  final ShopController shop;

  @override
  Widget build(BuildContext context) {
    final txs = shop.myTransactions;
    return PageList(
      title: 'Status Transaksi',
      children: [
        if (txs.isEmpty)
          const EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'Belum ada transaksi',
            desc: 'Riwayat akun ini akan muncul setelah pembayaran.',
          )
        else
          for (final tx in txs) _TransactionCard(tx: tx, shop: shop),
      ],
    );
  }
}

class _TransactionCard extends StatelessWidget {
  const _TransactionCard({required this.tx, required this.shop});

  final Tx tx;
  final ShopController shop;

  @override
  Widget build(BuildContext context) {
    final isSuccess = tx.status == TxStatus.success;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    tx.id,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: brown,
                    ),
                  ),
                ),
                Text(
                  tx.status.label,
                  style: TextStyle(
                    color: isSuccess ? green : red,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            Text(tx.date, style: captionStyle),
            const Divider(),
            for (final e in tx.items.entries)
              _itemRow(shop.productById(e.key), e.value),
            const Divider(),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Total',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  money(tx.total),
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: brown,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _itemRow(Product p, int qty) => Row(
        children: [
          Expanded(child: Text('${p.name} × $qty')),
          Text(money(p.price * qty)),
        ],
      );
}
