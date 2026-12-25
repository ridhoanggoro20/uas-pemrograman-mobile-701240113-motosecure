import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models.dart';

/// Semua data ada di users/{uid}/..., jadi satu user = satu data.
class Db {
  static final _fs = FirebaseFirestore.instance;

  /// id motor yang sedang dipakai (null = motor pertama)
  static final ValueNotifier<String?> motorAktif = ValueNotifier<String?>(null);

  static String get uid => FirebaseAuth.instance.currentUser!.uid;

  static Ref user() => _fs.collection('users').doc(uid);
  static CollectionReference<Map<String, dynamic>> motors() => user().collection('motors');

  // ---------- Motor ----------
  static Future<String> buatMotor({
    required String nama,
    required String tipe,
    required int km,
  }) async {
    final ref = motors().doc();
    final batch = _fs.batch();
    batch.set(ref, {
      'nama': nama,
      'tipe': tipe,
      'km': km,
      'dibuat': FieldValue.serverTimestamp(),
    });
    final now = DateTime.now();
    for (final j in Jenis.values) {
      if (j == Jenis.cuci) continue;
      var hari = j.defaultHari;
      if (j == Jenis.oli && tipe == 'sport') hari = 45;
      batch.set(ref.collection('reminders').doc(j.name), {
        'jenis': j.name,
        'intervalHari': hari,
        'intervalKm': j.defaultKm,
        'jadwalBerikutnya': Timestamp.fromDate(now.add(Duration(days: hari))),
        'terakhir': Timestamp.fromDate(now),
        'kmTerakhir': km,
        if (j == Jenis.oli) 'jenisOli': oliDefault(tipe),
        'aktif': true,
      });
    }
    final besok = DateTime(now.year, now.month, now.day + 1, 16);
    batch.set(ref.collection('jadwal_cuci').doc(), {
      'tanggal': Timestamp.fromDate(besok),
      'judul': 'Cuci Motor Rutin',
      'tempat': '',
      'mingguan': true,
    });
    // Offline: tulisan tetap tersimpan lokal, jangan tunggu server selamanya.
    await batch.commit().timeout(const Duration(seconds: 8), onTimeout: () {});
    return ref.id;
  }

  static Future<void> ubahMotor(Ref motor, {required String nama, required int km}) =>
      motor.update({'nama': nama, 'km': km});

  /// Firestore tidak otomatis menghapus subcollection, jadi dihapus satu-satu.
  static Future<void> hapusMotor(Ref motor) async {
    final refs = <Ref>[];
    for (final c in ['reminders', 'jadwal_cuci', 'riwayat']) {
      final s = await motor.collection(c).get();
      refs.addAll(s.docs.map((d) => d.reference));
    }
    refs.add(motor); // motor paling akhir
    for (var i = 0; i < refs.length; i += 400) {
      final b = _fs.batch();
      for (final r in refs.skip(i).take(400)) {
        b.delete(r);
      }
      await b.commit();
    }
    if (motorAktif.value == motor.id) motorAktif.value = null;
  }

  // ---------- Pengingat ----------
  static Future<void> tandaiSelesai({
    required Ref motor,
    required Ref reminder,
    required Jenis jenis,
    required int intervalHari,
    required int km,
  }) async {
    final now = DateTime.now();
    final b = _fs.batch();
    b.update(reminder, {
      'jadwalBerikutnya': Timestamp.fromDate(now.add(Duration(days: intervalHari))),
      'terakhir': Timestamp.fromDate(now),
      'kmTerakhir': km,
    });
    b.update(motor, {'km': km});
    b.set(motor.collection('riwayat').doc(), {
      'jenis': jenis.name,
      'tanggal': Timestamp.fromDate(now),
      'km': km,
    });
    await b.commit();
  }

  static Future<void> ubahInterval(
    Ref reminder, {
    required int intervalHari,
    required int intervalKm,
    String? jenisOli,
    required DateTime terakhir,
  }) =>
      reminder.update({
        'intervalHari': intervalHari,
        'intervalKm': intervalKm,
        'jadwalBerikutnya': Timestamp.fromDate(terakhir.add(Duration(days: intervalHari))),
        'jenisOli': ?jenisOli,
      });

  static Future<void> setAktif(Ref reminder, bool aktif) => reminder.update({'aktif': aktif});

  // ---------- Jadwal cuci ----------
  static Future<void> tambahCuci(Ref motor, DateTime waktu, String tempat, bool mingguan) =>
      motor.collection('jadwal_cuci').add({
        'tanggal': Timestamp.fromDate(waktu),
        'judul': 'Cuci Motor Rutin',
        'tempat': tempat,
        'mingguan': mingguan,
      });

  static Future<void> selesaiCuci(Ref motor, Doc doc) async {
    final d = doc.data();
    final tgl = (d['tanggal'] as Timestamp).toDate();
    final now = DateTime.now();
    final b = _fs.batch();
    b.set(motor.collection('riwayat').doc(), {
      'jenis': 'cuci',
      'tanggal': Timestamp.fromDate(now),
      'km': null,
    });
    if (d['mingguan'] == true) {
      var next = tgl;
      while (!next.isAfter(now)) {
        next = next.add(const Duration(days: 7));
      }
      b.update(doc.reference, {'tanggal': Timestamp.fromDate(next)});
    } else {
      b.delete(doc.reference);
    }
    await b.commit();
  }

  // ---------- Pengaturan notifikasi ----------
  static Stream<Map<String, dynamic>> pengaturan() => user().snapshots().map(
      (s) => Map<String, dynamic>.from((s.data()?['pengaturan'] as Map?) ?? {}));

  static Future<void> simpanPengaturan(Map<String, dynamic> p) =>
      user().set({'pengaturan': p}, SetOptions(merge: true));
}

String pesanAuth(FirebaseAuthException e) {
  switch (e.code) {
    case 'invalid-credential':
    case 'wrong-password':
    case 'user-not-found':
      return 'Email atau password salah';
    case 'email-already-in-use':
      return 'Email sudah terdaftar';
    case 'weak-password':
      return 'Password minimal 6 karakter';
    case 'invalid-email':
      return 'Format email salah';
    case 'requires-recent-login':
      return 'Login ulang dulu, lalu coba lagi';
    default:
      return 'Terjadi kesalahan: ${e.code}';
  }
}