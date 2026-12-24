import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../services/db.dart';
import '../theme.dart';
import '../widgets.dart';

class DetailPengingatScreen extends StatelessWidget {
  final Ref motor, reminder;
  final Jenis jenis;
  final int motorKm;
  const DetailPengingatScreen({
    super.key,
    required this.motor,
    required this.reminder,
    required this.jenis,
    required this.motorKm,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: C.bg,
        elevation: 0,
        centerTitle: true,
        title: Text(jenis.label, style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Ubah interval',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _edit(context),
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: reminder.snapshots(),
        builder: (context, snap) {
          final d = snap.data?.data();
          if (d == null) return const Center(child: CircularProgressIndicator());

          final jadwal = (d['jadwalBerikutnya'] as Timestamp).toDate();
          final terakhir = (d['terakhir'] as Timestamp?)?.toDate() ?? DateTime.now();
          final intervalHari = (d['intervalHari'] as num?)?.toInt() ?? jenis.defaultHari;
          final intervalKm = (d['intervalKm'] as num?)?.toInt() ?? jenis.defaultKm;
          final kmTerakhir = (d['kmTerakhir'] as num?)?.toInt() ?? motorKm;
          final aktif = d['aktif'] as bool? ?? true;
          final sisa = sisaHari(jadwal);

          final totalHari = jadwal.difference(terakhir).inDays;
          final lewatHari = DateTime.now().difference(terakhir).inDays;
          final pHari = totalHari <= 0 ? 1.0 : (lewatHari / totalHari).clamp(0.0, 1.0).toDouble();
          final kmPakai = math.max(0, motorKm - kmTerakhir);
          final pKm = intervalKm <= 0 ? 0.0 : (kmPakai / intervalKm).clamp(0.0, 1.0).toDouble();
          final progress = math.max(pHari, pKm);

          final besar = sisa < 0 ? '${-sisa} HARI TELAT' : (sisa == 0 ? 'HARI INI' : '$sisa HARI');
          var sub = DateFormat('EEEE, d MMM yyyy', 'id_ID').format(jadwal);
          if (intervalKm > 0) sub += ' · ${fmtKm(kmPakai)} / ${fmtKm(intervalKm)} km';

          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration:
                    BoxDecoration(color: C.biru, borderRadius: BorderRadius.circular(24)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('JADWAL BERIKUTNYA',
                        style: TextStyle(
                            color: Color(0xFFCFE0FF), fontSize: 13, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text(besar,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 44, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text(sub, style: const TextStyle(color: Color(0xFFCFE0FF), fontSize: 13)),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 12,
                        backgroundColor: C.biruTua,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _baris('Interval',
                  intervalKm > 0 ? '${fmtKm(intervalKm)} km / $intervalHari hari' : '$intervalHari hari'),
              _baris('Terakhir', DateFormat('d MMM yyyy', 'id_ID').format(terakhir)),
              if (jenis == Jenis.oli) _baris('Jenis oli', '${d['jenisOli'] ?? '-'}'),
              StreamBuilder<Map<String, dynamic>>(
                stream: Db.pengaturan(),
                builder: (context, s) =>
                    _baris('Ingatkan saya', ingatkanTeks(s.data ?? <String, dynamic>{})),
              ),
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: C.garis, width: 2),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text('Pengingat aktif',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                    ),
                    Switch(
                      value: aktif,
                      activeThumbColor: C.biru,
                      onChanged: (v) => Db.setAktif(reminder, v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              BigButton(text: 'TANDAI SELESAI', onTap: () => _selesai(context, intervalHari)),
            ],
          );
        },
      ),
    );
  }

  Widget _baris(String label, String isi) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: C.garis, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: C.abu)),
            const SizedBox(height: 2),
            Text(isi, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          ],
        ),
      );

  Future<void> _selesai(BuildContext context, int intervalHari) async {
    final kmC = TextEditingController(text: '$motorKm');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tandai Selesai'),
        content: AppField(
            label: 'KILOMETER SEKARANG', hint: '12480', c: kmC, type: TextInputType.number),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Simpan')),
        ],
      ),
    );
    if (ok != true) return;
    final km = math.max(motorKm, int.tryParse(kmC.text.trim()) ?? motorKm);
    await Db.tandaiSelesai(
        motor: motor, reminder: reminder, jenis: jenis, intervalHari: intervalHari, km: km);
    if (context.mounted) {
      toast(context, '${jenis.label} ditandai selesai');
      Navigator.pop(context);
    }
  }

  Future<void> _edit(BuildContext context) async {
    final snap = await reminder.get();
    final d = snap.data();
    if (d == null || !context.mounted) return;
    final hari = TextEditingController(text: '${d['intervalHari'] ?? jenis.defaultHari}');
    final km = TextEditingController(text: '${d['intervalKm'] ?? jenis.defaultKm}');
    final oli = TextEditingController(text: '${d['jenisOli'] ?? ''}');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah Interval'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppField(label: 'INTERVAL (HARI)', hint: '60', c: hari, type: TextInputType.number),
              const SizedBox(height: 14),
              AppField(label: 'INTERVAL (KM)', hint: '2000', c: km, type: TextInputType.number),
              if (jenis == Jenis.oli) ...[
                const SizedBox(height: 14),
                AppField(label: 'JENIS OLI', hint: '10W-30 Matic', c: oli),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Simpan')),
        ],
      ),
    );
    if (ok != true) return;
    await Db.ubahInterval(
      reminder,
      intervalHari: math.max(1, int.tryParse(hari.text.trim()) ?? jenis.defaultHari),
      intervalKm: int.tryParse(km.text.trim()) ?? 0,
      jenisOli: jenis == Jenis.oli ? oli.text.trim() : null,
      terakhir: (d['terakhir'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}