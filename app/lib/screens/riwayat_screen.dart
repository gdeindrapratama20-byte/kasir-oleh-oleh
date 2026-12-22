import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/store_database.dart';
import '../providers/store_providers.dart';
import '../widgets/app_scaffold.dart';

class RiwayatScreen extends ConsumerWidget {
  const RiwayatScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppScaffold(
    title: 'Riwayat transaksi',
    selectedIndex: 3,
    body: ref
        .watch(salesProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) =>
              Center(child: Text('Gagal membuka transaksi: $error')),
          data: (sales) => sales.isEmpty
              ? const Center(child: Text('Belum ada transaksi.'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: sales.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final sale = sales[index];
                    final date = DateTime.parse(
                      sale['created_at'] as String,
                    ).toLocal();
                    final time =
                        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
                    final day =
                        '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
                    return Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.receipt_long_outlined),
                        ),
                        title: Text(
                          formatRupiah(sale['total'] as int),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text(
                          '$day · $time · ${sale['payment_method']}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () async {
                          final items = await StoreDatabase.instance
                              .itemsForSale(sale['id'] as int);
                          if (!context.mounted) return;
                          await showDialog<void>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text('Transaksi #${sale['id']}'),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ...items.map(
                                    (item) => Padding(
                                      padding: const EdgeInsets.only(bottom: 6),
                                      child: Text(
                                        '${item['product_name']} × ${item['quantity']}  ${formatRupiah(item['line_total'] as int)}',
                                      ),
                                    ),
                                  ),
                                  const Divider(),
                                  Text(
                                    'Total ${formatRupiah(sale['total'] as int)}',
                                  ),
                                  Text('Metode ${sale['payment_method']}'),
                                  const Text('Status tersimpan lokal'),
                                ],
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Tutup'),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
        ),
  );
}
