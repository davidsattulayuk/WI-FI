# 📱 WIFI.net - Flutter Mobile Application

Aplikasi Mobile Pengelolaan Internet RT/RW Net untuk **Tugas Akhir Mobile Programming**, terhubung secara real-time ke backend **CodeIgniter 4** dan database **MySQL XAMPP**.

---

## 🚀 Fitur Utama Aplikasi Mobile

### 👤 Pelanggan (Customer)
- **Login Akun:** Menggunakan Nama / No. HP / ID Pelanggan dan kata sandi (`wifi123`).
- **Beranda & Dashboard:**
  - Status koneksi (Online / Terhubung)
  - Detail paket WiFi aktif, kecepatan (Mbps), IP Router
  - Pengingat status tagihan (Lunas / Belum Lunas)
  - Akses cepat: Bayar Tagihan, Riwayat Struk, Lapor Gangguan, Ganti Sandi WiFi
- **Riwayat Tagihan:**
  - Riwayat tagihan 3 bulan (Agustus, September, Oktober 2026)
  - Status PAID / UNPAID & metode pembayaran
- **Pembayaran Tagihan:**
  - Pilihan metode bayar: Instant QRIS & Virtual Account Bank (BCA, Mandiri)
  - Simulasi konfirmasi pelunasan real-time ke database MySQL
- **Bantuan & Lapor Gangguan:**
  - Bantuan teknisi 24/7
  - Formulir kirim laporan kendala teknis (LOS Merah, Lemot, Modem Rusak, dll) langsung tersimpan di database backend
- **Akun Saya:**
  - Profil pelanggan terverifikasi
  - Info teknis perangkat (IP Router & MAC Address)
  - Modal ubah kata sandi dengan verifikasi kode OTP
  - Pengaturan notifikasi tagihan (on/off)

### 🛡️ Admin Bisnis (Portal WiFi Manager)
- **Login Admin:** Username `admin` / Password `admin123`
- **Ringkasan Finansial:**
  - Total pemasukan, total pengeluaran operasional, laba bersih
  - Statistik pelanggan: Total pelanggan, lunas, belum bayar, nonaktif
- **Kelola Pelanggan:**
  - Daftar seluruh pelanggan & paket
  - Tombol aksi cepat: Aktifkan / Nonaktifkan layanan internet pelanggan
- **Pengeluaran Operasional:**
  - Riwayat biaya pemeliharaan jaringan, kabel optik, dan perangkat cadangan

---

## 🛠️ Konfigurasi URL API Backend

File konfigurasi API terletak di:
`lib/services/api_service.dart`

```dart
// Untuk pengujian di Windows Desktop / Chrome / iOS:
static String baseUrl = 'http://localhost/wifi-net-api/public/api';

// Untuk pengujian di Android Emulator:
static String baseUrl = 'http://10.0.2.2/wifi-net-api/public/api';

// Untuk pengujian di HP Fisik (WiFi sama):
static String baseUrl = 'http://<IP_LAPTOP_ANDA>/wifi-net-api/public/api';
```

---

## ▶️ Cara Menjalankan Aplikasi Flutter

Pastikan backend CodeIgniter 4 dan MySQL di XAMPP sudah berjalan terlebih dahulu.

### 1. Jalankan di Windows Desktop:
```bash
flutter run -d windows
```

### 2. Jalankan di Android Emulator / Device:
```bash
flutter run -d android
```

### 3. Jalankan di Chrome (Web):
```bash
flutter run -d chrome
```

---

## 🔑 Akun Uji Coba

- **Pelanggan:**
  - Username: `Siti Aminah` / Password: `wifi123`
  - Username: `Rudi Hartono` / Password: `wifi123`
- **Admin:**
  - Username: `admin` / Password: `admin123`
