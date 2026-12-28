TUGAS PRAKTIKUM PEMROGRAMAN MOBILE
Nama : Ahmad Bagas Ardiansyah
NIM  : 701240031
Kelas : 5A Sistem Informasi

link repository github : 
https://github.com/ahmadbagasardiansyah6-cell/praktikum-vibe-coding



# Kasir Mini UMKM

Aplikasi kasir (*Point of Sale*) Android berbasis **Flutter Material 3** yang dirancang untuk membantu pelaku UMKM (kedai, warung, dan usaha kecil) mencatat penjualan harian, mengelola stok produk secara lokal, memantau omzet, serta mencetak atau membagikan struk belanja dalam format PDF.

## Tujuan & Kegunaan

- **Mempercepat proses transaksi** dengan antarmuka kasir yang sederhana, pencarian cepat, dan filter kategori produk.
- **Menjaga akurasi stok** melalui validasi batas stok saat item masuk ke keranjang dan pengurangan stok otomatis setelah transaksi selesai.
- **Menyimpan data secara permanen offline** menggunakan SQLite sehingga katalog produk, stok, dan riwayat transaksi tidak hilang saat aplikasi ditutup.
- **Memudahkan rekap keuangan** dengan ringkasan *Omzet Hari Ini* di halaman utama dan *Total Omzet Keseluruhan* di halaman riwayat.
- **Mendukung struk digital & cetak** berukuran kertas kasir thermal (`roll80`) yang bisa dipratinjau, dicetak, atau dibagikan (misalnya ke WhatsApp).

## Fitur Utama

### 1. Katalog Produk, Pencarian & Filter Kategori
- Memuat daftar produk dari SQLite (otomatis mengisi 5 produk awal jika database masih kosong).
- Pencarian produk berdasarkan nama secara *real-time*.
- Filter kategori menggunakan `ChoiceChip` horizontal (`Semua`, `Makanan`, `Minuman`, `Camilan`, dan kategori baru yang ditambahkan).
- Indikator stok visual (peringatan warna merah saat stok menipis atau habis).

### 2. Keranjang Belanja & Validasi Stok
- Tombol tambah (`+`) dan kurang (`-`) pada setiap kartu produk.
- Mencegah penambahan item melebihi stok yang tersedia.
- Bilah ringkasan keranjang di bagian bawah layar berisi jumlah item, total harga (format Rupiah), dan tombol **Bayar Sekarang** (aktif hanya jika keranjang tidak kosong).

### 3. Checkout & Validasi Pembayaran
- Dialog rincian item keranjang dan total tagihan.
- Input nominal uang bayar (khusus angka) dengan validasi kosong, angka tidak valid, negatif, dan kurang dari total belanja.
- Chip nominal cepat (**Uang Pas**, **Rp 50.000**, **Rp 100.000**).
- Perhitungan kembalian otomatis secara langsung.

### 4. Penyimpanan Permanen SQLite (`kasir_umkm.db`)
- Database lokal berbasis `sqflite` dengan 2 tabel:
  - **`produk`**: `id`, `nama`, `kategori`, `harga`, `stok`.
  - **`transaksi`**: `id`, `kodeStruk`, `tanggal`, `rincianItem` (JSON), `totalBelanja`, `uangBayar`, `kembalian`.
- Menggunakan parameter `whereArgs` untuk mencegah SQL Injection.
- Transaksi baru disimpan otomatis ke SQLite sekaligus memperbarui sisa stok masing-masing produk.

### 5. Tambah Produk Baru
- Form dialog tervalidasi yang dapat diakses dari ikon `+` di `AppBar` halaman kasir untuk menambahkan produk baru beserta kategori, harga, dan stok awalnya langsung ke SQLite.

### 6. Cetak & Bagikan Struk PDF
- Dialog konfirmasi sukses (`DialogStrukBerhasil`) muncul otomatis setelah transaksi selesai.
- Menghasilkan file PDF struk ukuran kertas kasir (`PdfPageFormat.roll80`) dengan font monospace (`Courier`) melalui `pdf` dan `printing`.
- Isi struk mencakup:
  - Nama toko (`KEDAI & WARUNG UMKM LOKAL`) dan alamat singkat.
  - Nomor struk (`TRX-YYYYMMDD-XXX`) serta tanggal/jam transaksi.
  - Rincian item (`jumlah x harga satuan` dan subtotal rata kanan).
  - Total Tagihan, Tunai Diterima, Kembalian, dan ucapan terima kasih.

### 7. Riwayat Transaksi & Cetak Ulang Struk
- Menampilkan seluruh transaksi tersimpan dari SQLite dengan urutan terbaru di atas dan dukungan tarik untuk muat ulang (`RefreshIndicator`).
- Kartu ringkasan **Total Omzet Keseluruhan** beserta jumlah transaksi.
- Tombol **Cetak Ulang Struk** pada setiap transaksi dengan mem-parsing kembali `rincianItem` berformat JSON.

## Produk Awal (Seed Data)

Saat pertama kali dijalankan dengan tabel `produk` kosong, aplikasi otomatis mengisi 5 produk berikut:

| ID | Nama Produk | Kategori | Harga | Stok Awal |
| --- | --- | --- | ---: | ---: |
| `P001` | Kopi Susu Gula Aren | Minuman | Rp 15.000 | 10 |
| `P002` | Roti Bakar Cokelat | Makanan | Rp 12.000 | 8 |
| `P003` | Es Teh Manis | Minuman | Rp 5.000 | 20 |
| `P004` | Nasi Goreng Spesial | Makanan | Rp 18.000 | 5 |
| `P005` | Keripik Singkong | Camilan | Rp 8.000 | 2 |

## Arsitektur & Struktur Folder

Aplikasi menggunakan `StatefulWidget` + `setState()` dengan pemisahan tanggung jawab (*clean separation*):

```text
lib/
├── main.dart                          # Entry point & konfigurasi tema Material 3 (Colors.indigo)
├── models/
│   ├── item_keranjang.dart            # Model immutable item di keranjang beserta getter subtotal
│   ├── produk.dart                    # Model immutable produk (copyWith, fromMap, toMap)
│   └── transaksi.dart                 # Model immutable transaksi (kodeStruk, rincianItem JSON, dll.)
├── services/
│   ├── database_helper.dart           # Singleton SQLite (seed data & CRUD produk/transaksi)
│   ├── kasir_service.dart             # Katalog awal, formatter Rupiah, validasi uang bayar
│   └── struk_service.dart             # Generator & preview/cetak/bagikan struk PDF (roll80)
├── widgets/
│   ├── dialog_checkout.dart           # Dialog pembayaran, chip nominal cepat, hitung kembalian
│   ├── dialog_struk_berhasil.dart     # Dialog sukses transaksi + tombol cetak/bagikan struk
│   └── kartu_produk.dart              # Kartu produk dengan badge stok dan stepper +/-
└── screens/
    ├── kasir_screen.dart              # Halaman utama kasir, pencarian, filter, omzet hari ini
    └── riwayat_transaksi_screen.dart  # Daftar riwayat transaksi, total omzet, cetak ulang struk
```

## Teknologi & Package

- **Flutter** (Material 3, tema `ColorScheme.fromSeed(seedColor: Colors.indigo)`)
- **Dart SDK** `^3.13.4`
- [`sqflite`](https://pub.dev/packages/sqflite) `^2.4.8` — penyimpanan database SQLite lokal
- [`path`](https://pub.dev/packages/path) `^1.9.1` — pembentukan path file database lintas platform
- [`pdf`](https://pub.dev/packages/pdf) `^3.14.0` — pembuatan dokumen struk PDF
- [`printing`](https://pub.dev/packages/printing) `^6.0.0` — pratinjau, cetak thermal/PDF, dan berbagi struk

## Cara Menjalankan

1. Pastikan Flutter SDK sudah terpasang dan perangkat/emulator Android aktif.
2. Ambil seluruh dependensi:
   ```bash
   flutter pub get
   ```
3. Periksa kualitas kode (opsional):
   ```bash
   flutter analyze
   ```
4. Jalankan aplikasi:
   ```bash
   flutter run
   ```
