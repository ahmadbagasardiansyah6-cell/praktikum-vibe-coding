import 'package:flutter/material.dart';

import '../models/produk.dart';
import '../services/kasir_service.dart';

class KartuProduk extends StatelessWidget {
  final Produk produk;
  final int jumlahDiKeranjang;
  final VoidCallback onTambah;
  final VoidCallback onKurang;

  const KartuProduk({
    super.key,
    required this.produk,
    required this.jumlahDiKeranjang,
    required this.onTambah,
    required this.onKurang,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bool stokHabis = produk.stok <= 0;
    final bool stokMenipis = produk.stok > 0 && produk.stok <= 3;
    final bool mencapaiBatasStok = jumlahDiKeranjang >= produk.stok;

    return Card(
      elevation: 0,
      color: stokHabis
          ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.6)
          : colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: jumlahDiKeranjang > 0
              ? colorScheme.primary
              : colorScheme.outlineVariant,
          width: jumlahDiKeranjang > 0 ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: stokHabis
                    ? colorScheme.outlineVariant.withValues(alpha: 0.4)
                    : colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _ikonKategori(produk.kategori),
                color: stokHabis
                    ? colorScheme.onSurfaceVariant
                    : colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    produk.nama,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: stokHabis ? colorScheme.onSurfaceVariant : null,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          produk.kategori,
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: colorScheme.onSecondaryContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: stokHabis
                              ? colorScheme.errorContainer
                              : stokMenipis
                                  ? colorScheme.errorContainer
                                      .withValues(alpha: 0.55)
                                  : colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          stokHabis
                              ? 'Stok Habis'
                              : 'Sisa stok: ${produk.stok}',
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(
                                color: stokHabis || stokMenipis
                                    ? colorScheme.error
                                    : colorScheme.onSurfaceVariant,
                                fontWeight: stokHabis || stokMenipis
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    KasirService.formatRupiah(produk.harga),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: stokHabis
                              ? colorScheme.onSurfaceVariant
                              : colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton.outlined(
                  onPressed: jumlahDiKeranjang > 0 ? onKurang : null,
                  icon: const Icon(Icons.remove, size: 18),
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Kurangi',
                ),
                SizedBox(
                  width: 32,
                  child: Text(
                    '$jumlahDiKeranjang',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                IconButton.filled(
                  onPressed: !stokHabis && !mencapaiBatasStok ? onTambah : null,
                  icon: const Icon(Icons.add, size: 18),
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Tambah',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _ikonKategori(String kategori) {
    switch (kategori.toLowerCase()) {
      case 'minuman':
        return Icons.local_cafe_outlined;
      case 'makanan':
        return Icons.restaurant_outlined;
      case 'camilan':
        return Icons.cookie_outlined;
      default:
        return Icons.inventory_2_outlined;
    }
  }
}
