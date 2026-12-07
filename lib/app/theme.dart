import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ألوان «مستلزمات شكري»: ذهبي على كحلي غامق
class AppColors {
  static const navy = Color(0xFF0B1426); // الخلفية
  static const navy2 = Color(0xFF111D35); // الكروت
  static const navy3 = Color(0xFF1A2A4A); // الحدود والخانات
  static const gold = Color(0xFFD4AF37);
  static const goldLight = Color(0xFFF1D98A);
  static const goldDark = Color(0xFF9C7A1E);
  static const text = Color(0xFFF5F1E6);
  static const muted = Color(0xFF9AA6BF);
  static const ok = Color(0xFF3DDC97);
  static const bad = Color(0xFFFF6B6B);

  static const goldGradient = LinearGradient(
    colors: [goldLight, gold, goldDark],
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
  );
}

class AppTheme {
  static ThemeData dark() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.gold,
        onPrimary: AppColors.navy,
        secondary: AppColors.goldLight,
        surface: AppColors.navy2,
        onSurface: AppColors.text,
        error: AppColors.bad,
      ),
      scaffoldBackgroundColor: AppColors.navy,
    );
    final text = GoogleFonts.cairoTextTheme(base.textTheme).apply(
      bodyColor: AppColors.text,
      displayColor: AppColors.text,
    );
    return base.copyWith(
      textTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.navy,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.cairo(
            fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.gold),
        iconTheme: const IconThemeData(color: AppColors.gold),
      ),
      cardTheme: CardThemeData(
        color: AppColors.navy2,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: AppColors.gold.withOpacity(.18)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.navy3.withOpacity(.6),
        labelStyle: const TextStyle(color: AppColors.muted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.gold, width: 1.4),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.gold,
          foregroundColor: AppColors.navy,
          minimumSize: const Size.fromHeight(52),
          textStyle:
              GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.gold,
          side: const BorderSide(color: AppColors.gold),
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.navy,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.navy2,
        indicatorColor: AppColors.gold.withOpacity(.18),
        labelTextStyle: WidgetStatePropertyAll(
            GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w600)),
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
            color: s.contains(WidgetState.selected)
                ? AppColors.gold
                : AppColors.muted)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.navy3,
        selectedColor: AppColors.gold,
        labelStyle: GoogleFonts.cairo(fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide.none,
      ),
      dividerColor: AppColors.navy3,
    );
  }
}
