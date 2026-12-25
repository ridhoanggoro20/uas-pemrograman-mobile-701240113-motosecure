import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../services/db.dart';
import '../theme.dart';
import '../widgets.dart';
import 'ganti_password_screen.dart';
import 'notifikasi_screen.dart';
import 'pilih_motor_screen.dart';

class ProfilScreen extends StatelessWidget {
  final List<Doc> motors;
  final Doc aktif;
  const ProfilScreen({super.key, required this.motors, required this.aktif});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final nama = (user?.displayName?.isNotEmpty ?? false) ? user!.displayName! : 'Rider';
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
              children: [
                const SizedBox(height: 16),
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white,
                  child: Text(nama[0].toUpperCase(),
                      style: const TextStyle(
                          fontSize: 38, fontWeight: FontWeight.w800, color: C.biru)),
                ),
                const SizedBox(height: 12),
                Text(nama,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                Text(user?.email ?? '',
                    style: const TextStyle(color: Color(0xFFCFE0FF), fontSize: 13)),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              _aksi('Ubah Nama', () => _ubahNama(context, nama)),
              const Text('Motor Saya',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              for (final m in motors) _motor(context, m),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PilihMotorScreen(tambah: true)),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: C.biru, width: 2),
                  ),
                  child: const Text('+ TAMBAH MOTOR',
                      style:
                          TextStyle(color: C.biru, fontWeight: FontWeight.w800, fontSize: 14)),
                ),
              ),
              const SizedBox(height: 24),
              _menu(context, 'Pengaturan Notifikasi', const NotifikasiScreen()),
              _menu(context, 'Ganti Password', const GantiPasswordScreen()),
              const SizedBox(height: 16),
              SizedBox(
                height: 56,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: C.merah,
                    side: const BorderSide(color: C.merah, width: 2),
                    shape: const StadiumBorder(),
                    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  onPressed: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Keluar dari akun?'),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Batal')),
                          TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Keluar')),
                        ],
                      ),
                    );
                    if (ok != true) return;
                    Db.motorAktif.value = null;
                    FirebaseAuth.instance.signOut();
                  },
                  child: const Text('KELUAR'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _motor(BuildContext context, Doc m) {
    final d = m.data();
    final dipakai = m.id == aktif.id;
    return GestureDetector(
      onTap: () => Db.motorAktif.value = m.id,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: dipakai ? C.biru : C.garis, width: 2),
        ),
        child: Row(
          children: [
            const CircleAvatar(
                radius: 22, backgroundColor: C.biruMuda, child: Icon(Icons.two_wheeler, color: C.biru)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${d['nama']}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  Text('${(d['tipe'] as String).toUpperCase()} · ${fmtKm(d['km'] ?? 0)} km',
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600, color: C.abu)),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Edit motor',
              icon: const Icon(Icons.edit_outlined, color: C.abu),
              onPressed: () => _edit(context, m),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                  color: dipakai ? C.biru : C.biruMuda, borderRadius: BorderRadius.circular(20)),
              child: Text(dipakai ? 'AKTIF' : 'PILIH',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: dipakai ? Colors.white : C.biru)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _edit(BuildContext context, Doc m) async {
    final d = m.data();
    final nama = TextEditingController(text: '${d['nama']}');
    final km = TextEditingController(text: '${d['km'] ?? 0}');
    final aksi = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Motor'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppField(label: 'NAMA MOTOR', hint: 'Honda Vario 125', c: nama),
              const SizedBox(height: 14),
              AppField(label: 'KILOMETER', hint: '12480', c: km, type: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, 'hapus'),
              child: const Text('Hapus', style: TextStyle(color: C.merah))),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(ctx, 'simpan'), child: const Text('Simpan')),
        ],
      ),
    );
    if (aksi == null || !context.mounted) return;

    try {
      if (aksi == 'simpan') {
        if (nama.text.trim().isEmpty) {
          toast(context, 'Nama motor tidak boleh kosong');
          return;
        }
        await Db.ubahMotor(m.reference,
            nama: nama.text.trim(), km: int.tryParse(km.text.trim()) ?? (d['km'] as num?)?.toInt() ?? 0);
        return;
      }
      final yakin = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Hapus ${d['nama']}?'),
          content: const Text('Pengingat, jadwal cuci, dan riwayatnya ikut terhapus permanen.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus')),
          ],
        ),
      );
      if (yakin == true) await Db.hapusMotor(m.reference);
    } catch (e) {
      if (context.mounted) toast(context, 'Gagal: $e');
    }
  }

  Widget _aksi(String teks, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: OutlinedButton(onPressed: onTap, child: Text(teks)),
      );

  Future<void> _ubahNama(BuildContext context, String lama) async {
    final c = TextEditingController(text: lama);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah Nama'),
        content: AppField(label: 'NAMA', hint: 'Nama lengkap', c: c),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Simpan')),
        ],
      ),
    );
    if (ok != true || c.text.trim().isEmpty) return;
    await FirebaseAuth.instance.currentUser?.updateDisplayName(c.text.trim());
  }

  Widget _menu(BuildContext context, String teks, Widget tujuan) => GestureDetector(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => tujuan)),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: C.garis, width: 2),
          ),
          child: Row(
            children: [
              Expanded(
                  child: Text(teks,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700))),
              const Icon(Icons.chevron_right, color: Color(0xFF9DB3DD)),
            ],
          ),
        ),
      );
}