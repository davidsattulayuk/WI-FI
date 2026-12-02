# 📶 WIFI.net - Backend API & Database Service (CodeIgniter 4 + MySQL XAMPP)

Proyek backend API RESTful untuk **Tugas Akhir Mobile Programming** (Aplikasi Mobile Pengelolaan Internet RT/RW Net). Dibangun menggunakan **CodeIgniter 4 (CI4)** dan database **MySQL** yang berjalan di **XAMPP**.

---

## 📌 1. Informasi Lingkungan & Spesifikasi
- **Framework:** CodeIgniter 4 (v4.5.8)
- **Bahasa Pemrograman:** PHP 8.1+
- **Database Server:** MySQL / MariaDB (XAMPP Port 3306)
- **Web Server:** Apache (XAMPP Port 80) / PHP Spark (Port 8080)
- **Nama Database:** `db_wifi_net`
- **Base URL Apache:** `http://localhost/wifi-net-api/public/`
- **Base URL Spark:** `http://localhost:8080/`

---

## 🗄️ 2. Struktur Database (`db_wifi_net`)

1. **`users`**: Menyimpan data autentikasi dan akun pelanggan serta admin.
   - Kolom: `id`, `account_code`, `name`, `username`, `password`, `role`, `customer_id`, `service_status`, `subscription_fee`, `package_name`, `speed_mbps`, `ip_router`, `mac_address`, `payment_status`, `notifications_enabled`, `created_at`, `updated_at`.
2. **`invoices`**: Riwayat tagihan per periode pelanggan (Agustus 2026, September 2026, Oktober 2026).
   - Kolom: `id`, `invoice_number`, `user_id`, `period`, `package_name`, `amount`, `issued_date`, `due_date`, `status`, `paid_at`, `paid_via`.
3. **`expenses`**: Catatan pengeluaran operasional jaringan ISP.
   - Kolom: `id`, `expense_code`, `title`, `category`, `amount`, `incurred_at`, `note`.
4. **`tickets`**: Laporan gangguan teknis dari pelanggan.
   - Kolom: `id`, `user_id`, `category`, `description`, `status`.
5. **`payment_methods`**: Master metode pembayaran (QRIS, VA BCA, Mandiri, BRI, BSI).

File dump SQL lengkap tersedia di: [`db_wifi_net.sql`](file:///c:/Users/Lenovo/Documents/Tugas%20Akhir%20Mobile%20Programming/WI-FI/backend_ci4/db_wifi_net.sql).

---

## 🔑 3. Akun Uji Coba (Demo Credentials)

| Tipe Akun | Nama / Username | Password | Keterangan |
|---|---|---|---|
| **Admin** | `admin` | `admin123` | Akses penuh dashboard admin, keuangan, dan kelola pelanggan |
| **Pelanggan 1** | `Siti Aminah` atau `081234567806` | `wifi123` | Tagihan lunas (Rp 150.000, 20 Mbps) |
| **Pelanggan 2** | `Rudi Hartono` atau `081234567805` | `wifi123` | Tagihan belum lunas (Rp 150.000, 20 Mbps) |
| **Pelanggan 3** | `Dedi Irawan` atau `WIFI-18028` | `wifi123` | Tagihan lunas (Rp 200.000, 30 Mbps) |
| **Pelanggan 4** | `Nina Marlina` atau `081234567808` | `wifi123` | Tagihan belum lunas (Rp 300.000, 20 Mbps) |
| **Pelanggan 5** | `Ahmad Fauzi` atau `081234567809` | `wifi123` | Tagihan lunas (Rp 350.000, 50 Mbps) |

---

## 🚀 4. Cara Menjalankan Proyek

### Opsi A: Menggunakan XAMPP Apache (Otomatis Aktif)
Proyek ini sudah ditautkan ke direktori XAMPP di `C:\xampp\htdocs\wifi-net-api`.
1. Pastikan modul **Apache** dan **MySQL** di XAMPP Control Panel sudah dalam status **Start / Running**.
2. Buka browser dan akses halaman dokumentasi & live API tester di:
   👉 **`http://localhost/wifi-net-api/public/`**

### Opsi B: Menggunakan CodeIgniter Spark
Jika ingin menjalankan server development terpisah:
```bash
cd "c:\Users\Lenovo\Documents\Tugas Akhir Mobile Programming\WI-FI\backend_ci4"
php spark serve
```
Akses di: `http://localhost:8080/`

---

## 📡 5. Daftar Endpoint API

### 🔐 Autentikasi
- `POST /api/auth/login` - Login Pelanggan atau Admin
- `POST /api/auth/logout` - Keluar sesi
- `GET /api/auth/me` - Ambil profil pengguna saat ini
- `POST /api/auth/change-password` - Ubah kata sandi (OTP untuk pelanggan, kata sandi lama untuk admin)

### 👤 Pelanggan
- `GET /api/customer/dashboard` - Data ringkasan beranda pelanggan
- `GET /api/customer/billing` - Riwayat tagihan 3 bulan
- `POST /api/customer/pay` - Konfirmasi pelunasan tagihan
- `GET /api/customer/invoice` - Detail invoice per periode
- `POST /api/customer/notification` - Pengaturan pengingat notifikasi
- `GET /api/customer/payment-methods` - Daftar metode pembayaran

### 🛠️ Admin
- `GET /api/admin/dashboard` - Statistik bisnis, ringkasan laba bersih, pemasukan, pengeluaran, pembayaran terbaru
- `GET /api/admin/customers` - Daftar seluruh pelanggan
- `POST /api/admin/customers/update-service` - Ubah biaya langganan, paket, dan kecepatan pelanggan
- `POST /api/admin/customers/{id}/toggle-status` - Aktifkan atau nonaktifkan layanan pelanggan
- `GET /api/admin/payments` - Laporan pembayaran pelanggan (filter: all, paid, unpaid)
- `GET /api/admin/expenses` - Daftar pengeluaran operasional
- `POST /api/admin/expenses` - Tambah pengeluaran baru

### 🎫 Laporan Gangguan (Tickets)
- `POST /api/tickets` - Buat laporan gangguan teknis baru
- `GET /api/tickets` - Daftar seluruh laporan gangguan
- `POST /api/tickets/{id}/status` - Ubah status tiket gangguan
