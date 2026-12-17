# RAY STORE — Game Top Up & Account Store

Aplikasi mobile berbasis Flutter untuk layanan penjualan top up game dan jual beli akun game. RAY STORE dibuat sebagai proyek Ujian Akhir Semester (UAS) mata kuliah Mobile Programming.

## Identitas Mahasiswa

- **Nama:** RAZIB AYDIN YASIR
- **NIM:** 701240084
- **Program Studi:** Sistem Informasi
- **Fakultas:** Sains dan Teknologi
- **Universitas:** UIN Sulthan Thaha Saifuddin Jambi
- **Mata Kuliah:** Mobile Programming

## Deskripsi Aplikasi

RAY STORE merupakan aplikasi toko digital yang menyediakan katalog produk game, keranjang belanja, checkout, dan riwayat transaksi. Aplikasi memiliki dua jenis pengguna, yaitu User dan Admin, dengan hak akses dan fitur yang berbeda.

## Fitur Aplikasi

### Fitur User

- Registrasi dan login pengguna.
- Melihat katalog produk.
- Melihat detail produk.
- Melihat galeri beberapa gambar produk.
- Menambahkan produk ke keranjang.
- Mengatur jumlah produk dalam keranjang.
- Melakukan checkout.
- Melihat riwayat transaksi dan status transaksi.
- Mengelola profil dan logout.

### Fitur Admin

- Dashboard admin.
- Menambahkan produk.
- Mengedit informasi produk.
- Menghapus produk.
- Mengelola gambar produk hingga 5 gambar.
- Mengelola transaksi pengguna.
- Memperbarui status transaksi.
- Melihat dan mengelola data pengguna.

## Teknologi yang Digunakan

- **Flutter:** Framework pengembangan aplikasi.
- **Dart:** Bahasa pemrograman.
- **SQLite (sqflite):** Penyimpanan data lokal.
- **Provider:** State management.
- **Shared Preferences:** Penyimpanan preferensi dan data sesi.
- **Image Picker:** Pemilihan gambar produk.
- **Crypto:** Pengolahan hash untuk kebutuhan autentikasi.
- **Path Provider:** Pengelolaan lokasi penyimpanan file.


## Tampilan Aplikasi

### 1. Dashboard User
![Dashboard User](screenshots/home.png)

### 2. Katalog Produk
![Katalog Produk](screenshots/catalog.png)

### 3. Detail Produk
![Detail Produk](screenshots/product_detail.png)

### 4. Keranjang Belanja
![Keranjang Belanja](screenshots/cart.png)

### 5. Checkout
![Checkout](screenshots/checkout.png)

### 6. Riwayat Transaksi
![Riwayat Transaksi](screenshots/transaction_history.png)

### 7. Dashboard Admin
![Dashboard Admin](screenshots/admin_dashboard.png)

### 8. Kelola Produk
![Kelola Produk](screenshots/manage_products.png)

## Cara Menjalankan Aplikasi

Pastikan Flutter dan Android SDK sudah terpasang.

1. Clone repository:

   ```bash
   git clone https://github.com/razibbanvaliblee/uas-mobile-701240084-ray-store.git
   ```

2. Masuk ke folder proyek:

   ```bash
   cd uas-mobile-701240084-ray-store
   ```

3. Instal dependensi:

   ```bash
   flutter pub get
   ```

4. Jalankan aplikasi:

   ```bash
   flutter run
   ```

## Pengujian Aplikasi

Hasil pengujian yang telah dilakukan:

- Pengujian login pengguna.
- Pengujian katalog dan detail produk.
- Pengujian keranjang dan checkout.
- Pengujian riwayat transaksi.
- Pengujian dashboard admin.
- Pengujian tambah, edit, dan hapus produk.
- Pengujian galeri multi-gambar.
- Pengujian pengelolaan transaksi.
- Pengujian sinkronisasi status transaksi.
- Pengujian manajemen pengguna.

Pengujian teknis:

- `flutter analyze` — No issues found.
- `flutter test` — All tests passed.

## Catatan Penyimpanan Data

Aplikasi menggunakan SQLite sebagai database lokal. Data produk dan transaksi tersimpan pada perangkat masing-masing, sehingga data antarperangkat tidak otomatis tersinkronisasi.

## File APK

- **Nama file:** `app-release.apk`
- **Unduh APK:** [https://drive.google.com/file/d/15pBWIiIwiLE-xH1EAO42uJx9YQ7u7b_a/view?usp=drive_link](https://drive.google.com/file/d/15pBWIiIwiLE-xH1EAO42uJx9YQ7u7b_a/view?usp=drive_link)

## GitHub Release

- **Versi:** v1.0.0
- **Unduh APK melalui GitHub:** [RAY STORE v1.0.0](https://github.com/razibbanvaliblee/uas-mobile-701240084-ray-store/releases/latest)

## Video Demonstrasi

[Tonton Video Demonstrasi RAY STORE](https://drive.google.com/file/d/18P7x9WRCWRm--pn4XJu8X34JXJdB59Q6/view?usp=drive_link)

## Repository

[GitHub RAY STORE](https://github.com/razibbanvaliblee/uas-mobile-701240084-ray-store)

---

**RAY STORE — Game Top Up & Account Store**

Dikembangkan sebagai proyek Ujian Akhir Semester (UAS) mata kuliah Mobile Programming.

## Sumber Aset dan Referensi

- **Logo aplikasi:** dibuat menggunakan desain pribadi dengan bantuan AI.
- **Ikon aplikasi:** dibuat berdasarkan identitas visual RAY STORE.
- **Splash screen:** dibuat menggunakan desain pribadi dengan bantuan AI.
- **Gambar produk:** diperoleh dari seller yang menawarkan akun game untuk dijual dan digunakan sebagai ilustrasi produk dalam katalog aplikasi.

Aset visual tersebut digunakan untuk kebutuhan pengembangan dan demonstrasi proyek UAS RAY STORE.


