import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'theme.dart';

class AppField extends StatefulWidget {
  final String label, hint;
  final TextEditingController c;
  final bool obscure;
  final TextInputType? type;
  const AppField({
    super.key,
    required this.label,
    required this.hint,
    required this.c,
    this.obscure = false,
    this.type,
  });

  @override
  State<AppField> createState() => _AppFieldState();
}

class _AppFieldState extends State<AppField> {
  late bool _sembunyi = widget.obscure;

  OutlineInputBorder _b(Color warna) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: warna, width: 2),
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        TextField(
          controller: widget.c,
          obscureText: _sembunyi,
          keyboardType: widget.type,
          inputFormatters: widget.type == TextInputType.number
              ? [FilteringTextInputFormatter.digitsOnly]
              : null,
          decoration: InputDecoration(
            hintText: widget.hint,
            suffixIcon: widget.obscure
                ? IconButton(
                    icon: Icon(_sembunyi ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _sembunyi = !_sembunyi),
                  )
                : null,
            hintStyle: const TextStyle(color: Color(0xFF9DB3DD), fontSize: 14),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            border: _b(C.garis),
            enabledBorder: _b(C.garis),
            focusedBorder: _b(C.biru),
          ),
        ),
      ],
    );
  }
}

class BigButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final bool loading;
  const BigButton({super.key, required this.text, this.onTap, this.loading = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: C.biru,
          foregroundColor: Colors.white,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        onPressed: loading ? null : onTap,
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white))
            : Text(text),
      ),
    );
  }
}

void toast(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

/// Kartu pengingat (dipakai di beranda & jadwal)
class ReminderCard extends StatelessWidget {
  final IconData icon;
  final String judul, ket, badge;
  final Color badgeBg, badgeFg;
  final VoidCallback? onTap;
  const ReminderCard({
    super.key,
    required this.icon,
    required this.judul,
    required this.ket,
    required this.badge,
    required this.badgeBg,
    required this.badgeFg,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: C.garis, width: 2),
        ),
        child: Row(
          children: [
            CircleAvatar(radius: 22, backgroundColor: C.biruMuda, child: Icon(icon, color: C.biru)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(judul, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  Text(ket, style: const TextStyle(fontSize: 12, color: C.abu)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(20)),
              child: Text(badge,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: badgeFg)),
            ),
          ],
        ),
      ),
    );
  }
}

({String teks, Color bg, Color fg}) badgeHari(int sisa, {bool aktif = true}) {
  if (!aktif) return (teks: 'MATI', bg: const Color(0xFFE5E9F2), fg: C.abu);
  if (sisa < 0) return (teks: 'TERLAMBAT', bg: C.merah, fg: Colors.white);
  if (sisa == 0) return (teks: 'HARI INI', bg: C.merah, fg: Colors.white);
  if (sisa <= 3) return (teks: '$sisa HARI', bg: C.merah, fg: Colors.white);
  if (sisa < 14) return (teks: '$sisa HARI', bg: C.biruMuda, fg: C.biru);
  if (sisa < 60) return (teks: '${(sisa / 7).round()} MINGGU', bg: C.biruMuda, fg: C.biru);
  return (teks: '${(sisa / 30).round()} BULAN', bg: C.biruMuda, fg: C.biru);
}