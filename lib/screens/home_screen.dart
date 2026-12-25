import '../services/db.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import 'detail_pengingat_screen.dart';

class HomeScreen extends StatelessWidget {
  final Doc motor;
  final VoidCallback onBukaJadwal;
  const HomeScreen({super.key, required this.motor, required this.onBukaJadwal});

  @override
  Widget build(BuildContext context) {
    final m = motor.data();
    final user = FirebaseAuth.instance.currentUser;
    final nama = (user?.displayName?.isNotEmpty ?? false) ? user!.displayName! : 'Rider';
    final km = fmtKm(m['km'] ?? 0);

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          decoration: const BoxDecoration(
            color: C.biru,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
          ),
          child: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                Text('Halo, $nama',
                    style: const TextStyle(color: Color(0xFFCFE0FF), fontSize: 14)),
                const Text('motoSecure',
                    style: TextStyle(
                        color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                      color: Colors.white, borderRadius: BorderRadius.circular(20)),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${m['nama']}',
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 4),
                            Text('${(m['tipe'] as String).toUpperCase()} · $km km',
                                style: const TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w600, color: C.abu)),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Perbarui KM',
                        icon: const Icon(Icons.speed, color: C.biru),
                        onPressed: () => _ubahKm(context, m),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                            color: C.biruMuda, borderRadius: BorderRadius.circular(20)),
                        child: const Text('AKTIF',
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w800, color: C.biru)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(24, 24, 24, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Pengingat Terdekat',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: motor.reference.collection('reminders').orderBy('jadwalBerikutnya').snapshots(),
            builder: (context, snap) {
              if (!snap.hasData) return const Center(child: CircularProgressIndicator());
              final docs = snap.data!.docs.where((d) => d.data()['jenis'] != 'cuci').toList();
              return ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                children: [
                  for (final d in docs) _tile(context, d, m),
                  _CuciTile(motor: motor, onTap: onBukaJadwal),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _ubahKm(BuildContext context, Map<String, dynamic> m) async {
    final c = TextEditingController(text: '${m['km'] ?? 0}');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Perbarui Kilometer'),
        content: AppField(label: 'KILOMETER', hint: '12480', c: c, type: TextInputType.number),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Simpan')),
        ],
      ),
    );
    final km = int.tryParse(c.text.trim());
    if (ok != true || km == null) return;
    await Db.ubahMotor(motor.reference, nama: '${m['nama']}', km: km);
  }

  Widget _tile(BuildContext context, Doc d, Map<String, dynamic> m) {
    final data = d.data();
    final jenis = Jenis.dari(data['jenis'] as String);
    final aktif = data['aktif'] as bool? ?? true;
    final jadwal = (data['jadwalBerikutnya'] as Timestamp).toDate();
    final km = (m['km'] as num?)?.toInt() ?? 0;
    final lewat = aktif &&
        lewatKm(km, (data['kmTerakhir'] as num?)?.toInt() ?? km,
            (data['intervalKm'] as num?)?.toInt() ?? 0);
    final b = lewat
        ? (teks: 'CEK KM', bg: C.merah, fg: Colors.white)
        : badgeHari(sisaHari(jadwal), aktif: aktif);
    final ket = jenis == Jenis.maintenance
        ? 'Rantai, ban, rem, aki'
        : 'Tiap ${data['intervalHari']} hari';
    return ReminderCard(
      icon: jenis.icon,
      judul: jenis.label,
      ket: ket,
      badge: b.teks,
      badgeBg: b.bg,
      badgeFg: b.fg,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DetailPengingatScreen(
            motor: motor.reference,
            reminder: d.reference,
            jenis: jenis,
            motorKm: (m['km'] as num?)?.toInt() ?? 0,
          ),
        ),
      ),
    );
  }
}

class _CuciTile extends StatelessWidget {
  final Doc motor;
  final VoidCallback onTap;
  const _CuciTile({required this.motor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: motor.reference.collection('jadwal_cuci').orderBy('tanggal').limit(1).snapshots(),
      builder: (context, snap) {
        final docs = snap.data?.docs ?? [];
        if (docs.isEmpty) {
          return ReminderCard(
            icon: Jenis.cuci.icon,
            judul: 'Jadwal Cuci',
            ket: 'Belum ada jadwal',
            badge: 'ATUR',
            badgeBg: C.biru,
            badgeFg: Colors.white,
            onTap: onTap,
          );
        }
        final d = docs.first.data();
        final t = (d['tanggal'] as Timestamp).toDate();
        final sisa = sisaHari(t);
        final b = badgeHari(sisa);
        return ReminderCard(
          icon: Jenis.cuci.icon,
          judul: 'Jadwal Cuci',
          ket: d['mingguan'] == true ? 'Seminggu sekali' : DateFormat('d MMM · HH.mm', 'id_ID').format(t),
          badge: sisa == 1 ? 'BESOK' : b.teks,
          badgeBg: sisa == 1 ? C.biru : b.bg,
          badgeFg: sisa == 1 ? Colors.white : b.fg,
          onTap: onTap,
        );
      },
    );
  }
}