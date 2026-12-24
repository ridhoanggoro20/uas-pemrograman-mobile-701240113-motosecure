import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

class C {
  static const biru = Color(0xFF1553D6);
  static const biruTua = Color(0xFF0B2E8A);
  static const biruMuda = Color(0xFFEAF2FF);
  static const garis = Color(0xFFD6E4FF);
  static const navy = Color(0xFF0A1F44);
  static const abu = Color(0xFF6B7C99);
  static const bg = Color(0xFFF5F9FF);
  static const merah = Color(0xFFE53935);
}

TextStyle? _f(TextStyle? s) => s == null ? null : GoogleFonts.montserrat(textStyle: s);

TextTheme _montserrat(TextTheme t) => t.copyWith(
      displayLarge: _f(t.displayLarge),
      displayMedium: _f(t.displayMedium),
      displaySmall: _f(t.displaySmall),
      headlineLarge: _f(t.headlineLarge),
      headlineMedium: _f(t.headlineMedium),
      headlineSmall: _f(t.headlineSmall),
      titleLarge: _f(t.titleLarge),
      titleMedium: _f(t.titleMedium),
      titleSmall: _f(t.titleSmall),
      bodyLarge: _f(t.bodyLarge),
      bodyMedium: _f(t.bodyMedium),
      bodySmall: _f(t.bodySmall),
      labelLarge: _f(t.labelLarge),
      labelMedium: _f(t.labelMedium),
      labelSmall: _f(t.labelSmall),
    );

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: C.biru, primary: C.biru),
    scaffoldBackgroundColor: C.bg,
  );
  final warna = base.textTheme.apply(bodyColor: C.navy, displayColor: C.navy);
  return base.copyWith(textTheme: _montserrat(warna));
}