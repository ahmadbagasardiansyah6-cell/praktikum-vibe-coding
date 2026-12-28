import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/item_keranjang.dart';
import '../services/kasir_service.dart';

class DialogCheckout extends StatefulWidget {
  final List<ItemKeranjang> items;
  final int totalBelanja;
  final void Function(int uangBayar, int kembalian) onSelesai;

  const DialogCheckout({
    super.key,
    required this.items,
    required this.totalBelanja,
    required this.onSelesai,
  });

  @override
  State<DialogCheckout> createState() => _DialogCheckoutState();
}

class _DialogCheckoutState extends State<DialogCheckout> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _uangBayarController = TextEditingController();

  @override
  void dispose() {
    _uangBayarController.dispose();
    super.dispose();
  }

  int? get _uangBayar => int.tryParse(_uangBayarController.text.trim());

  int? get _selisihPembayaran {
    final bayar = _uangBayar;
    if (bayar == null) return null;
    return bayar - widget.totalBelanja;
  }

  void _isiNominalCepat(int nominal) {
    setState(() {
      _uangBayarController.text = nominal.toString();
      _uangBayarController.selection = TextSelection.fromPosition(
        TextPosition(offset: _uangBayarController.text.length),
      );
    });
    _formKey.currentState?.validate();
  }

  void _konfirmasiPembayaran() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final int uangBayar = int.parse(_uangBayarController.text.trim());
    final int kembalian = uangBayar - widget.totalBelanja;

    Navigator.of(context).pop();
    widget.onSelesai(uangBayar, kembalian);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final int? selisihPembayaran = _selisihPembayaran;
    final bool nominalCukup =
        selisihPembayaran != null && selisihPembayaran >= 0;

    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.receipt_long_outlined),
          SizedBox(width: 8),
          Text('Checkout Transaksi'),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 180),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: widget.items.length,
                    separatorBuilder: (_, _) => const Divider(height: 12),
                    itemBuilder: (context, index) {
                      final item = widget.items[index];
                      return Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.produk.nama,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${item.jumlah} x ${KasirService.formatRupiah(item.produk.harga)}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Text(
                            KasirService.formatRupiah(item.subtotal),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Belanja',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      KasirService.formatRupiah(widget.totalBelanja),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _uangBayarController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Uang Tunai Diterima',
                    prefixText: 'Rp ',
                    hintText: 'Masukkan nominal uang diterima',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: (value) => KasirService.validasiUangBayar(
                    value,
                    widget.totalBelanja,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ActionChip(
                      label: const Text('Uang Pas'),
                      onPressed: () => _isiNominalCepat(widget.totalBelanja),
                    ),
                    if (widget.totalBelanja <= 50000)
                      ActionChip(
                        label: const Text('Rp 50.000'),
                        onPressed: () => _isiNominalCepat(50000),
                      ),
                    if (widget.totalBelanja <= 100000)
                      ActionChip(
                        label: const Text('Rp 100.000'),
                        onPressed: () => _isiNominalCepat(100000),
                      ),
                  ],
                ),
                if (selisihPembayaran != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: nominalCukup
                          ? colorScheme.primaryContainer.withValues(alpha: 0.6)
                          : colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          nominalCukup ? 'Kembalian' : 'Kurang bayar',
                          style: TextStyle(
                            color: nominalCukup
                                ? colorScheme.onPrimaryContainer
                                : colorScheme.onErrorContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          KasirService.formatRupiah(selisihPembayaran.abs()),
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    color: nominalCukup
                                        ? colorScheme.onPrimaryContainer
                                        : colorScheme.onErrorContainer,
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton.icon(
          onPressed: _konfirmasiPembayaran,
          icon: const Icon(Icons.check_circle_outline),
          label: const Text('Selesaikan Transaksi'),
        ),
      ],
      actionsOverflowDirection: VerticalDirection.up,
      actionsOverflowButtonSpacing: 4,
    );
  }
}
