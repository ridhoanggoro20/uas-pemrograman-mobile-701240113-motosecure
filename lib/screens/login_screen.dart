import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../services/db.dart';
import '../theme.dart';
import '../widgets.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    if (_email.text.trim().isEmpty || _pass.text.isEmpty) {
      toast(context, 'Isi email dan password dulu');
      return;
    }
    setState(() => _loading = true);
    try {
      await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: _email.text.trim(), password: _pass.text);
    } on FirebaseAuthException catch (e) {
      if (mounted) toast(context, pesanAuth(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _lupa() async {
    if (_email.text.trim().isEmpty) {
      toast(context, 'Isi email dulu, nanti link reset dikirim ke sana');
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: _email.text.trim());
      if (mounted) toast(context, 'Link reset password sudah dikirim');
    } on FirebaseAuthException catch (e) {
      if (mounted) toast(context, pesanAuth(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              const Center(child: Icon(Icons.verified_user_rounded, size: 96, color: C.biru)),
              const SizedBox(height: 12),
              Center(
                child: RichText(
                  text: const TextSpan(
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: C.navy),
                    children: [
                      TextSpan(text: 'moto'),
                      TextSpan(text: 'Secure', style: TextStyle(color: C.biru)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),
              const Text('Masuk', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              const Text('Data motor kamu aman dan cuma buat kamu',
                  style: TextStyle(color: C.abu, fontSize: 14)),
              const SizedBox(height: 24),
              AppField(
                  label: 'EMAIL',
                  hint: 'nama@email.com',
                  c: _email,
                  type: TextInputType.emailAddress),
              const SizedBox(height: 16),
              AppField(label: 'PASSWORD', hint: '••••••••', c: _pass, obscure: true),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _lupa,
                  child: const Text('Lupa password?',
                      style: TextStyle(color: C.biru, fontWeight: FontWeight.w700, fontSize: 12)),
                ),
              ),
              const SizedBox(height: 8),
              BigButton(text: 'MASUK', onTap: _masuk, loading: _loading),
              const SizedBox(height: 24),
              Center(
                child: GestureDetector(
                  onTap: () => Navigator.push(
                      context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
                  child: RichText(
                    text: const TextSpan(
                      style: TextStyle(fontSize: 13, color: C.abu),
                      children: [
                        TextSpan(text: 'Belum punya akun? '),
                        TextSpan(
                            text: 'Daftar',
                            style: TextStyle(fontWeight: FontWeight.w800, color: C.biru)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}