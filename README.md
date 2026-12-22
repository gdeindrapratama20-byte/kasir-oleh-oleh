# Kasir Oleh-Oleh

Aplikasi kasir Android Flutter minimalis untuk toko oleh-oleh, dengan database lokal dan mode terang/gelap.

## Fitur

- Data produk: nama, SKU, kategori, harga, dan stok.
- Data member: nama, nomor telepon, dan saldo poin.
- Keranjang transaksi serta pembayaran tunai dan pencatatan QRIS.
- Diskon grosir per produk: 10% untuk 12–23 buah, 15% untuk 24 buah atau lebih.
- Poin member: 1 poin per Rp10.000 nilai belanja setelah diskon; dibulatkan ke bawah.
- Penukaran poin saat pembayaran: 100 poin = Rp10.000, hanya kelipatan 100.
- Validasi stok saat menambahkan produk dan saat transaksi disimpan.
- Laporan penjualan harian dan tiga produk terlaris.
- Pilihan mode terang, gelap, atau mengikuti sistem yang tersimpan pada perangkat.

## APK Android

APK debug arm64 tersedia di `app/build/app/outputs/flutter-apk/app-debug.apk`. Salin ke HP untuk memasang, atau gunakan `adb install -r app/build/app/outputs/flutter-apk/app-debug.apk` bila perangkat sudah terdeteksi ADB.

## Menjalankan dari sumber

Dari folder `app`, jalankan `flutter pub get`, kemudian `flutter run`. Untuk membuat ulang APK: `flutter build apk --debug --target-platform android-arm64`.

`flutter analyze` bersih, 3 tes unit lulus, dan build APK arm64 berhasil. Tes unit mencakup contoh diskon 11/12/24 barang dari spesifikasi.

## Catatan

QRIS hanya dicatat sebagai metode pembayaran; aplikasi tidak memproses pembayaran QRIS. Data disimpan lokal di SQLite. Struk sebagai gambar adalah fitur bonus dari spesifikasi dan belum disertakan.
"# kasir-oleh-oleh" 
