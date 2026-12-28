import 'package:flutter/material.dart';
import 'dart:convert';

import '../models/item_keranjang.dart';
import '../models/produk.dart';
import '../models/transaksi.dart';
import '../services/database_helper.dart';
import '../services/kasir_service.dart';
import '../services/struk_service.dart';

class RiwayatTransaksiScreen extends StatefulWidget {
  const RiwayatTransaksiScreen({super.key});

  @override
  State<RiwayatTransaksiScreen> createState() => _RiwayatTransaksiScreenState();
}

class _RiwayatTransaksiScreenState extends State<RiwayatTransaksiScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<Transaksi> _daftarTransaksi = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _muatRiwayat();
  }

  Future<void> _muatRiwayat() async {
    setState(() => _isLoading = true);
    try {
      final data = await _dbHelper.getAllTransaksi();
      if (!mounted) return;
      setState(() {
        _daftarTransaksi = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat riwayat transaksi: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  int get _totalOmzetKeseluruhan {
    return _daftarTransaksi.fold(
      0,
      (total, transaksi) => total + transaksi.totalBelanja,
    );
  }

  List<ItemKeranjang> _parseRincianItem(String jsonString) {
    final decoded = jsonDecode(jsonString) as List<dynamic>;
    return decoded.map((entry) {
      final map = entry as Map<String, dynamic>;
      final produk = Produk.fromMap(map['produk'] as Map<String, dynamic>);
      final jumlah = (map['jumlah'] as num).toInt();
      return ItemKeranjang(produk: produk, jumlah: jumlah);
    }).toList();
  }

  Future<void> _cetakUlangStruk(Transaksi transaksi) async {
    try {
      final items = _parseRincianItem(transaksi.rincianItem);
      await StrukService.cetakAtauBagikanStruk(
        transaksi: transaksi,
        items: items,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mencetak ulang struk: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Riwayat Transaksi',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _muatRiwayat,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    elevation: 0,
                    color: colorScheme.primaryContainer,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: colorScheme.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.account_balance_wallet_outlined,
                              color: colorScheme.onPrimary,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Total Omzet Keseluruhan',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: colorScheme.onPrimaryContainer,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  KasirService.formatRupiah(
                                    _totalOmzetKeseluruhan,
                                  ),
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        color: colorScheme.onPrimaryContainer,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${_daftarTransaksi.length} transaksi tersimpan',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium
                                      ?.copyWith(
                                        color: colorScheme.onPrimaryContainer
                                            .withValues(alpha: 0.8),
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_daftarTransaksi.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 64),
                      child: Column(
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 56,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Belum ada transaksi tersimpan',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._daftarTransaksi.map((transaksi) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _kartuRiwayat(context, transaksi),
                      );
                    }),
                ],
              ),
            ),
    );
  }

  Widget _kartuRiwayat(BuildContext context, Transaksi transaksi) {
    final colorScheme = Theme.of(context).colorScheme;

    List<ItemKeranjang> items = const [];
    try {
      items = _parseRincianItem(transaksi.rincianItem);
    } catch (_) {
      items = const [];
    }

    final int totalQty = items.fold(0, (sum, item) => sum + item.jumlah);

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transaksi.kodeStruk,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        transaksi.tanggal,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
                Text(
                  KasirService.formatRupiah(transaksi.totalBelanja),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const Divider(height: 18),
            if (items.isNotEmpty) ...[
              Text(
                items
                    .map((item) => '${item.jumlah}x ${item.produk.nama}')
                    .join(', '),
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
            ],
            Row(
              children: [
                Expanded(
                  child: Text(
                    '$totalQty item | Tunai: ${KasirService.formatRupiah(transaksi.uangBayar)} | Kembali: ${KasirService.formatRupiah(transaksi.kembalian)}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: () => _cetakUlangStruk(transaksi),
                icon: const Icon(Icons.print_outlined, size: 18),
                label: const Text('Cetak Ulang Struk'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
