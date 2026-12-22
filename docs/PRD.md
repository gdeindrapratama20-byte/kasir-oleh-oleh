# PRD — Kasir Oleh-Oleh

## Ringkasan
Kasir Oleh-Oleh adalah aplikasi Android untuk toko oleh-oleh kecil. Aplikasi mempercepat pencatatan penjualan, mengurangi salah hitung, memantau stok, dan memberi ringkasan omzet. Data disimpan di SQLite pada perangkat dan dapat digunakan tanpa internet. Skema Supabase dengan RLS disertakan sebagai dasar sinkronisasi ketika proyek dan kredensial disiapkan.

## Target pengguna
- Pemilik toko oleh-oleh yang mengelola katalog dan memeriksa penjualan.
- Kasir yang perlu menemukan produk dengan cepat dan menyelesaikan transaksi.

## User stories
- Sebagai kasir, saya ingin mencari produk atau memilih kategori agar barang masuk ke keranjang dengan cepat.
- Sebagai kasir, saya ingin mengubah jumlah dan memberi diskon agar total sesuai pesanan.
- Sebagai kasir, saya ingin mencatat tunai atau QRIS lalu melihat ringkasan transaksi.
- Sebagai pemilik, saya ingin memperbarui harga dan stok produk.
- Sebagai pemilik, saya ingin melihat omzet dan jumlah transaksi per hari.
- Sebagai pemilik, saya ingin transaksi tetap tersimpan saat offline.

## Daftar layar
| ID | Nama | Tujuan | Komponen utama | Navigasi |
|---|---|---|---|---|
| kasir | Kasir | Memilih produk dan menyiapkan pesanan | Pencarian, kategori, kartu produk, keranjang, subtotal, tombol Bayar | Produk, Riwayat, Laporan |
| pembayaran | Pembayaran | Menyelesaikan transaksi dan mengonfirmasi pembayaran | Total, pilihan Tunai/QRIS, nominal diterima, kembalian, Simpan Transaksi | Kembali ke Kasir, Struk |
| produk | Produk | Mengelola daftar barang dan stok | Pencarian, filter stok, daftar produk, tombol tambah | Form Produk, Kasir |
| laporan | Laporan | Memeriksa performa toko | Filter tanggal, omzet, jumlah transaksi, produk terlaris, transaksi terbaru | Detail Transaksi, Kasir |

## Alur pengguna utama
1. Kasir membuka layar Kasir dan mencari “dodol” atau memilih kategori.
2. Kasir menambahkan produk ke keranjang, mengubah jumlah, dan meninjau total.
3. Kasir menekan Bayar, memilih Tunai atau QRIS, lalu memasukkan nominal jika tunai.
4. Aplikasi menyimpan transaksi, mengurangi stok, dan menampilkan ringkasan struk.
5. Kasir memulai transaksi berikutnya; pemilik dapat membuka Laporan untuk melihat omzet.

## Model data (Supabase)
- `shops`: id, name, currency, created_at.
- `profiles`: id (auth user), shop_id, display_name, role (`owner`/`cashier`).
- `categories`: id, shop_id, name, sort_order, archived_at.
- `products`: id, shop_id, category_id, name, variant, sku, price, stock, low_stock_threshold, active, updated_at.
- `sales`: id, shop_id, cashier_id, subtotal, discount, total, payment_method, amount_received, change_due, sync_status, created_at.
- `sale_items`: id, sale_id, product_id, product_name, variant, unit_price, quantity, line_total.

Semua tabel toko memakai Row Level Security berdasarkan `shop_id` pengguna yang masuk. Transaksi dan item transaksi dicatat dalam satu operasi database. Implementasi aplikasi saat ini menggunakan SQLite lokal; autentikasi dan sinkronisasi Supabase belum diaktifkan.

## Non-goals
- Pemrosesan dana atau integrasi gateway pembayaran.
- Akuntansi, pajak kompleks, pembelian ke pemasok, dan multi-cabang.
- Dukungan printer Bluetooth pada versi pertama.

## Asumsi
- Harga ditampilkan sebagai Rupiah tanpa desimal.
- QRIS hanya metode pembayaran yang dicatat oleh kasir.
- Diskon diterapkan per transaksi dan nominalnya disimpan.
- Katalog awal dimasukkan pemilik; belum ada impor massal.
- Koneksi internet tersedia sesekali untuk sinkronisasi Supabase.
