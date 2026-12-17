
class Product {
  Product({
    required this.id,
    required this.name,
    required this.desc,
    required this.price,
    required this.stock,
    String? imageUrl,
    this.category = 'Makanan',
  }) : imageUrl = (imageUrl != null && imageUrl.trim().isNotEmpty)
            ? imageUrl.trim()
            : fallbackImageUrl;


  static const String fallbackImageUrl =
      'https://images.unsplash.com/photo-1490645935967-10de6ba17061?auto=format&fit=crop&w=900&q=85';

  final int id;
  final String name;
  final String desc;
  final String imageUrl;
  final String category;
  final int price;
  int stock;
}

enum TxStatus {
  success('Berhasil'),
  failed('Gagal');

  const TxStatus(this.label);

  final String label;
}

class Tx {
  const Tx({
    required this.id,
    required this.email,
    required this.total,
    required this.status,
    required this.date,
    required this.items,
  });

  final String id;
  final String email;
  final int total;
  final TxStatus status;
  final String date;

  /// productId -> quantity
  final Map<int, int> items;
}

class User {
  const User({
    required this.name,
    required this.email,
    required this.phone,
    required this.isAdmin,
  });

  final String name;
  final String email;
  final String phone;
  final bool isAdmin;
}
