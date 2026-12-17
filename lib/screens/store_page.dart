
import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../state/shop_controller.dart';
import '../widgets/common.dart';

class StorePage extends StatefulWidget {
  const StorePage({super.key, required this.shop});

  final ShopController shop;

  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  String _query = '';
  String _selectedCategory = 'Semua';

  void _addToCart(Product product, int qty) {
    final error = widget.shop.addToCart(product, qty);
    showToast(context, error ?? 'Produk ditambahkan.');
  }

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();

    final products = widget.shop.products.where((product) {
      final matchesSearch =
          product.name.toLowerCase().contains(query);

      final matchesCategory =
          _selectedCategory == 'Semua' ||
          (_selectedCategory == 'Makanan' &&
              product.category == 'Makanan') ||
          (_selectedCategory == 'Minuman' &&
              product.category == 'Minuman');

      return matchesSearch && matchesCategory;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        _Hero(
          onSearch: (value) {
            setState(() => _query = value);
          },
        ),

        const SizedBox(height: 20),

        // Filter kategori produk
        _buildCategoryFilter(),

        const SizedBox(height: 24),

        const Text(
          'Daftar Produk',
          style: sectionTitleStyle,
        ),

        const SizedBox(height: 14),

        if (products.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 36,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.search_off_rounded,
                  size: 42,
                  color: muted,
                ),
                SizedBox(height: 10),
                Text(
                  'Produk tidak ditemukan',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: muted,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount =
                  constraints.maxWidth >= 700 ? 3 : 2;

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: products.length,
                gridDelegate:
                    SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 12,
                  childAspectRatio:
                      crossAxisCount == 2 ? 0.65 : 0.72,
                ),
                itemBuilder: (context, index) {
                  final product = products[index];

                  return _ProductCard(
                    product: product,
                    onDetail: () => _showDetail(product),
                    onAdd: () => _addToCart(product, 1),
                  );
                },
              );
            },
          ),
      ],
    );
  }

  Widget _buildCategoryFilter() {
    const categories = ['Semua', 'Makanan', 'Minuman'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: categories.map((category) {
          final selected = _selectedCategory == category;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(category),
              selected: selected,
              onSelected: (_) {
                setState(() {
                  _selectedCategory = category;
                });
              },
              showCheckmark: false,
              backgroundColor: Colors.white,
              selectedColor: brown,
              labelStyle: TextStyle(
                color: selected ? Colors.white : brown,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              side: BorderSide(
                color: selected ? brown : beige,
                width: 1,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Future<void> _showDetail(Product product) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: cream,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(26),
        ),
      ),
      builder: (_) => _ProductDetailSheet(
        product: product,
        onAdd: (qty) => _addToCart(product, qty),
      ),
    );
  }
}

// ======================================================
// HEADER DAN PENCARIAN
// ======================================================

class _Hero extends StatelessWidget {
  const _Hero({required this.onSearch});

  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: brown,
        borderRadius: BorderRadius.circular(24),
      ),
      child: TextField(
        onChanged: onSearch,
        textAlignVertical: TextAlignVertical.center,
        style: const TextStyle(
          color: brown,
          fontSize: 15,
        ),
        decoration: InputDecoration(
          hintText: 'Cari produk...',
          hintStyle: const TextStyle(
            color: muted,
            fontSize: 15,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: brown,
            size: 23,
          ),
          filled: true,
          fillColor: Colors.white,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 17,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(
              color: beige,
              width: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}

// ======================================================
// KARTU PRODUK
// ======================================================

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.onDetail,
    required this.onAdd,
  });

  final Product product;
  final VoidCallback onDetail;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final p = product;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: beige.withValues(alpha: 0.45),
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SizedBox(
              width: double.infinity,
              child: ProductImage(
                url: p.imageUrl,
                width: double.infinity,
                height: double.infinity,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: brown,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  money(p.price),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: brown,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  'Stok: ${p.stock}',
                  style: const TextStyle(
                    color: muted,
                    fontSize: 11,
                  ),
                ),

                const SizedBox(height: 5),

                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: onDetail,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 8,
                          ),
                          minimumSize: const Size(0, 38),
                          tapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Detail',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ),

                    const SizedBox(width: 4),

                    SizedBox(
                      width: 36,
                      height: 36,
                      child: IconButton(
                        onPressed: p.stock > 0 ? onAdd : null,
                        padding: EdgeInsets.zero,
                        tooltip: 'Tambah ke keranjang',
                        style: IconButton.styleFrom(
                          backgroundColor: brown,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: beige,
                          disabledForegroundColor: muted,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                        icon: const Icon(
                          Icons.add_rounded,
                          size: 21,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// DETAIL PRODUK
// ======================================================

class _ProductDetailSheet extends StatefulWidget {
  const _ProductDetailSheet({
    required this.product,
    required this.onAdd,
  });

  final Product product;
  final ValueChanged<int> onAdd;

  @override
  State<_ProductDetailSheet> createState() =>
      _ProductDetailSheetState();
}

class _ProductDetailSheetState
    extends State<_ProductDetailSheet> {
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;

    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        22,
        22,
        22,
        22 + bottomInset,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: beige,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: ProductImage(
                  url: p.imageUrl,
                  width: 220,
                  height: 180,
                ),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              p.name,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w800,
                color: brown,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              p.desc,
              style: const TextStyle(
                color: muted,
                fontSize: 14,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              money(p.price),
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: brown,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              'Stok tersedia: ${p.stock}',
              style: const TextStyle(
                color: muted,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Jumlah',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: brown,
                    ),
                  ),
                ),

                IconButton(
                  onPressed: _qty > 1
                      ? () => setState(() => _qty--)
                      : null,
                  icon: const Icon(
                    Icons.remove_circle_outline,
                    color: brown,
                  ),
                ),

                Text(
                  '$_qty',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),

                IconButton(
                  onPressed: _qty < p.stock
                      ? () => setState(() => _qty++)
                      : null,
                  icon: const Icon(
                    Icons.add_circle_outline,
                    color: brown,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: p.stock > 0
                    ? () {
                        Navigator.pop(context);
                        widget.onAdd(_qty);
                      }
                    : null,
                style: FilledButton.styleFrom(
                  backgroundColor: brown,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Tambah ke keranjang',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
