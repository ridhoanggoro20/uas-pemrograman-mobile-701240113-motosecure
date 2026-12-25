import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';
import '../services/db.dart';
import '../services/notif.dart';
import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../theme.dart';
import 'home_screen.dart';
import 'jadwal_cuci_screen.dart';
import 'profil_screen.dart';
import 'riwayat_screen.dart';

/// Kerangka 4 tab: Beranda, Jadwal, Riwayat, Profil
class MotorShell extends StatefulWidget {
  final List<Doc> motors;
  final Doc aktif;
  const MotorShell({super.key, required this.motors, required this.aktif});
  @override
  State<MotorShell> createState() => _MotorShellState();
}

class _MotorShellState extends State<MotorShell> {
  int _i = 0;
  final _subs = <StreamSubscription<Object?>>[];
  Timer? _tunda;
  StreamSubscription<User?>? _user;

  @override
  void initState() {
    super.initState();
    Notif.mintaIzin();
    _user = FirebaseAuth.instance.userChanges().listen((_) {
      if (mounted) setState(() {});
    });
    _pantau();
  }

  @override
  void didUpdateWidget(MotorShell lama) {
    super.didUpdateWidget(lama);
    final a = lama.motors.map((m) => '${m.id}${m.data()['nama']}').join();
    final b = widget.motors.map((m) => '${m.id}${m.data()['nama']}').join();
    if (a != b) _pantau();
  }

  void _pantau() {
    _lepas();
    void jadwalkan(Object? _) {
      _tunda?.cancel();
      _tunda = Timer(const Duration(seconds: 1), () => Notif.sinkron(widget.motors));
    }

    _subs.add(Db.pengaturan().listen(jadwalkan));
    for (final m in widget.motors) {
      for (final c in ['reminders', 'jadwal_cuci']) {
        _subs.add(m.reference.collection(c).snapshots().listen(jadwalkan));
      }
    }
  }

  void _lepas() {
    _tunda?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
  }

  @override
  void dispose() {
    _lepas();
    _user?.cancel();
    Notif.hapusSemua(); // logout: jangan tinggalkan notifikasi akun lama
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _i,
        children: [
          HomeScreen(motor: widget.aktif, onBukaJadwal: () => setState(() => _i = 1)),
          JadwalCuciScreen(motor: widget.aktif),
          RiwayatScreen(motor: widget.aktif),
          ProfilScreen(motors: widget.motors, aktif: widget.aktif),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _i,
        backgroundColor: Colors.white,
        indicatorColor: C.biruMuda,
        onDestinationSelected: (v) => setState(() => _i = v),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: C.biru),
              label: 'Beranda'),
          NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month, color: C.biru),
              label: 'Jadwal'),
          NavigationDestination(
              icon: Icon(Icons.history),
              selectedIcon: Icon(Icons.history, color: C.biru),
              label: 'Riwayat'),
          NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person, color: C.biru),
              label: 'Profil'),
        ],
      ),
    );
  }
}