import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../theme.dart';

class RiwayatScreen extends StatefulWidget {
  final Doc motor;
  const RiwayatScreen({super.key, required this.motor});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  Jenis? _filter;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Riwayat', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('${widget.motor.data()['nama']}', style: const TextStyle(color: C.abu, fontSize: 14)),
            const SizedBox(height: 16),
            Wrap(spacing: 8, children: [
              for (final j in <Jenis?>[null, ...Jenis.values])
                ChoiceChip(
                  label: Text(j?.label ?? 'Semua'),
                  selected: _filter == j,
                  onSelected: (_) => setState(() => _filter = j),
                ),
            ]),
            const SizedBox(height: 12),
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: widget.motor.reference
                    .collection('riwayat')
                    .orderBy('tanggal', descending: true)
                    .limit(100)
                    .snapshots(),
                builder: (context, snap) {
                  if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                  final docs = snap.data!.docs
                      .where((d) => _filter == null || d.data()['jenis'] == _filter!.name)
                      .toList();
                  if (docs.isEmpty) {
                    return const Center(
                      child: Text('Belum ada riwayat.\nTandai pengingat selesai untuk mulai mencatat.',
                          textAlign: TextAlign.center, style: TextStyle(color: C.abu)),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: docs.length,
                    itemBuilder: (context, i) {
                      final d = docs[i].data();
                      final jenis = Jenis.dari('${d['jenis']}');
                      final t = (d['tanggal'] as Timestamp).toDate();
                      final km = (d['km'] as num?)?.toInt();
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: C.garis, width: 2),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                                radius: 22,
                                backgroundColor: C.biruMuda,
                                child: Icon(jenis.icon, color: C.biru)),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(jenis.label,
                                      style: const TextStyle(
                                          fontSize: 16, fontWeight: FontWeight.w800)),
                                  Text(DateFormat('d MMM yyyy · HH.mm', 'id_ID').format(t),
                                      style: const TextStyle(fontSize: 12, color: C.abu)),
                                ],
                              ),
                            ),
                            if (km != null)
                              Text('${fmtKm(km)} km',
                                  style: const TextStyle(
                                      fontSize: 12, fontWeight: FontWeight.w800, color: C.biru)),
                            IconButton(
                              tooltip: 'Hapus riwayat',
                              icon: const Icon(Icons.delete_outline, color: C.abu),
                              onPressed: () async {
                                final ok = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Hapus riwayat ini?'),
                                    actions: [
                                      TextButton(
                                          onPressed: () => Navigator.pop(ctx, false),
                                          child: const Text('Batal')),
                                      TextButton(
                                          onPressed: () => Navigator.pop(ctx, true),
                                          child: const Text('Hapus')),
                                    ],
                                  ),
                                );
                                if (ok == true) await docs[i].reference.delete();
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}