import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

typedef Doc = QueryDocumentSnapshot<Map<String, dynamic>>;
typedef Ref = DocumentReference<Map<String, dynamic>>;

enum Jenis {
  oli('Ganti Oli', Icons.oil_barrel_outlined, 60, 2000),
  service('Service Berkala', Icons.build_outlined, 120, 4000),
  maintenance('Maintenance', Icons.settings_outlined, 30, 1000),
  cuci('Cuci Motor', Icons.local_car_wash_outlined, 7, 0);

  final String label;
  final IconData icon;
  final int defaultHari;
  final int defaultKm;
  const Jenis(this.label, this.icon, this.defaultHari, this.defaultKm);

  static Jenis dari(String s) =>
      Jenis.values.firstWhere((e) => e.name == s, orElse: () => Jenis.oli);
}

const tipeMotor = [
  {'id': 'matic', 'nama': 'Matic', 'ket': 'Skuter, tinggal gas'},
  {'id': 'manual', 'nama': 'Manual', 'ket': 'Bebek & kopling, tetap irit'},
  {'id': 'sport', 'nama': 'Sport', 'ket': 'Performa tinggi, rawat ekstra'},
];

String oliDefault(String tipe) =>
    tipe == 'sport' ? '10W-40 Sport' : (tipe == 'manual' ? '10W-40' : '10W-30 Matic');

String fmtKm(num n) => NumberFormat.decimalPattern('id_ID').format(n);

int sisaHari(DateTime jadwal) {
  final now = DateTime.now();
  return DateTime(jadwal.year, jadwal.month, jadwal.day)
      .difference(DateTime(now.year, now.month, now.day))
      .inDays;
}

String ingatkanTeks(Map<String, dynamic> p) {
  if (p['notif'] == false) return 'Mati';
  final l = <String>[];
  if (p['h3'] != false) l.add('H-3');
  if (p['h1'] != false) l.add('H-1');
  if (p['h0'] != false) l.add('hari H');
  if (l.isEmpty) return 'Mati';
  if (l.length == 1) return l.first;
  return '${l.sublist(0, l.length - 1).join(', ')} & ${l.last}';
}

bool lewatKm(int km, int kmTerakhir, int interval) =>
    interval > 0 && km - kmTerakhir >= interval;
