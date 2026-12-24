import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../services/db.dart';
import '../theme.dart';
import '../widgets.dart';

class _Occ {
  final DateTime waktu;
  final Doc doc;
  final bool base;
  _Occ(this.waktu, this.doc, this.base);
}

class JadwalCuciScreen extends StatefulWidget {
  final Doc motor;
  const JadwalCuciScreen({super.key, required this.motor});
  @override
  State<JadwalCuciScreen> createState() => _JadwalCuciScreenState();
}

class _JadwalCuciScreenState extends State<JadwalCuciScreen> {
  DateTime _pilih = DateTime.now();

  bool _sama(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
  DateTime _tgl(DateTime d) => DateTime(d.year, d.month, d.day);

  DateTime get _senin => _tgl(_pilih).subtract(Duration(days: _pilih.weekday - 1));

  List<_Occ> _occs(List<Doc> docs) {
    final awal = _tgl(DateTime.now());
    final batas = awal.add(const Duration(days: 120));
    final out = <_Occ>[];
    for (final d in docs) {
      final data = d.data();
      final t = (data['tanggal'] as Timestamp).toDate();
      out.add(_Occ(t, d, true));
      if (data['mingguan'] == true) {
        var x = t.add(const Duration(days: 7));
        while (x.isBefore(batas)) {
          if (!x.isBefore(awal)) out.add(_Occ(x, d, false));
          x = x.add(const Duration(days: 7));
        }
      }
    }
    out.sort((a, b) => a.waktu.compareTo(b.waktu));
    return out;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: widget.motor.reference.collection('jadwal_cuci').orderBy('tanggal').snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final occs = _occs(snap.data!.docs);
          final hariItu = occs.where((o) => _sama(o.waktu, _pilih)).toList();
          final nanti =
              occs.where((o) => _tgl(o.waktu).isAfter(_tgl(_pilih))).take(5).toList();

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                  children: [
                    const Text('Jadwal Cuci',
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                    Row(
                      children: [
                        Expanded(
                          child: Text(DateFormat('MMMM yyyy', 'id_ID').format(_pilih),
                              style: const TextStyle(color: C.abu, fontSize: 14)),
                        ),
                        IconButton(
                          icon: const Icon(Icons.chevron_left),
                          onPressed: () =>
                              setState(() => _pilih = _pilih.subtract(const Duration(days: 7))),
                        ),
                        IconButton(
                          icon: const Icon(Icons.chevron_right),
                          onPressed: () =>
                              setState(() => _pilih = _pilih.add(const Duration(days: 7))),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        for (var i = 0; i < 7; i++) _hari(_senin.add(Duration(days: i)), occs),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text(DateFormat('EEEE, d MMM', 'id_ID').format(_pilih),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 12),
                    if (hariItu.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text('Tidak ada jadwal cuci di hari ini',
                            style: TextStyle(color: C.abu)),
                      ),
                    for (final o in hariItu) _kartuBiru(o),
                    if (nanti.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Text('Berikutnya',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 12),
                      for (final o in nanti) _kartuPutih(o),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: BigButton(text: '+ TAMBAH JADWAL', onTap: _tambah),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _hari(DateTime d, List<_Occ> occs) {
    final dipilih = _sama(d, _pilih);
    final hariIni = _sama(d, DateTime.now());
    final ada = occs.any((o) => _sama(o.waktu, d));
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _pilih = d),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: dipilih ? C.biru : (hariIni ? C.biruMuda : Colors.white),
            borderRadius: BorderRadius.circular(14),
            border: dipilih || hariIni ? null : Border.all(color: C.garis, width: 2),
          ),
          child: Column(
            children: [
              Text(DateFormat('E', 'id_ID').format(d).toUpperCase(),
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: dipilih ? const Color(0xFFCFE0FF) : C.abu)),
              const SizedBox(height: 6),
              Text('${d.day}',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: dipilih ? Colors.white : (hariIni ? C.biru : C.navy))),
              const SizedBox(height: 4),
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ada ? (dipilih ? Colors.white : C.biru) : Colors.transparent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kartuBiru(_Occ o) {
    final d = o.doc.data();
    final terlambat = o.base && o.waktu.isBefore(DateTime.now());
    final tempat = (d['tempat'] as String?)?.trim() ?? '';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: C.biru, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${d['judul'] ?? 'Cuci Motor Rutin'}',
                    style: const TextStyle(
                        color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(
                    'Pukul ${DateFormat('HH.mm').format(o.waktu)}${tempat.isEmpty ? '' : ' · $tempat'}',
                    style: const TextStyle(color: Color(0xFFCFE0FF), fontSize: 13)),
                const SizedBox(height: 8),
                Wrap(spacing: 6, children: [
                  if (d['mingguan'] == true) _chip('ULANG MINGGUAN'),
                  if (terlambat) _chip('TERLAMBAT'),
                ]),
              ],
            ),
          ),
          if (o.base)
            IconButton(
              tooltip: 'Tandai selesai',
              icon: const Icon(Icons.check_circle_outline, color: Colors.white),
              onPressed: () async {
                await Db.selesaiCuci(widget.motor.reference, o.doc);
                if (mounted) toast(context, 'Cuci ditandai selesai');
              },
            ),
          IconButton(
            tooltip: 'Hapus jadwal',
            icon: const Icon(Icons.delete_outline, color: Colors.white),
            onPressed: () => _hapus(o),
          ),
        ],
      ),
    );
  }

  Widget _chip(String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: C.biruTua, borderRadius: BorderRadius.circular(10)),
        child: Text(t,
            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
      );

  Widget _kartuPutih(_Occ o) {
    final d = o.doc.data();
    return ReminderCard(
      icon: Jenis.cuci.icon,
      judul: '${d['judul'] ?? 'Cuci Motor Rutin'}',
      ket: DateFormat('EEEE, d MMM · HH.mm', 'id_ID').format(o.waktu),
      badge: 'LIHAT',
      badgeBg: C.biruMuda,
      badgeFg: C.biru,
      onTap: () => setState(() => _pilih = o.waktu),
    );
  }

  Future<void> _hapus(_Occ o) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus jadwal?'),
        content: const Text('Jadwal ini (termasuk pengulangannya) akan dihapus.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (ok == true) await o.doc.reference.delete();
  }

  Future<void> _tambah() async {
    var tgl = _pilih;
    var jam = const TimeOfDay(hour: 16, minute: 0);
    var mingguan = true;
    final tempat = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: C.bg,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + MediaQuery.of(ctx).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Tambah Jadwal Cuci',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              _pilihBaris(Icons.calendar_today_outlined,
                  DateFormat('EEEE, d MMM yyyy', 'id_ID').format(tgl), () async {
                final p = await showDatePicker(
                  context: ctx,
                  initialDate: tgl,
                  firstDate: DateTime.now().subtract(const Duration(days: 1)),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (p != null) setS(() => tgl = p);
              }),
              const SizedBox(height: 10),
              _pilihBaris(Icons.access_time, jam.format(ctx), () async {
                final p = await showTimePicker(context: ctx, initialTime: jam);
                if (p != null) setS(() => jam = p);
              }),
              const SizedBox(height: 14),
              AppField(label: 'TEMPAT (OPSIONAL)', hint: 'Steam Cuci Terdekat', c: tempat),
              Row(
                children: [
                  const Expanded(
                    child: Text('Ulang tiap minggu',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  Switch(
                    value: mingguan,
                    activeThumbColor: C.biru,
                    onChanged: (v) => setS(() => mingguan = v),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              BigButton(
                text: 'SIMPAN',
                onTap: () async {
                  await Db.tambahCuci(
                    widget.motor.reference,
                    DateTime(tgl.year, tgl.month, tgl.day, jam.hour, jam.minute),
                    tempat.text.trim(),
                    mingguan,
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pilihBaris(IconData icon, String teks, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: C.garis, width: 2),
          ),
          child: Row(
            children: [
              Icon(icon, color: C.biru, size: 20),
              const SizedBox(width: 12),
              Text(teks, style: const TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      );
} 