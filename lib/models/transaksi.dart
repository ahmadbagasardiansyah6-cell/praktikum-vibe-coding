class Transaksi {
  final String id;
  final String kodeStruk;
  final String tanggal;
  final String rincianItem;
  final int totalBelanja;
  final int uangBayar;
  final int kembalian;

  const Transaksi({
    required this.id,
    required this.kodeStruk,
    required this.tanggal,
    required this.rincianItem,
    required this.totalBelanja,
    required this.uangBayar,
    required this.kembalian,
  });

  Transaksi copyWith({
    String? id,
    String? kodeStruk,
    String? tanggal,
    String? rincianItem,
    int? totalBelanja,
    int? uangBayar,
    int? kembalian,
  }) {
    return Transaksi(
      id: id ?? this.id,
      kodeStruk: kodeStruk ?? this.kodeStruk,
      tanggal: tanggal ?? this.tanggal,
      rincianItem: rincianItem ?? this.rincianItem,
      totalBelanja: totalBelanja ?? this.totalBelanja,
      uangBayar: uangBayar ?? this.uangBayar,
      kembalian: kembalian ?? this.kembalian,
    );
  }

  factory Transaksi.fromMap(Map<String, dynamic> map) {
    return Transaksi(
      id: map['id'] as String,
      kodeStruk: map['kodeStruk'] as String,
      tanggal: map['tanggal'] as String,
      rincianItem: map['rincianItem'] as String,
      totalBelanja: (map['totalBelanja'] as num).toInt(),
      uangBayar: (map['uangBayar'] as num).toInt(),
      kembalian: (map['kembalian'] as num).toInt(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'kodeStruk': kodeStruk,
      'tanggal': tanggal,
      'rincianItem': rincianItem,
      'totalBelanja': totalBelanja,
      'uangBayar': uangBayar,
      'kembalian': kembalian,
    };
  }
}
