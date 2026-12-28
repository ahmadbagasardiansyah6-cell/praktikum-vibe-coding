import '../models/produk.dart';

class KasirService {
  KasirService._();

  static List<Produk> ambilKatalogAwal() {
    return const [
      Produk(
        id: 'P001',
        nama: 'Kopi Susu Gula Aren',
        kategori: 'Minuman',
        harga: 15000,
        stok: 10,
      ),
      Produk(
        id: 'P002',
        nama: 'Roti Bakar Cokelat',
        kategori: 'Makanan',
        harga: 12000,
        stok: 8,
      ),
      Produk(
        id: 'P003',
        nama: 'Es Teh Manis',
        kategori: 'Minuman',
        harga: 5000,
        stok: 20,
      ),
      Produk(
        id: 'P004',
        nama: 'Nasi Goreng Spesial',
        kategori: 'Makanan',
        harga: 18000,
        stok: 5,
      ),
      Produk(
        id: 'P005',
        nama: 'Keripik Singkong',
        kategori: 'Camilan',
        harga: 8000,
        stok: 2,
      ),
    ];
  }

  static String formatRupiah(int nominal) {
    final bool isNegatif = nominal < 0;
    final String angka = nominal.abs().toString();
    final StringBuffer buffer = StringBuffer();

    for (int i = 0; i < angka.length; i++) {
      final int posisiDariBelakang = angka.length - i;
      buffer.write(angka[i]);
      if (posisiDariBelakang > 1 && posisiDariBelakang % 3 == 1) {
        buffer.write('.');
      }
    }

    return '${isNegatif ? '-' : ''}Rp ${buffer.toString()}';
  }

  static String? validasiUangBayar(String? value, int totalBelanja) {
    final String? teks = value?.trim();
    if (teks == null || teks.isEmpty) {
      return 'Uang bayar tidak boleh kosong';
    }

    final int? uangBayar = int.tryParse(teks);
    if (uangBayar == null) {
      return 'Masukkan nominal angka yang valid';
    }

    if (uangBayar < 0) {
      return 'Nominal uang bayar tidak boleh negatif';
    }

    if (uangBayar < totalBelanja) {
      return 'Uang bayar kurang dari total belanja (${formatRupiah(totalBelanja)})';
    }

    return null;
  }
}
