import 'package:flutter/material.dart';

import '../models/item_keranjang.dart';
import '../models/produk.dart';
import '../services/kasir_service.dart';
import '../widgets/dialog_checkout.dart';
import '../widgets/kartu_produk.dart';

class KasirScreen extends StatefulWidget {
  const KasirScreen({super.key});

  @override
  State<KasirScreen> createState() => _KasirScreenState();
}

class _KasirScreenState extends State<KasirScreen> {
  final TextEditingController _pencarianController = TextEditingController();

  late List<Produk> _katalog;
  final Map<String, ItemKeranjang> _keranjang = {};
  String _kataKunci = '';
  String _kategoriDipilih = 'Semua';
  int _omzetHariIni = 0;

  @override
  void initState() {
    super.initState();
    _katalog = KasirService.ambilKatalogAwal();
  }

  @override
  void dispose() {
    _pencarianController.dispose();
    super.dispose();
  }

  List<String> get _daftarKategori {
    final kategoriUnik = _katalog.map((produk) => produk.kategori).toSet().toList();
    return ['Semua', ...kategoriUnik];
  }

  List<Produk> get _katalogTerfilter {
    final query = _kataKunci.trim().toLowerCase();
    return _katalog.where((produk) {
      final cocokKategori =
          _kategoriDipilih == 'Semua' || produk.kategori == _kategoriDipilih;
      final cocokNama =
          query.isEmpty || produk.nama.toLowerCase().contains(query);
      return cocokKategori && cocokNama;
    }).toList();
  }

  int get _totalItemDiKeranjang {
    return _keranjang.values.fold(0, (total, item) => total + item.jumlah);
  }

  int get _totalHargaDiKeranjang {
    return _keranjang.values.fold(0, (total, item) => total + item.subtotal);
  }

  void _tambahKeKeranjang(Produk produk) {
    final itemSaatIni = _keranjang[produk.id];
    final jumlahSaatIni = itemSaatIni?.jumlah ?? 0;

    if (jumlahSaatIni >= produk.stok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Stok ${produk.nama} tidak mencukupi.'),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() {
      if (itemSaatIni == null) {
        _keranjang[produk.id] = ItemKeranjang(produk: produk, jumlah: 1);
      } else {
        _keranjang[produk.id] = itemSaatIni.copyWith(
          produk: produk,
          jumlah: itemSaatIni.jumlah + 1,
        );
      }
    });
  }

  void _kurangiDariKeranjang(Produk produk) {
    final itemSaatIni = _keranjang[produk.id];
    if (itemSaatIni == null) return;

    setState(() {
      if (itemSaatIni.jumlah <= 1) {
        _keranjang.remove(produk.id);
      } else {
        _keranjang[produk.id] = itemSaatIni.copyWith(
          produk: produk,
          jumlah: itemSaatIni.jumlah - 1,
        );
      }
    });
  }

  void _bukaDialogCheckout() {
    if (_keranjang.isEmpty) return;

    final items = _keranjang.values.toList();
    final totalBelanja = _totalHargaDiKeranjang;

    showDialog<void>(
      context: context,
      builder: (context) => DialogCheckout(
        items: items,
        totalBelanja: totalBelanja,
        onSelesai: (_, kembalian) => _selesaikanTransaksi(
          totalBelanja: totalBelanja,
          kembalian: kembalian,
        ),
      ),
    );
  }

  void _selesaikanTransaksi({
    required int totalBelanja,
    required int kembalian,
  }) {
    setState(() {
      _katalog = _katalog.map((produk) {
        final itemDibeli = _keranjang[produk.id];
        if (itemDibeli == null) return produk;
        final stokBaru = produk.stok - itemDibeli.jumlah;
        return produk.copyWith(stok: stokBaru < 0 ? 0 : stokBaru);
      }).toList();

      _keranjang.clear();
      _omzetHariIni += totalBelanja;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Transaksi berhasil! Kembalian: ${KasirService.formatRupiah(kembalian)}',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final daftarProduk = _katalogTerfilter;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Kasir Mini UMKM',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: colorScheme.onPrimary.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Omzet Hari Ini',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colorScheme.onPrimary.withValues(alpha: 0.9),
                        ),
                  ),
                  Text(
                    KasirService.formatRupiah(_omzetHariIni),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: colorScheme.onPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _pencarianController,
              decoration: InputDecoration(
                hintText: 'Cari nama produk...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _kataKunci.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _pencarianController.clear();
                          setState(() => _kataKunci = '');
                        },
                        icon: const Icon(Icons.clear),
                        tooltip: 'Hapus pencarian',
                      )
                    : null,
                filled: true,
                fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              onChanged: (value) {
                setState(() => _kataKunci = value);
              },
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _daftarKategori.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final kategori = _daftarKategori[index];
                final terpilih = kategori == _kategoriDipilih;
                return ChoiceChip(
                  label: Text(kategori),
                  selected: terpilih,
                  onSelected: (_) {
                    setState(() => _kategoriDipilih = kategori);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: daftarProduk.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 48,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Produk tidak ditemukan',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: daftarProduk.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final produk = daftarProduk[index];
                      final jumlah = _keranjang[produk.id]?.jumlah ?? 0;
                      return KartuProduk(
                        produk: produk,
                        jumlahDiKeranjang: jumlah,
                        onTambah: () => _tambahKeKeranjang(produk),
                        onKurang: () => _kurangiDariKeranjang(produk),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$_totalItemDiKeranjang item di keranjang',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      KasirService.formatRupiah(_totalHargaDiKeranjang),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: _keranjang.isNotEmpty ? _bukaDialogCheckout : null,
                icon: const Icon(Icons.payment),
                label: const Text('Bayar Sekarang'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
