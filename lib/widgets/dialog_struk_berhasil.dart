import 'package:flutter/material.dart';

import '../models/item_keranjang.dart';
import '../models/transaksi.dart';
import '../services/kasir_service.dart';
import '../services/struk_service.dart';

class DialogStrukBerhasil extends StatefulWidget {
  final Transaksi transaksi;
  final List<ItemKeranjang> items;

  const DialogStrukBerhasil({
    super.key,
    required this.transaksi,
    required this.items,
  });

  @override
  State<DialogStrukBerhasil> createState() => _DialogStrukBerhasilState();
}

class _DialogStrukBerhasilState extends State<DialogStrukBerhasil> {
  bool _sedangMencetak = false;

  Future<void> _cetakStruk() async {
    setState(() => _sedangMencetak = true);
    try {
      await StrukService.cetakAtauBagikanStruk(
        transaksi: widget.transaksi,
        items: widget.items,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mencetak struk: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _sedangMencetak = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AlertDialog(
      icon: Icon(
        Icons.check_circle_rounded,
        color: Colors.green.shade600,
        size: 52,
      ),
      title: const Text(
        'Transaksi Berhasil!',
        textAlign: TextAlign.center,
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: Column(
              children: [
                _barisRingkasan('Kode Struk', widget.transaksi.kodeStruk),
                const Divider(height: 18),
                _barisRingkasan(
                  'Total Bayar',
                  KasirService.formatRupiah(widget.transaksi.totalBelanja),
                  tebal: true,
                ),
                const SizedBox(height: 6),
                _barisRingkasan(
                  'Tunai Diterima',
                  KasirService.formatRupiah(widget.transaksi.uangBayar),
                ),
                const SizedBox(height: 6),
                _barisRingkasan(
                  'Kembalian',
                  KasirService.formatRupiah(widget.transaksi.kembalian),
                  warnaNilai: colorScheme.primary,
                  tebal: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _sedangMencetak ? null : _cetakStruk,
            icon: _sedangMencetak
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.print_outlined),
            label: Text(
              _sedangMencetak
                  ? 'Menyiapkan Struk...'
                  : 'Cetak / Bagikan Struk (PDF)',
            ),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: const Text('Selesai'),
          ),
        ],
      ),
    );
  }

  Widget _barisRingkasan(
    String label,
    String nilai, {
    bool tebal = false,
    Color? warnaNilai,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            nilai,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: tebal ? FontWeight.bold : FontWeight.w500,
                  color: warnaNilai,
                ),
          ),
        ),
      ],
    );
  }
}
