# Brief: Kasir Oleh-Oleh

## Tujuan
Membantu toko oleh-oleh kecil melayani transaksi lebih cepat, menjaga stok, dan melihat penjualan harian dari satu aplikasi Android.

## Pengguna
Pemilik toko dan kasir yang memakai ponsel atau tablet Android di meja kasir.

## Fitur utama
- Cari dan pilih produk berdasarkan kategori; dukung varian rasa/ukuran dan stok.
- Keranjang transaksi dengan kuantitas, diskon, total, metode pembayaran tunai atau QRIS.
- Simpan transaksi dan tampilkan ringkasan struk yang siap dibagikan atau dicetak.
- Kelola produk, kategori, harga, dan stok.
- Laporan penjualan harian dan daftar transaksi.

## Arah visual
Hangat dan rapi, dengan warna krem seperti kemasan oleh-oleh, aksen hijau daun, dan oranye mangga. Angka harga dan total harus mudah dibaca saat toko ramai.

## Asumsi
- Platform Android, bahasa Indonesia, mata uang Rupiah.
- Fokus pada satu toko dan satu perangkat; transaksi tersimpan lokal agar kasir dapat bekerja tanpa internet. Skema Supabase disiapkan untuk sinkronisasi setelah kredensial proyek tersedia.
- Belum ada login jarak jauh pada versi awal. Pembayaran QRIS dicatat sebagai metode pembayaran; aplikasi tidak memproses pembayaran langsung.
- Tidak ada pajak atau biaya layanan bawaan; pemilik dapat mengatur diskon per transaksi.
