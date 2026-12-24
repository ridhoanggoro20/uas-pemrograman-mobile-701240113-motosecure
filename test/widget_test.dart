import 'package:flutter_test/flutter_test.dart';
import 'package:motosecure/services/jadwal_notif.dart';

void main() {
  final now = DateTime(2026, 1, 1, 8);

  test('semua aktif menghasilkan H-3, H-1, hari H', () {
    final a = jadwalNotif(
        judul: 'Oli', waktu: DateTime(2026, 1, 10), pengaturan: {}, sekarang: now);
    expect(a.map((e) => e.kapan.day), [7, 9, 10]);
  });

  test('yang sudah lewat dan yang dimatikan tidak dijadwalkan', () {
    final a = jadwalNotif(
        judul: 'Oli', waktu: DateTime(2026, 1, 2), pengaturan: {'h0': false}, sekarang: now);
    expect(a.map((e) => e.kapan.day), [1]);
  });
}
