import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/pilih_motor_screen.dart';
import 'screens/shell.dart';
import 'services/db.dart';
import 'services/notif.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initializeDateFormatting('id_ID');
  try {
    await Notif.init().timeout(const Duration(seconds: 5));
  } catch (e) {
    debugPrint('Notif init gagal: $e');
  }
  // Tampilkan pesan error, bukan layar abu-abu, di build release.
  ErrorWidget.builder = (d) => Material(
        child: Center(child: SingleChildScrollView(child: Text('${d.exception}'))),
      );
  runApp(const MotoSecureApp());
}

class MotoSecureApp extends StatelessWidget {
  const MotoSecureApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'motoSecure',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const AuthGate(),
    );
  }
}

/// Belum login -> Login. Sudah login -> MotorGate.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final user = snap.data;
        if (user == null) return const LoginScreen();
        return MotorGate(key: ValueKey(user.uid));
      },
    );
  }
}

/// Belum punya motor -> pilih tipe motor. Sudah punya -> shell (4 tab).
class MotorGate extends StatelessWidget {
  const MotorGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: Db.motors().orderBy('dibuat').snapshots(),
      builder: (context, snap) {
        if (snap.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('Gagal memuat data.\n${snap.error}', textAlign: TextAlign.center),
                  TextButton(
                      onPressed: () => FirebaseAuth.instance.signOut(),
                      child: const Text('Keluar')),
                ]),
              ),
            ),
          );
        }
        if (!snap.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final docs = List<QueryDocumentSnapshot<Map<String, dynamic>>>.of(snap.data!.docs);
        if (docs.isEmpty) return const PilihMotorScreen();
        return ValueListenableBuilder<String?>(
          valueListenable: Db.motorAktif,
          builder: (context, id, _) {
            final aktif = docs.firstWhere((d) => d.id == id, orElse: () => docs.first);
            return MotorShell(motors: docs, aktif: aktif);
          },
        );
      },
    );
  }
}