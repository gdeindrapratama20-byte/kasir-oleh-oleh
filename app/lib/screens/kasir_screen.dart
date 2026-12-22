import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/store_database.dart';
import '../providers/store_providers.dart';
import '../widgets/app_scaffold.dart';

class KasirScreen extends ConsumerStatefulWidget {
  const KasirScreen({super.key});

  @override
  ConsumerState<KasirScreen> createState() => _KasirScreenState();
}

class _KasirScreenState extends ConsumerState<KasirScreen> {
  final _search = TextEditingController();
  String _category = 'Semua';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productsProvider);
    final cart = ref.watch(cartProvider);
    final categories = [
      'Semua',
      ...StoreDatabase.starterProducts
          .map((e) => e['category'] as String)
          .toSet(),
    ];
    return AppScaffold(
      title: 'Kasir',
      selectedIndex: 0,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Cari produk atau SKU',
              ),
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final value = categories[index];
                return ChoiceChip(
                  label: Text(value),
                  selected: value == _category,
                  onSelected: (_) => setState(() => _category = value),
                );
              },
            ),
          ),
          Expanded(
            child: products.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) =>
                  Center(child: Text('Produk belum dapat dibuka: $error')),
              data: (rows) {
                final filtered = rows.where((product) {
                  final text = _search.text.toLowerCase();
                  final matchesText =
                      (product['name'] as String).toLowerCase().contains(
                        text,
                      ) ||
                      (product['sku'] as String).toLowerCase().contains(text);
                  final matchesCategory =
                      _category == 'Semua' || product['category'] == _category;
                  return matchesText && matchesCategory;
                }).toList();
                if (filtered.isEmpty) {
                  return const Center(child: Text('Produk tidak ditemukan.'));
                }
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: .92,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) => _ProductCard(
                    product: filtered[index],
                    onAdd: () {
                      final stock = filtered[index]['stock'] as int;
                      final selected = cart
                          .where((e) => e.productId == filtered[index]['id'])
                          .fold(0, (n, e) => n + e.quantity);
                      if (selected >= stock) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Stok produk tidak mencukupi.'),
                          ),
                        );
                        return;
                      }
                      ref.read(cartProvider.notifier).state = addToCart(
                        cart,
                        filtered[index],
                      );
                    },
                  ),
                );
              },
            ),
          ),
          _CartSummary(
            items: cart,
            onRemove: (id) => ref.read(cartProvider.notifier).state = cart
                .where((e) => e.productId != id)
                .toList(),
            onPay: cart.isEmpty ? null : () => context.push('/pembayaran'),
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product, required this.onAdd});
  final Map<String, Object?> product;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onAdd,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Center(
                child: Text(
                  product['emoji'] as String,
                  style: const TextStyle(fontSize: 44),
                ),
              ),
            ),
            Text(
              product['name'] as String,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              formatRupiah(product['price'] as int),
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Stok ${product['stock']}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                Semantics(
                  identifier: 'add-${product['sku']}',
                  label: 'Tambah ${product['name']} ke pesanan',
                  button: true,
                  child: IconButton.filledTonal(
                    key: Key('add-${product['sku']}'),
                    tooltip: 'Tambah ${product['name']} ke pesanan',
                    onPressed: onAdd,
                    icon: const Icon(Icons.add, size: 20),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _CartSummary extends StatelessWidget {
  const _CartSummary({
    required this.items,
    required this.onRemove,
    required this.onPay,
  });
  final List<CartEntry> items;
  final ValueChanged<int> onRemove;
  final VoidCallback? onPay;

  @override
  Widget build(BuildContext context) {
    final count = items.fold(0, (sum, item) => sum + item.quantity);
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(color: theme.dividerColor.withValues(alpha: .35)),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text(
                'Pesanan · $count barang',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              Text(
                formatRupiah(cartTotal(items)),
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
          if (cartWholesaleDiscount(items) > 0)
            Padding(
              padding: const EdgeInsets.only(top: 3, bottom: 4),
              child: Row(
                children: [
                  const Text('Diskon grosir', style: TextStyle(fontSize: 12)),
                  const Spacer(),
                  Text(
                    '-${formatRupiah(cartWholesaleDiscount(items))}',
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          if (items.isNotEmpty)
            SizedBox(
              height: 35,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: items
                    .map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: InputChip(
                          label: Text('${item.name} × ${item.quantity}'),
                          onDeleted: () => onRemove(item.productId),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          const SizedBox(height: 5),
          Semantics(
            identifier: 'go-payment',
            label: 'Lanjut ke Pembayaran',
            button: true,
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const Key('go-payment'),
                onPressed: onPay,
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Lanjut ke Pembayaran'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
