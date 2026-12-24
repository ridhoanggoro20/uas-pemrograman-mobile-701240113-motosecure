import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../services/db.dart';
import '../theme.dart';
import '../widgets.dart';

class GantiPasswordScreen extends StatefulWidget {
  const GantiPasswordScreen({super.key});
  @override
  State<GantiPasswordScreen> createState() => _GantiPasswordScreenState();
}

class _GantiPasswordScreenState extends State<GantiPasswordScreen> {
  final _lama = TextEditingController();
  final _baru = TextEditingController();
  final _baru2 = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _lama.dispose();
    _baru.dispose();
    _baru2.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (_baru.text.length < 6) {
      toast(context, 'Password baru minimal 6 karakter');
      return;
    }
    if (_baru.text != _baru2.text) {
      toast(context, 'Password baru dan ulangi tidak sama');
      return;
    }
    final user = FirebaseAuth.instance.currentUser!;
    setState(() => _loading = true);
    try {
      final cred = EmailAuthProvider.credential(email: user.email!, password: _lama.text);
      await user.reauthenticateWithCredential(cred);
      await user.updatePassword(_baru.text);
      if (mounted) {
        toast(context, 'Password berhasil diganti');
        Navigator.pop(context);
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) toast(context, pesanAuth(e));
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
        centerTitle: true,
        title: const Text('Ganti Password', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            AppField(label: 'PASSWORD SEKARANG', hint: '••••••••', c: _lama, obscure: true),
            const SizedBox(height: 16),
            AppField(label: 'PASSWORD BARU', hint: 'Minimal 6 karakter', c: _baru, obscure: true),
            const SizedBox(height: 16),
            AppField(label: 'ULANGI PASSWORD BARU', hint: 'Ketik ulang', c: _baru2, obscure: true),
            const SizedBox(height: 28),
            BigButton(text: 'SIMPAN', onTap: _simpan, loading: _loading),
          ],
        ),
      ),
    );
  }
}