import '../services/notif.dart';
import 'package:material_ui/material_ui.dart';

import '../services/db.dart';
import '../theme.dart';

class NotifikasiScreen extends StatelessWidget {
  const NotifikasiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: C.bg,
        elevation: 0,
        centerTitle: true,
        title: const Text('Notifikasi', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: StreamBuilder<Map<String, dynamic>>(
        stream: Db.pengaturan(),
        builder: (context, snap) {
          final p = snap.data ?? <String, dynamic>{};
          bool v(String k) => p[k] != false; // default aktif

          Widget baris(String label, String key, {bool aktif = true}) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: C.garis, width: 2),
                ),
                child: Row(
                  children: [
                    Expanded(
                        child: Text(label,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700))),
                    Switch(
                      value: v(key),
                      activeThumbColor: C.biru,
                      onChanged: aktif
                          ? (x) => Db.simpanPengaturan({...p, key: x})
                          : null,
                    ),
                  ],
                ),
              );

          final utama = v('notif');
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              baris('Aktifkan pengingat', 'notif'),
              const OutlinedButton(onPressed: Notif.tes, child: Text('Tes notifikasi')),
              const SizedBox(height: 8),
              const Text('KAPAN DIINGATKAN',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: C.abu)),
              const SizedBox(height: 8),
              baris('3 hari sebelumnya (H-3)', 'h3', aktif: utama),
              baris('1 hari sebelumnya (H-1)', 'h1', aktif: utama),
              baris('Di hari H', 'h0', aktif: utama),
              const SizedBox(height: 8),
              const Text(
                'Pengaturan ini disimpan di akun kamu. Notifikasi muncul di HP '
                'sekitar jam 09.00.',
                style: TextStyle(fontSize: 12, color: C.abu),
              ),
            ],
          );
        },
      ),
    );
  }
}