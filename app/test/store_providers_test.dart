import 'package:flutter_test/flutter_test.dart';
import 'package:kasir_oleh_oleh/data/store_database.dart';
import 'package:kasir_oleh_oleh/providers/store_providers.dart';

void main() {
  test('formats Rupiah without decimal places', () {
    expect(formatRupiah(0), 'Rp 0');
    expect(formatRupiah(91000), 'Rp 91.000');
    expect(formatRupiah(2485000), 'Rp 2.485.000');
  });

  test('adds the same product by increasing its quantity', () {
    final product = <String, Object?>{
      'id': 1,
      'name': 'Bakpia Pathok',
      'price': 35000,
      'sku': 'BP-001',
    };

    final once = addToCart(const <CartEntry>[], product);
    final twice = addToCart(once, product);

    expect(twice, hasLength(1));
    expect(twice.single.quantity, 2);
    expect(cartTotal(twice), 70000);
  });

  test(
    'applies wholesale discounts per product at the required thresholds',
    () {
      expect(wholesaleDiscountFor(5000, 11), 0);
      expect(5000 * 11 - wholesaleDiscountFor(5000, 11), 55000);
      expect(wholesaleDiscountFor(5000, 12), 6000);
      expect(5000 * 12 - wholesaleDiscountFor(5000, 12), 54000);
      expect(wholesaleDiscountFor(5000, 24), 18000);
      expect(5000 * 24 - wholesaleDiscountFor(5000, 24), 102000);
    },
  );
}
