import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../services/db.dart';
import '../theme.dart';
import '../widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    for (final c in [_nama, _email, _pass, _pass2]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _daftar() async {
    if (_nama.text.trim().isEmpty || _email.text.trim().isEmpty) {
      toast(context, 'Nama dan email wajib diisi');
      return;
    }
    if (_pass.text.length < 6) {
      toast(context, 'Password minimal 6 karakter');
      return;
    }
    if (_pass.text != _pass2.text) {
      toast(context, 'Password dan ulangi password tidak sama');
      return;
    }
    setState(() => _loading = true);
    try {
      final cred = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: _email.text.trim(), password: _pass.text);
      await cred.user?.updateDisplayName(_nama.text.trim());
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } on FirebaseAuthException catch (e) {
      if (mounted) toast(context, pesanAuth(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: C.bg, elevation: 0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Buat Akun', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              const Text('Satu akun, satu data motor. Gratis.',
                  style: TextStyle(color: C.abu, fontSize: 14)),
              const SizedBox(height: 24),
              AppField(label: 'NAMA', hint: 'Nama lengkap', c: _nama),
              const SizedBox(height: 16),
              AppField(
                  label: 'EMAIL',
                  hint: 'nama@email.com',
                  c: _email,
                  type: TextInputType.emailAddress),
              const SizedBox(height: 16),
              AppField(label: 'PASSWORD', hint: 'Minimal 6 karakter', c: _pass, obscure: true),
              const SizedBox(height: 16),
              AppField(
                  label: 'ULANGI PASSWORD',
                  hint: 'Ketik ulang password',
                  c: _pass2,
                  obscure: true),
              const SizedBox(height: 28),
              BigButton(text: 'DAFTAR', onTap: _daftar, loading: _loading),
            ],
          ),
        ),
      ),
    );
  }
}