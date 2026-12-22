import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/store_database.dart';
import '../providers/store_providers.dart';
import '../widgets/app_scaffold.dart';

class PembayaranScreen extends ConsumerStatefulWidget {
  const PembayaranScreen({super.key});

  @override
  ConsumerState<PembayaranScreen> createState() => _PembayaranScreenState();
}

class _PembayaranScreenState extends ConsumerState<PembayaranScreen> {
  final _received = TextEditingController();
  final _discount = TextEditingController(text: '0');
  final _redeemPoints = TextEditingController(text: '0');
  int? _memberId;
  String _method = 'Tunai';
  bool _saving = false;

  @override
  void dispose() {
    _received.dispose();
    _discount.dispose();
    _redeemPoints.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final subtotal = cartTotal(cart);
    final bulkDiscount = cartWholesaleDiscount(cart);
    final manualDiscount = (int.tryParse(_discount.text) ?? 0)
        .clamp(0, subtotal - bulkDiscount)
        .toInt();
    final redeemPoints = int.tryParse(_redeemPoints.text) ?? 0;
    final members =
        ref.watch(membersProvider).valueOrNull ??
        const <Map<String, Object?>>[];
    final member = members.where((row) => row['id'] == _memberId).firstOrNull;
    final availablePoints = member?['points'] as int? ?? 0;
    final discount = bulkDiscount + manualDiscount;
    final totalBeforePoints = (subtotal - discount).clamp(0, subtotal).toInt();
    final total =
        (totalBeforePoints - redeemPoints.clamp(0, availablePoints) * 100)
            .clamp(0, totalBeforePoints)
            .toInt();
    final received = _method == 'QRIS'
        ? total
        : (int.tryParse(_received.text) ?? 0);
    final change = received > total ? received - total : 0;
    return AppScaffold(
      title: 'Pembayaran',
      selectedIndex: 0,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total pesanan'),
                  const SizedBox(height: 5),
                  Text(
                    formatRupiah(total),
                    key: const Key('payment-total'),
                    style: TextStyle(
                      fontSize: 30,
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Divider(height: 24),
                  _totalLine('Subtotal', subtotal),
                  if (bulkDiscount > 0)
                    _totalLine('Diskon grosir', -bulkDiscount),
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: TextField(
                      controller: _discount,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Diskon tambahan (Rp)',
                        prefixText: '− ',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text('Member & poin', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          ref
              .watch(membersProvider)
              .when(
                loading: () => const LinearProgressIndicator(),
                error: (error, _) => Text('Data member gagal dimuat: $error'),
                data: (rows) => DropdownButtonFormField<int>(
                  initialValue: _memberId ?? 0,
                  decoration: const InputDecoration(
                    labelText: 'Pilih member (opsional)',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: 0,
                      child: Text('Tanpa member'),
                    ),
                    ...rows.map(
                      (row) => DropdownMenuItem<int>(
                        value: row['id'] as int,
                        child: Text('${row['name']} · ${row['points']} poin'),
                      ),
                    ),
                  ],
                  onChanged: (value) => setState(() {
                    _memberId = value == null || value == 0 ? null : value;
                    if (_memberId == null) _redeemPoints.text = '0';
                  }),
                ),
              ),
          if (member != null) ...[
            const SizedBox(height: 10),
            TextField(
              controller: _redeemPoints,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Tukar poin (kelipatan 100)',
                helperText:
                    'Saldo ${member['points']} poin · 100 poin = Rp10.000',
                prefixIcon: const Icon(Icons.redeem_outlined),
                errorText:
                    redeemPoints % 100 != 0 || redeemPoints > availablePoints
                    ? 'Poin harus kelipatan 100 dan sesuai saldo'
                    : null,
              ),
            ),
          ],
          if (member != null) ...[
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Poin yang didapat: ${total ~/ 10000}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          const SizedBox(height: 18),
          Text(
            'Metode pembayaran',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'Tunai',
                label: Text('Tunai'),
                icon: Icon(Icons.payments_outlined),
              ),
              ButtonSegment(
                value: 'QRIS',
                label: Text('QRIS'),
                icon: Icon(Icons.qr_code_2),
              ),
            ],
            selected: {_method},
            onSelectionChanged: (value) =>
                setState(() => _method = value.first),
          ),
          if (_method == 'Tunai') ...[
            const SizedBox(height: 18),
            Semantics(
              identifier: 'amount-received',
              label: 'Uang diterima dalam Rupiah',
              textField: true,
              child: TextField(
                controller: _received,
                key: const Key('amount-received'),
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Uang diterima (Rp)',
                  prefixText: 'Rp ',
                ),
              ),
            ),
          ] else ...[
            const SizedBox(height: 10),
            const Text(
              'Pembayaran QRIS dilakukan di aplikasi atau perangkat kasir. Transaksi ini hanya mencatat metodenya.',
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              const Text('Kembalian'),
              const Spacer(),
              Text(
                formatRupiah(change),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Semantics(
            identifier: 'save-sale',
            label: 'Simpan Transaksi',
            button: true,
            child: FilledButton.icon(
              key: const Key('save-sale'),
              onPressed:
                  _saving ||
                      cart.isEmpty ||
                      received < total ||
                      (member != null &&
                          (redeemPoints % 100 != 0 ||
                              redeemPoints > availablePoints))
                  ? null
                  : () => _complete(
                      cart,
                      total,
                      manualDiscount,
                      received,
                      _memberId,
                      redeemPoints,
                    ),
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check_circle_outline),
              label: const Text('Simpan Transaksi'),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Transaksi disimpan di perangkat. QRIS tidak diproses oleh aplikasi.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _totalLine(String label, int amount) => Padding(
    padding: const EdgeInsets.only(bottom: 5),
    child: Row(
      children: [Text(label), const Spacer(), Text(formatRupiah(amount))],
    ),
  );

  Future<void> _complete(
    List<CartEntry> cart,
    int total,
    int discount,
    int received,
    int? memberId,
    int redeemPoints,
  ) async {
    setState(() => _saving = true);
    try {
      final id = await StoreDatabase.instance.checkout(
        items: cart,
        paymentMethod: _method,
        amountReceived: received,
        discount: discount,
        memberId: memberId,
        pointsToRedeem: redeemPoints,
      );
      ref.read(cartProvider.notifier).state = const [];
      ref.invalidate(productsProvider);
      ref.invalidate(salesProvider);
      ref.invalidate(summaryProvider);
      ref.invalidate(bestSellersProvider);
      ref.invalidate(membersProvider);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          key: const Key('receipt-dialog'),
          title: const Text('Transaksi tersimpan'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('No. transaksi #$id'),
              const SizedBox(height: 10),
              Text('Total  ${formatRupiah(total)}'),
              if (memberId != null) Text('Poin ditukar  $redeemPoints'),
              if (memberId != null) Text('Poin didapat  ${total ~/ 10000}'),
              Text('Diterima  ${formatRupiah(received)}'),
              Text('Kembalian  ${formatRupiah(received - total)}'),
              const SizedBox(height: 10),
              const Text('Tersimpan di perangkat kasir.'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Selesai'),
            ),
          ],
        ),
      );
      if (mounted) context.go('/kasir');
    } on StateError catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message.toString())));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
