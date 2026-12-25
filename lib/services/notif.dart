import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzd;
import 'package:timezone/timezone.dart' as tz;

import '../models.dart';
import 'db.dart';
import 'jadwal_notif.dart';

/// Notifikasi lokal (Android). Dijadwalkan ulang tiap data berubah.
class Notif {
  static final _p = FlutterLocalNotificationsPlugin();
  static bool get _android => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  static Future<void> _antrian = Future.value();

  static Future<void> init() async {
    if (!_android) return;
    tzd.initializeTimeZones();
    final zona = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zona.identifier));
    await _p.initialize(
      settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher')),
    );
  }

  static Future<void> mintaIzin() async {
    if (!_android) return;
    await _p
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static Future<void> tes() async {
    if (!_android) return;
    await mintaIzin();
    await _p.show(
      id: 999,
      title: 'motoSecure',
      body: 'Notifikasi berhasil.',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails('pengingat', 'Pengingat motor',
            importance: Importance.high, priority: Priority.high),
      ),
    );
  }

  // Diantrikan supaya dua sinkronisasi tidak tabrakan.
  static Future<void> sinkron(List<Doc> motors) => _antri(() => _sinkron(motors));
  static Future<void> hapusSemua() => _antri(() => _p.cancelAll());

  static Future<void> _antri(Future<void> Function() kerja) {
    if (!_android) return Future.value();
    return _antrian = _antrian.then((_) => kerja()).catchError((Object e) {
      debugPrint('Notif gagal: $e');
    });
  }

  static Future<void> _sinkron(List<Doc> motors) async {
    final p = (await Db.pengaturan().first);
    final daftar = <Agenda>[];
    for (final m in motors) {
      final nama = '${m.data()['nama']}';
      final r = await m.reference.collection('reminders').get();
      for (final d in r.docs) {
        final x = d.data();
        if (x['aktif'] == false) continue;
        daftar.addAll(jadwalNotif(
          judul: '${Jenis.dari('${x['jenis']}').label} - $nama',
          waktu: (x['jadwalBerikutnya'] as Timestamp).toDate(),
          pengaturan: p,
        ));
      }
      final c = await m.reference.collection('jadwal_cuci').get();
      for (final d in c.docs) {
        final x = d.data();
        final t = (x['tanggal'] as Timestamp).toDate();
        for (var i = 0; i < (x['mingguan'] == true ? 4 : 1); i++) {
          daftar.addAll(jadwalNotif(
            judul: 'Cuci Motor - $nama',
            waktu: DateTime(t.year, t.month, t.day + 7 * i, t.hour, t.minute),
            pengaturan: p,
          ));
        }
      }
    }
    daftar.sort((a, b) => a.kapan.compareTo(b.kapan));

    await _p.cancelAll();
    var id = 0;
    for (final a in daftar.take(60)) {
      await _p.zonedSchedule(
        id: id++,
        title: a.judul,
        body: a.isi,
        scheduledDate: tz.TZDateTime.from(a.kapan, tz.local),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails('pengingat', 'Pengingat motor',
              importance: Importance.high, priority: Priority.high),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }
}
