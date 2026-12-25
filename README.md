# motoSecure

Aplikasi mobile Flutter untuk mencatat dan mengingatkan perawatan sepeda motor.

**Masalah yang diselesaikan:** pemilik motor sering lupa jadwal ganti oli, servis, dan cuci, serta tidak punya catatan riwayat perawatannya.

## Identitas

| | |
|---|---|
| Nama | [ISI NAMA] |
| NIM | [ISI NIM] |
| Kelas | SI 5[ISI HURUF] |
| Mata kuliah | Pemrograman Mobile (SIF65005) |

## Fitur

- Registrasi, login, logout, reset dan ganti password, ubah nama
- Kelola beberapa motor: tambah, ubah, hapus, perbarui kilometer
- Pengingat ganti oli, servis, dan maintenance (berdasarkan hari dan kilometer)
- Jadwal cuci motor, sekali atau mingguan
- Riwayat perawatan dengan filter per jenis
- Notifikasi Android H-3, H-1, dan hari H

## Screenshot

| Login | Beranda | Jadwal |
|---|---|---|
| ![Login](screenshots/login.png) | ![Beranda](screenshots/beranda.png) | ![Jadwal](screenshots/jadwal.png) |

| Riwayat | Profil |
|---|---|
| ![Riwayat](screenshots/riwayat.png) | ![Profil](screenshots/profil.png) |

## Teknologi

- Flutter (>= 3.47) dan Dart 3, Material 3
- Backend: Firebase Authentication dan Cloud Firestore

| Paket (pub.dev) | Kegunaan |
|---|---|
| material_ui, cupertino_icons | Komponen UI dan ikon |
| firebase_core, firebase_auth, cloud_firestore | Autentikasi dan database |
| google_fonts | Font Montserrat |
| intl | Format tanggal |
| flutter_local_notifications, timezone, flutter_timezone | Notifikasi terjadwal |
| flutter_test, flutter_lints | Pengujian dan analisis kode |

**Aset:** logo, ikon aplikasi, dan splash screen dibuat dengan skrip Python (Pillow) yang ditulis dengan bantuan Claude. Ikon di dalam aplikasi memakai Material Icons.

## Cara menjalankan

1. Clone repositori ini, lalu masuk ke foldernya.
2. `flutter pub get`
3. Siapkan Firebase:
   - Buat proyek di Firebase Console.
   - Aktifkan Authentication (Email/Password) dan Firestore Database.
   - Jalankan `flutterfire configure`.
   - Salin isi `firestore.rules` ke tab Rules di Firestore, lalu Publish.
4. `flutter run`

Pengujian: `flutter analyze` dan `flutter test`

## Unduhan

- APK release: [ISI TAUTAN GITHUB RELEASES]
- Video penjelasan: [ISI TAUTAN VIDEO]

## Pemakaian AI

Proyek ini dibantu Claude (Anthropic) untuk: notifikasi lokal, edit dan hapus motor, perbarui kilometer, konfigurasi build Android, logo dan splash screen, serta penyusunan Database.
