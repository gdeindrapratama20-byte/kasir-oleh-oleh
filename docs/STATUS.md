# Status — Kasir Oleh-Oleh

## Fitur wajib
- Produk (nama, SKU, kategori, harga, stok) dan member (nama, telepon, saldo poin).
- Keranjang dan transaksi penjualan.
- Diskon grosir per item: 10% untuk kuantitas 12–23; 15% mulai 24.
- Poin member: 1 poin per Rp10.000 sesudah diskon; ditukar dengan nilai Rp100 per poin dalam kelipatan 100.
- Validasi stok sebelum checkout dan saat transaksi database.
- Laporan harian dan produk terlaris.
- Tema sistem/terang/gelap.

## Verifikasi
- `flutter analyze`: lulus tanpa temuan.
- `flutter test`: 3 tes lulus, termasuk contoh spesifikasi kuantitas 11, 12, dan 24.
- Build APK debug Android arm64: berhasil.

## Catatan
- QRIS hanya dicatat, tidak diproses oleh aplikasi.
- Database SQLite versi 2 menambahkan member dan data poin dengan migrasi dari versi sebelumnya.
- Bonus cetak/bagikan struk sebagai gambar belum dikerjakan.
