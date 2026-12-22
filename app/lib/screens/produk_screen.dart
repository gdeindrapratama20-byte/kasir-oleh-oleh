import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../data/store_database.dart';
import '../providers/store_providers.dart';
import '../widgets/app_scaffold.dart';

class ProdukScreen extends ConsumerWidget {
  const ProdukScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppScaffold(
    title: 'Produk toko',
    selectedIndex: 1,
    action: IconButton(
      key: const Key('add-product'),
      tooltip: 'Tambah produk',
      onPressed: () => _editProduct(context, ref),
      icon: const Icon(Icons.add_circle_outline),
    ),
    body: ref
        .watch(productsProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) =>
              Center(child: Text('Gagal membuka produk: $error')),
          data: (products) => ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: products.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final product = products[index];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(product['emoji'] as String),
                  ),
                  title: Text(
                    product['name'] as String,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${product['sku']} · ${product['category']}\n${formatRupiah(product['price'] as int)}',
                  ),
                  isThreeLine: true,
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Stok', style: TextStyle(fontSize: 11)),
                      Text(
                        '${product['stock']}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: (product['stock'] as int) < 5
                              ? Colors.deepOrange
                              : null,
                        ),
                      ),
                    ],
                  ),
                  onTap: () => _editProduct(context, ref, product: product),
                ),
              );
            },
          ),
        ),
  );
}

Future<void> _editProduct(
  BuildContext context,
  WidgetRef ref, {
  Map<String, Object?>? product,
}) async {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController(text: product?['name'] as String? ?? '');
  final sku = TextEditingController(text: product?['sku'] as String? ?? '');
  final category = TextEditingController(
    text: product?['category'] as String? ?? 'Camilan',
  );
  final price = TextEditingController(
    text: product?['price']?.toString() ?? '',
  );
  final stock = TextEditingController(
    text: product?['stock']?.toString() ?? '',
  );
  final saved = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(product == null ? 'Tambah produk' : 'Ubah produk'),
      content: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _field(name, 'Nama produk'),
              _field(sku, 'SKU'),
              _field(category, 'Kategori'),
              _field(price, 'Harga (Rupiah)', numeric: true),
              _field(stock, 'Stok', numeric: true),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          key: const Key('save-product'),
          onPressed: () async {
            if (!(formKey.currentState?.validate() ?? false)) return;
            try {
              await StoreDatabase.instance.saveProduct(
                id: product?['id'] as int?,
                name: name.text,
                sku: sku.text,
                category: category.text,
                price: int.parse(price.text),
                stock: int.parse(stock.text),
              );
              if (dialogContext.mounted) Navigator.pop(dialogContext, true);
            } on DatabaseException catch (error) {
              if (dialogContext.mounted) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  SnackBar(content: Text('SKU sudah digunakan: $error')),
                );
              }
            }
          },
          child: const Text('Simpan'),
        ),
      ],
    ),
  );
  name.dispose();
  sku.dispose();
  category.dispose();
  price.dispose();
  stock.dispose();
  if (saved == true) ref.invalidate(productsProvider);
}

Widget _field(
  TextEditingController controller,
  String label, {
  bool numeric = false,
}) => Padding(
  padding: const EdgeInsets.only(bottom: 10),
  child: TextFormField(
    controller: controller,
    keyboardType: numeric ? TextInputType.number : TextInputType.text,
    decoration: InputDecoration(labelText: label),
    validator: (value) {
      if (value == null || value.trim().isEmpty) return 'Wajib diisi';
      if (numeric && int.tryParse(value) == null) return 'Masukkan angka bulat';
      if (numeric && int.parse(value) < 0) return 'Tidak boleh negatif';
      return null;
    },
  ),
);
