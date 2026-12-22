import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/store_database.dart';
import 'package:material_ui/material_ui.dart';

final productsProvider = FutureProvider(
  (ref) => StoreDatabase.instance.products(),
);
final membersProvider = FutureProvider(
  (ref) => StoreDatabase.instance.members(),
);
final salesProvider = FutureProvider(
  (ref) => StoreDatabase.instance.recentSales(),
);
final summaryProvider = FutureProvider(
  (ref) => StoreDatabase.instance.todaySummary(),
);
final bestSellersProvider = FutureProvider(
  (ref) => StoreDatabase.instance.todayBestSellers(),
);
final cartProvider = StateProvider<List<CartEntry>>((ref) => const []);
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);

int cartTotal(List<CartEntry> items) =>
    items.fold(0, (total, entry) => total + entry.unitPrice * entry.quantity);

int cartWholesaleDiscount(List<CartEntry> items) =>
    items.fold(0, (total, entry) => total + entry.wholesaleDiscount);

int cartDiscountedTotal(List<CartEntry> items) =>
    cartTotal(items) - cartWholesaleDiscount(items);

List<CartEntry> addToCart(List<CartEntry> items, Map<String, Object?> product) {
  final id = product['id'] as int;
  final index = items.indexWhere((item) => item.productId == id);
  if (index >= 0) {
    final updated = [...items];
    final current = updated[index];
    updated[index] = CartEntry(
      productId: current.productId,
      name: current.name,
      unitPrice: current.unitPrice,
      quantity: current.quantity + 1,
    );
    return updated;
  }
  return [
    ...items,
    CartEntry(
      productId: id,
      name: product['name'] as String,
      unitPrice: product['price'] as int,
      quantity: 1,
    ),
  ];
}

String formatRupiah(int amount) {
  final digits = amount.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return 'Rp $buffer';
}
