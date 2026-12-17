import 'package:flutter/foundation.dart';

import '../data/demo_data.dart';
import '../models/models.dart';

/// Menyimpan seluruh state & logika bisnis aplikasi (tanpa UI).
class ShopController extends ChangeNotifier {
  final List<Product> products = createDemoProducts();
  final Map<int, int> cart = {}; // productId -> qty
  final List<Tx> _transactions = [];
  User? _user;
  int _nextTxNo = 1001;

  User? get user => _user;

  int get cartCount => cart.values.fold(0, (a, b) => a + b);

  int get cartTotal => cart.entries
      .fold(0, (sum, e) => sum + productById(e.key).price * e.value);

  List<Tx> get myTransactions =>
      _transactions.where((t) => t.email == _user?.email).toList();

  Product productById(int id) => products.firstWhere((p) => p.id == id);

  // --- Auth -----------------------------------------------------------------

  bool login(String email, String password) {
    final normalized = email.trim().toLowerCase();
    for (final account in demoAccounts) {
      if (account.user.email == normalized && account.password == password) {
        _user = account.user;
        notifyListeners();
        return true;
      }
    }
    return false;
  }

  void logout() {
    _user = null;
    cart.clear();
    notifyListeners();
  }

  // --- Cart (mengembalikan pesan error, atau null jika sukses) ---------------

  String? addToCart(Product p, int qty) {
    if (qty < 1) return 'Jumlah minimal 1.';
    final newQty = (cart[p.id] ?? 0) + qty;
    if (newQty > p.stock) return 'Jumlah melebihi stok ${p.stock}.';
    cart[p.id] = newQty;
    notifyListeners();
    return null;
  }

  String? changeCartQty(Product p, int delta) {
    final newQty = (cart[p.id] ?? 0) + delta;
    if (newQty > p.stock) return 'Jumlah melebihi stok ${p.stock}.';
    if (newQty < 1) {
      cart.remove(p.id);
    } else {
      cart[p.id] = newQty;
    }
    notifyListeners();
    return null;
  }

  // --- Checkout ---------------------------------------------------------------

  Tx checkout({required bool paymentApproved}) {
    final items = Map<int, int>.from(cart);
    final stockEnough =
        items.entries.every((e) => e.value <= productById(e.key).stock);
    final success = paymentApproved && stockEnough;

    if (success) {
      for (final e in items.entries) {
        productById(e.key).stock -= e.value;
      }
    }

    final tx = Tx(
      id: 'TRX-${_nextTxNo++}',
      email: _user!.email,
      total: cartTotal,
      status: success ? TxStatus.success : TxStatus.failed,
      date: DateTime.now().toString().substring(0, 16),
      items: items,
    );
    _transactions.insert(0, tx);
    cart.clear();
    notifyListeners();
    return tx;
  }

  // --- Admin ------------------------------------------------------------------

  void adjustStock(Product p, int delta) {
    if (p.stock + delta < 0) return;
    p.stock += delta;
    notifyListeners();
  }
}
