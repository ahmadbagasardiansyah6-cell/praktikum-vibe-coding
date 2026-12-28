import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/item_keranjang.dart';
import '../models/transaksi.dart';
import 'kasir_service.dart';

class StrukService {
  StrukService._();

  static const String _namaToko = 'KEDAI & WARUNG UMKM LOKAL';
  static const String _alamatToko = 'Jl. Merdeka No. 12, Kec. Sukamaju';
  static const String _garisPemisah = '--------------------------------';

  static Future<void> cetakAtauBagikanStruk({
    required Transaksi transaksi,
    required List<ItemKeranjang> items,
  }) async {
    final pdf = pw.Document();
    final fontRegular = pw.Font.courier();
    final fontBold = pw.Font.courierBold();

    final gayaNormal = pw.TextStyle(font: fontRegular, fontSize: 9);
    final gayaTebal = pw.TextStyle(font: fontBold, fontSize: 9);
    final gayaJudul = pw.TextStyle(font: fontBold, fontSize: 10);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            mainAxisSize: pw.MainAxisSize.min,
            children: [
              pw.Center(
                child: pw.Text(
                  _namaToko,
                  style: gayaJudul,
                  textAlign: pw.TextAlign.center,
                ),
              ),
              pw.SizedBox(height: 2),
              pw.Center(
                child: pw.Text(
                  _alamatToko,
                  style: gayaNormal,
                  textAlign: pw.TextAlign.center,
                ),
              ),
              pw.SizedBox(height: 6),
              pw.Center(child: pw.Text(_garisPemisah, style: gayaNormal)),
              pw.SizedBox(height: 4),
              _barisInfo('No. Struk', transaksi.kodeStruk, gayaNormal),
              _barisInfo('Tanggal', transaksi.tanggal, gayaNormal),
              pw.SizedBox(height: 4),
              pw.Center(child: pw.Text(_garisPemisah, style: gayaNormal)),
              pw.SizedBox(height: 4),
              ...items.map(
                (item) => pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 4),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(item.produk.nama, style: gayaTebal),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(
                            '${item.jumlah} x ${KasirService.formatRupiah(item.produk.harga)}',
                            style: gayaNormal,
                          ),
                          pw.Text(
                            KasirService.formatRupiah(item.subtotal),
                            style: gayaNormal,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              pw.SizedBox(height: 2),
              pw.Center(child: pw.Text(_garisPemisah, style: gayaNormal)),
              pw.SizedBox(height: 4),
              _barisInfo(
                'Total Tagihan',
                KasirService.formatRupiah(transaksi.totalBelanja),
                gayaTebal,
              ),
              _barisInfo(
                'Tunai Diterima',
                KasirService.formatRupiah(transaksi.uangBayar),
                gayaNormal,
              ),
              _barisInfo(
                'Kembalian',
                KasirService.formatRupiah(transaksi.kembalian),
                gayaNormal,
              ),
              pw.SizedBox(height: 6),
              pw.Center(child: pw.Text(_garisPemisah, style: gayaNormal)),
              pw.SizedBox(height: 6),
              pw.Center(
                child: pw.Text(
                  'Terima Kasih Atas Kunjungan Anda',
                  style: gayaTebal,
                  textAlign: pw.TextAlign.center,
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      name: '${transaksi.kodeStruk}.pdf',
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  static pw.Widget _barisInfo(
    String label,
    String nilai,
    pw.TextStyle gaya,
  ) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 1),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: gaya),
          pw.SizedBox(width: 8),
          pw.Flexible(
            child: pw.Text(
              nilai,
              style: gaya,
              textAlign: pw.TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
