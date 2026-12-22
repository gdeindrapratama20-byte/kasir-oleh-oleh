import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/store_providers.dart';
import '../theme.dart';
import '../widgets/app_scaffold.dart';

class LaporanScreen extends ConsumerWidget {
  const LaporanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppScaffold(
    title: 'Ringkasan toko',
    selectedIndex: 4,
    body: ref
        .watch(summaryProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) =>
              Center(child: Text('Gagal membuka laporan: $error')),
          data: (summary) {
            final now = DateTime.now();
            final date = '${now.day} ${_month(now.month)} ${now.year}';
            final total = summary['total'] as int;
            final count = summary['count'] as int;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(date, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 14),
                Card(
                  color: brandGreen,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total penjualan hari ini',
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          formatRupiah(total),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          '$count transaksi selesai',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.inventory_2_outlined),
                    ),
                    title: const Text('Stok menipis'),
                    subtitle: ref
                        .watch(productsProvider)
                        .maybeWhen(
                          data: (items) => Text(
                            '${items.where((item) => (item['stock'] as int) < 5).length} produk dengan stok di bawah 5',
                          ),
                          orElse: () => const Text('Memuat produk…'),
                        ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Produk terlaris',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        ref
                            .watch(bestSellersProvider)
                            .when(
                              loading: () => const LinearProgressIndicator(),
                              error: (error, _) =>
                                  Text('Laporan produk tidak tersedia: $error'),
                              data: (items) => items.isEmpty
                                  ? const Text(
                                      'Produk terlaris muncul setelah ada penjualan.',
                                    )
                                  : Column(
                                      children: items
                                          .map(
                                            (item) => ListTile(
                                              contentPadding: EdgeInsets.zero,
                                              title: Text(
                                                item['name'] as String,
                                              ),
                                              subtitle: Text(
                                                '${item['quantity']} terjual',
                                              ),
                                              trailing: Text(
                                                formatRupiah(
                                                  item['revenue'] as int,
                                                ),
                                              ),
                                            ),
                                          )
                                          .toList(),
                                    ),
                            ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Catatan',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Ringkasan dihitung dari transaksi yang tersimpan di perangkat ini.',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
  );
}

String _month(int month) => const [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
][month - 1];
