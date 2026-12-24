# motoSecure (Flutter)

## Setup
1. `flutter create motosecure` lalu salin folder `lib/` dan `firestore.rules` dari zip ini ke dalamnya (timpa `lib/`).
2. Tambah package:
   `flutter pub add firebase_core firebase_auth cloud_firestore google_fonts intl`
3. Buat project di Firebase Console, aktifkan Authentication (Email/Password) dan Cloud Firestore.
4. `dart pub global activate flutterfire_cli` lalu `flutterfire configure` (ini membuat `lib/firebase_options.dart`).
5. Tempel isi `firestore.rules` ke Firestore > Rules, lalu Publish.
6. `flutter run`

## Struktur data (satu user satu data)
users/{uid}/motors/{motorId}  -> nama, tipe, km
users/{uid}/motors/{motorId}/reminders/{oli|service|maintenance|cuci} -> intervalHari, jadwalBerikutnya, aktif
