import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../services/db.dart';
import '../theme.dart';
import '../widgets.dart';

class PilihMotorScreen extends StatefulWidget {
  /// true kalau dibuka dari Profil (tambah motor kedua dst.)
  final bool tambah;
  const PilihMotorScreen({super.key, this.tambah = false});
  @override
  State<PilihMotorScreen> createState() => _PilihMotorScreenState();
}

class _PilihMotorScreenState extends State<PilihMotorScreen> {
  String _tipe = 'matic';
  final _nama = TextEditingController();
  final _km = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _nama.dispose();
    _km.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (_nama.text.trim().isEmpty) {
      toast(context, 'Isi nama motor dulu, misal Honda Vario 125');
      return;
    }
    setState(() => _loading = true);
    try {
      final id = await Db.buatMotor(
        nama: _nama.text.trim(),
        tipe: _tipe,
        km: int.tryParse(_km.text.trim()) ?? 0,
      );
      Db.motorAktif.value = id;
      if (widget.tambah && mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) toast(context, 'Gagal menyimpan: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: C.bg,
        elevation: 0,
        actions: [
          if (!widget.tambah)
            TextButton(
              onPressed: () => FirebaseAuth.instance.signOut(),
              child: const Text('Keluar',
                  style: TextStyle(color: C.merah, fontWeight: FontWeight.w700)),
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Pilih Tipe Motor',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              const Text('Biar pengingatnya pas sama motor kamu',
                  style: TextStyle(color: C.abu, fontSize: 14)),
              const SizedBox(height: 20),
              for (final t in tipeMotor) _kartu(t),
              const SizedBox(height: 12),
              AppField(label: 'NAMA MOTOR', hint: 'Honda Vario 125', c: _nama),
              const SizedBox(height: 16),
              AppField(
                  label: 'KILOMETER SEKARANG',
                  hint: '12480',
                  c: _km,
                  type: TextInputType.number),
              const SizedBox(height: 28),
              BigButton(text: 'LANJUT', onTap: _simpan, loading: _loading),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kartu(Map<String, String> t) {
    final dipilih = _tipe == t['id'];
    return GestureDetector(
      onTap: () => setState(() => _tipe = t['id']!),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: dipilih ? C.biru : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: dipilih ? C.biru : C.garis, width: 2),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: dipilih ? Colors.white : C.biruMuda,
              child: const Icon(Icons.two_wheeler, color: C.biru),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t['nama']!,
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: dipilih ? Colors.white : C.navy)),
                  Text(t['ket']!,
                      style: TextStyle(
                          fontSize: 13, color: dipilih ? const Color(0xFFCFE0FF) : C.abu)),
                ],
              ),
            ),
            if (dipilih) const Icon(Icons.check_circle, color: Colors.white),
          ],
        ),
      ),
    );
  }
}