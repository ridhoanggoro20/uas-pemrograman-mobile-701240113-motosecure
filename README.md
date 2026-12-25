# motoSecure

Aplikasi Flutter pengingat perawatan motor (Firebase Auth dan Cloud Firestore).

## Fitur
- Daftar, masuk, reset dan ganti password, ubah nama
- Banyak motor: tambah, edit, hapus, perbarui kilometer
- Pengingat oli, service, maintenance (berdasarkan hari dan km)
- Jadwal cuci sekali atau mingguan
- Riwayat dengan filter
- Notifikasi Android H-3, H-1, dan hari H

## Menjalankan
1. `flutter pub get`
2. Siapkan Firebase: `flutterfire configure`, lalu publish `firestore.rules`
3. `flutter run`
