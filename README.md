<div align="center">

<img src="assets/images/logo.png" alt="Logo Campus Event" width="160">

# Campus Event

**Aplikasi mobile untuk panitia mengelola event kampus, pendaftar, dan kehadiran.**

![Flutter](https://img.shields.io/badge/Flutter-3.24-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.5-0175C2?logo=dart&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-sqflite-003B57?logo=sqlite&logoColor=white)
![Material 3](https://img.shields.io/badge/UI-Material%203-0B5DAA)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-3DDC84)

</div>

---

## Deskripsi

**Campus Event** adalah aplikasi pendaftaran event kampus yang dibangun dengan **Flutter**. Aplikasi ini membantu panitia mencatat event, mendata peserta, mendaftarkan peserta ke event, menandai kehadiran saat acara berlangsung, dan melihat rekap kehadiran dalam satu tempat.

Seluruh data disimpan secara lokal di perangkat menggunakan **SQLite**, sehingga aplikasi dapat dipakai tanpa koneksi internet.

Proyek ini dikerjakan secara berkelompok sebagai tugas mata kuliah, dengan kolaborasi melalui **Git dan GitHub**.

## Fitur Utama

| Modul | Fitur |
|---|---|
| **Autentikasi** | Registrasi akun panitia, login, logout, dan sesi login yang tersimpan sehingga pengguna tidak perlu masuk ulang setiap membuka aplikasi. Kata sandi disimpan dalam bentuk hash. |
| **Data Event** | Tambah, lihat, ubah, dan hapus event (nama, tanggal, jam, lokasi, kuota). Tanggal dipilih dengan `showDatePicker` dan jam dengan `showTimePicker`. Tersedia pencarian berdasarkan nama atau lokasi. |
| **Akan Datang dan Selesai** | Event otomatis dibagi menjadi tab **Akan Datang** dan **Selesai** berdasarkan tanggal. |
| **Data Peserta** | Tambah, lihat, ubah, dan hapus peserta (NIM, nama, program studi) dengan pencarian berdasarkan nama atau NIM. |
| **Pendaftaran** | Mendaftarkan peserta ke event, melihat daftar pendaftar per event, dan membatalkan pendaftaran. Indikator kuota ditampilkan secara langsung. |
| **Presensi** | Menandai peserta hadir dengan checkbox, dilengkapi filter **Semua / Hadir / Belum Hadir** dan pencarian peserta. |
| **Rekap Kehadiran** | Rekap jumlah hadir dibanding jumlah pendaftar per event, lengkap dengan persentase dan halaman detail per event. |
| **Dashboard** | Ringkasan jumlah event akan datang, total pendaftar, dan persentase kehadiran rata-rata. |
| **Tampilan** | Desain Material 3 yang konsisten di semua halaman, **mode terang dan gelap** (pilihan tersimpan), serta logo Campus Event sebagai ikon aplikasi. |

## Aturan Bisnis

Aturan berikut ditegakkan di lapisan service sehingga data tetap konsisten.

| Aturan | Keterangan |
|---|---|
| Kuota penuh | Pendaftaran ditolak jika jumlah pendaftar sudah mencapai kuota event. |
| Pendaftaran ganda | Peserta yang sudah terdaftar di suatu event tidak bisa mendaftar lagi di event yang sama. |
| Pendaftaran atomik | Pengecekan kuota, pengecekan duplikasi, dan penyimpanan dijalankan dalam satu transaksi database. |
| Perubahan kuota | Kuota tidak boleh diubah menjadi lebih kecil dari jumlah pendaftar saat ini. |
| Hapus event | Event yang sudah memiliki pendaftar tidak bisa dihapus sebelum pendaftarannya dibatalkan. |
| Hapus peserta | Peserta yang masih terdaftar di suatu event tidak bisa dihapus sebelum pendaftarannya dibatalkan. |
| NIM | NIM wajib diisi, hanya berupa angka, dan bersifat unik. |
| Status event | Event berstatus **Selesai** jika tanggalnya sudah lewat dari hari ini. Event yang berlangsung hari ini masih tergolong **Akan Datang**. |
| Username | Username bersifat unik, minimal 4 karakter. Kata sandi minimal 6 karakter. |

## Teknologi

| Komponen | Teknologi | Keterangan |
|---|---|---|
| Bahasa pemrograman | **Dart 3.5** | Bahasa utama aplikasi |
| Framework | **Flutter 3.24** | Antarmuka lintas platform dengan Material 3 |
| Database | **SQLite** lewat paket [`sqflite`](https://pub.dev/packages/sqflite) | Penyimpanan data lokal, dengan foreign key dan transaksi |
| Penyimpanan sederhana | [`shared_preferences`](https://pub.dev/packages/shared_preferences) | Sesi login dan pilihan tema |
| Keamanan | [`crypto`](https://pub.dev/packages/crypto) | Hash SHA-256 untuk kata sandi |
| Utilitas | [`path`](https://pub.dev/packages/path) | Penentuan lokasi file database |
| Font | **Poppins** (SIL Open Font License) | Dibundel di dalam aplikasi |
| Kontrol versi | **Git dan GitHub** | Kolaborasi dengan branch dan Pull Request |
| Pengujian | `flutter_test` | Unit test dan widget test |

## Struktur Folder

```
proyek-flutter-kelompok/
├── assets/
│   ├── fonts/                 # Poppins (Regular, Medium, Bold)
│   └── images/                # logo.png dan logo_mark.png
├── lib/
│   ├── main.dart              # Titik masuk aplikasi, tema, dan rute awal
│   ├── database/
│   │   └── db_helper.dart     # Pembuatan database dan semua tabel
│   ├── models/                # event.dart, peserta.dart, presensi.dart
│   ├── services/              # Logika data: auth, event, peserta, presensi
│   ├── screens/               # Halaman: login, register, dashboard, event,
│   │                          # peserta, pendaftaran, presensi, rekap
│   ├── theme/                 # app_theme.dart dan theme_controller.dart
│   └── widgets/               # Komponen UI bersama (kartu, tab, tombol, dll.)
├── test/
│   └── presensi_test.dart     # Pengujian model dan widget
├── android/  ios/             # Konfigurasi platform dan ikon aplikasi
└── pubspec.yaml               # Dependensi, aset, dan font
```

Arsitektur dipisah menjadi tiga lapisan agar mudah dikerjakan bersama dan dirawat:

- **Screens**: tampilan dan interaksi pengguna.
- **Services**: aturan bisnis dan akses database.
- **Models**: representasi data.

## Perancangan Database

Database bernama `event_kampus.db` (SQLite) dengan empat tabel. Relasi antara `event` dan `peserta` bersifat banyak ke banyak melalui tabel `pendaftaran`.

```mermaid
erDiagram
    USERS {
        int id PK
        string nama
        string username UK
        string password
    }
    EVENT {
        int id PK
        string nama
        string tanggal
        string jam
        string lokasi
        int kuota
    }
    PESERTA {
        int id PK
        string nim UK
        string nama
        string prodi
    }
    PENDAFTARAN {
        int id PK
        int event_id FK
        int peserta_id FK
        int hadir
    }
    EVENT ||--o{ PENDAFTARAN : memiliki
    PESERTA ||--o{ PENDAFTARAN : mengikuti
```

| Tabel | Kolom | Keterangan |
|---|---|---|
| `users` | `id`, `nama`, `username` (unik), `password` | Akun panitia. Kata sandi disimpan sebagai hash SHA-256. |
| `event` | `id`, `nama`, `tanggal`, `jam`, `lokasi`, `kuota` | Tanggal disimpan sebagai `yyyy-MM-dd` dan jam sebagai `HH:mm`. |
| `peserta` | `id`, `nim` (unik), `nama`, `prodi` | Data master peserta. |
| `pendaftaran` | `id`, `event_id`, `peserta_id`, `hadir` | `hadir` bernilai 0 (belum) atau 1 (hadir). Pasangan `event_id` dan `peserta_id` bersifat unik. |

Relasi pada `pendaftaran` memakai `ON DELETE CASCADE`, dan `PRAGMA foreign_keys` diaktifkan saat database dibuka.

## Prasyarat

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.24 atau lebih baru (Dart 3.5 atau lebih baru)
- Android Studio (untuk emulator Android dan Android SDK) atau Xcode (untuk iOS Simulator di Mac)
- Git

Pastikan lingkungan siap dengan:

```bash
flutter doctor
```

## Menjalankan Aplikasi

```bash
# 1. Clone repository
git clone https://github.com/agungkrisnayuda/proyek-flutter-kelompok.git
cd proyek-flutter-kelompok

# 2. Pasang dependensi
flutter pub get

# 3. Jalankan di emulator atau perangkat yang terhubung
flutter run
```

> **Catatan:** jalankan di emulator Android, iOS Simulator, atau macOS. Aplikasi **tidak mendukung web (Chrome)** karena `sqflite` tidak tersedia di platform web.

Data akun, event, dan peserta tersimpan di dalam masing-masing perangkat. Pada percobaan pertama, buat akun baru melalui halaman **Daftar**.

## Membuat APK

```bash
flutter build apk --release
```

Hasilnya berada di `build/app/outputs/flutter-apk/app-release.apk`.

> **Catatan rilis:** konfigurasi saat ini menandatangani APK dengan kunci debug, sehingga cukup untuk demo dan pengumpulan tugas. Untuk distribusi publik, ganti `applicationId` (saat ini `com.example.proyek_flutter_kelompok`) dan siapkan keystore rilis sendiri.

## Pengujian

```bash
flutter test
```

Pengujian saat ini mencakup:

- perhitungan model presensi, rekap, dan ringkasan dashboard (termasuk kasus nol pendaftar),
- tampilan label status dan progres kehadiran,
- validasi form peserta (NIM wajib diisi dan harus berupa angka).

Analisis kode statis dapat dijalankan dengan `flutter analyze`.

## Alur Kolaborasi

Tim bekerja dengan alur **satu fitur, satu branch**, lalu digabung melalui Pull Request.

```bash
git checkout main
git pull origin main                 # ambil versi terbaru
git checkout -b fitur-nama-fitur     # buat branch baru
# ... coding ...
git add .
git commit -m "Pesan commit yang jelas"
git push -u origin fitur-nama-fitur
```

Setelah itu buka repository di GitHub, buat **Pull Request** ke `main`, lalu lakukan **Merge** setelah dicek anggota lain. Ketentuan tim:

- Jangan mengerjakan langsung di `main`.
- Bagi tugas per fitur atau per file untuk menghindari conflict.
- `db_helper.dart` dipakai bersama, jadi beri tahu seluruh anggota sebelum mengubah struktur tabel.
- Jangan memasukkan data rahasia atau file pengaturan pribadi IDE ke repository.

## Tim Pengembang

| Nama | NIM | Peran | GitHub |
|---|---|---|---|
| [I Komang Gede Agung Krisna Yuda Kurniawan] | [2401010030] | Autentikasi (login dan register), Dashboard, Peserta dan Pendaftaran, UI dan tema | [@agungkrisnayuda](https://github.com/agungkrisnayuda) |
| [I Rai Agus Aditya Prayuda] | [2401010013] | [Data Event] | [@iRaapy] (https://github.com/iRaapy) |
| [I Kadek Anjuna Indra Praditya] | [2401010022] | [Presensi dan Rekap] | [@anjunaindra] (https://github.com/anjunaindra) |

**Informasi akademik**

- Mata kuliah: Pemrograman Mobile
- Dosen pengampu: Ida Bagus Kresna Sudiatmika
- Program studi dan kampus: Sistem Informasi, Universitas Primakara
- Tahun: 2026

## Keterbatasan dan Rencana Pengembangan

Proyek ini dibuat untuk keperluan pembelajaran, sehingga ada beberapa batasan yang terbuka untuk dikembangkan:

- Data tersimpan lokal per perangkat dan belum tersinkronisasi antar pengguna. Pengembangan berikutnya dapat memakai backend atau layanan cloud.
- Hash kata sandi memakai SHA-256 tanpa salt. Untuk produksi, gunakan algoritma khusus seperti bcrypt atau Argon2.
- Belum ada pembedaan peran pengguna (misalnya admin dan panitia biasa).
- Belum ada ekspor laporan kehadiran (PDF atau Excel).
- Belum ada pemindaian QR untuk presensi dan pengingat event.

## Kredit

- Font [Poppins](https://fonts.google.com/specimen/Poppins) oleh Indian Type Foundry, berlisensi SIL Open Font License 1.1.
- Logo Campus Event dibuat oleh tim untuk proyek ini.
