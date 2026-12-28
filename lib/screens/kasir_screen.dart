import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/item_keranjang.dart';
import '../models/produk.dart';
import '../models/transaksi.dart';
import '../services/database_helper.dart';
import '../services/kasir_service.dart';
import '../widgets/dialog_checkout.dart';
import '../widgets/dialog_struk_berhasil.dart';
import '../widgets/kartu_produk.dart';
import 'riwayat_transaksi_screen.dart';

class KasirScreen extends StatefulWidget {
  const KasirScreen({super.key});

  @override
  State<KasirScreen> createState() => _KasirScreenState();
}

class _KasirScreenState extends State<KasirScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final TextEditingController _pencarianController = TextEditingController();

  List<Produk> _katalog = [];
  final Map<String, ItemKeranjang> _keranjang = {};
  String _kataKunci = '';
  String _kategoriDipilih = 'Semua';
  int _omzetHariIni = 0;
  int _jumlahTransaksiHariIni = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _muatDataAwal();
  }

  @override
  void dispose() {
    _pencarianController.dispose();
    super.dispose();
  }

  Future<void> _muatDataAwal() async {
    setState(() => _isLoading = true);
    try {
      await _dbHelper.seedProdukAwalJikaKosong();
      final List<Produk> produkDb = await _dbHelper.getAllProduk();
      final List<Transaksi> transaksiDb = await _dbHelper.getAllTransaksi();

      final String prefixHariIni = _formatTanggalIso(DateTime.now());
      final transaksiHariIni = transaksiDb.where(
        (trx) => trx.tanggal.startsWith(prefixHariIni),
      );

      final int omzet = transaksiHariIni.fold(
        0,
        (total, trx) => total + trx.totalBelanja,
      );

      if (!mounted) return;
      setState(() {
        _katalog = produkDb;
        _omzetHariIni = omzet;
        _jumlahTransaksiHariIni = transaksiHariIni.length;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat data database: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  String _formatTanggalIso(DateTime dt) {
    final String y = dt.year.toString().padLeft(4, '0');
    final String m = dt.month.toString().padLeft(2, '0');
    final String d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _formatTanggalJam(DateTime dt) {
    final String tanggal = _formatTanggalIso(dt);
    final String hh = dt.hour.toString().padLeft(2, '0');
    final String mm = dt.minute.toString().padLeft(2, '0');
    final String ss = dt.second.toString().padLeft(2, '0');
    return '$tanggal $hh:$mm:$ss';
  }

  String _buatKodeStruk(DateTime dt) {
    final String y = dt.year.toString().padLeft(4, '0');
    final String m = dt.month.toString().padLeft(2, '0');
    final String d = dt.day.toString().padLeft(2, '0');
    final String urut = (_jumlahTransaksiHariIni + 1).toString().padLeft(3, '0');
    return 'TRX-$y$m$d-$urut';
  }

  List<String> get _daftarKategori {
    final kategoriUnik =
        _katalog.map((produk) => produk.kategori).toSet().toList()..sort();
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
        onSelesai: (uangBayar, kembalian) => _selesaikanTransaksi(
          items: items,
          totalBelanja: totalBelanja,
          uangBayar: uangBayar,
          kembalian: kembalian,
        ),
      ),
    );
  }

  Future<void> _selesaikanTransaksi({
    required List<ItemKeranjang> items,
    required int totalBelanja,
    required int uangBayar,
    required int kembalian,
  }) async {
    final DateTime sekarang = DateTime.now();
    final String rincianJson = jsonEncode(
      items
          .map(
            (item) => {
              'produk': item.produk.toMap(),
              'jumlah': item.jumlah,
            },
          )
          .toList(),
    );

    final transaksi = Transaksi(
      id: sekarang.microsecondsSinceEpoch.toString(),
      kodeStruk: _buatKodeStruk(sekarang),
      tanggal: _formatTanggalJam(sekarang),
      rincianItem: rincianJson,
      totalBelanja: totalBelanja,
      uangBayar: uangBayar,
      kembalian: kembalian,
    );

    try {
      await _dbHelper.insertTransaksi(transaksi);

      for (final item in items) {
        final int stokBaru = item.produk.stok - item.jumlah;
        await _dbHelper.updateStokProduk(item.produk.id, stokBaru);
      }

      final produkTerbaru = await _dbHelper.getAllProduk();
      if (!mounted) return;

      setState(() {
        _katalog = produkTerbaru;
        _keranjang.clear();
        _omzetHariIni += totalBelanja;
        _jumlahTransaksiHariIni += 1;
      });

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => DialogStrukBerhasil(
          transaksi: transaksi,
          items: items,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan transaksi: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _bukaRiwayatTransaksi() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => const RiwayatTransaksiScreen(),
      ),
    );
    await _muatDataAwal();
  }

  Future<void> _bukaDialogTambahProduk() async {
    final formKey = GlobalKey<FormState>();
    final namaController = TextEditingController();
    final kategoriController = TextEditingController(text: 'Makanan');
    final hargaController = TextEditingController();
    final stokController = TextEditingController();

    final bool? tersimpan = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.add_box_outlined),
              SizedBox(width: 8),
              Text('Tambah Produk Baru'),
            ],
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: namaController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Nama Produk',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nama produk wajib diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: kategoriController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Kategori',
                      hintText: 'Contoh: Makanan, Minuman, Camilan',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Kategori wajib diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: hargaController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Harga',
                      prefixText: 'Rp ',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final harga = int.tryParse(value?.trim() ?? '');
                      if (harga == null || harga <= 0) {
                        return 'Masukkan harga lebih dari 0';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: stokController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Stok Awal',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final stok = int.tryParse(value?.trim() ?? '');
                      if (stok == null || stok < 0) {
                        return 'Masukkan stok yang valid';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;

                final produkBaru = Produk(
                  id: 'P${DateTime.now().millisecondsSinceEpoch}',
                  nama: namaController.text.trim(),
                  kategori: kategoriController.text.trim(),
                  harga: int.parse(hargaController.text.trim()),
                  stok: int.parse(stokController.text.trim()),
                );

                await _dbHelper.insertProduk(produkBaru);
                if (!context.mounted) return;
                Navigator.of(context).pop(true);
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    namaController.dispose();
    kategoriController.dispose();
    hargaController.dispose();
    stokController.dispose();

    if (tersimpan == true) {
      await _muatDataAwal();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Produk baru berhasil disimpan.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final daftarProduk = _katalogTerfilter;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Kasir Mini UMKM',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            Text(
              'Omzet Hari Ini: ${KasirService.formatRupiah(_omzetHariIni)}',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colorScheme.onPrimary.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        actions: [
          IconButton(
            onPressed: _bukaDialogTambahProduk,
            icon: const Icon(Icons.add_box_outlined),
            tooltip: 'Tambah Produk / Stok Baru',
          ),
          IconButton(
            onPressed: _bukaRiwayatTransaksi,
            icon: const Icon(Icons.history),
            tooltip: 'Riwayat Transaksi',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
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
                      fillColor: colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.5),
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
                                    ?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                          itemCount: daftarProduk.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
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
