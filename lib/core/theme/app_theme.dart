// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Tema Muroqib: kertas hangat di terang, malam hijau di gelap.
abstract final class AppTheme {
  static const fontUi = 'PlusJakartaSans';
  static const fontMushaf = 'AmiriQuran';

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  /// Gaya teks ayat mushaf.
  static TextStyle mushafStyle({required double fontSize, Color? color}) =>
      TextStyle(
        fontFamily: fontMushaf,
        fontSize: fontSize,
        height: 2.0,
        color: color ?? AppColors.tintaTeks,
      );

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final background = dark ? AppColors.malamLatar : AppColors.kremKertas;
    final surface = dark ? AppColors.malamPermukaan : AppColors.kremDalam;
    final ink = dark ? AppColors.malamTeks : AppColors.tintaHijau;
    final body = dark ? AppColors.malamTeks : AppColors.tintaTeks;

    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.hijauDaun,
      brightness: brightness,
      surface: background,
      primary: dark ? AppColors.hijauMuda : AppColors.hijauDaun,
      onPrimary: dark ? AppColors.malamLatar : Colors.white,
      secondary: AppColors.emasTipis,
      error: AppColors.merahSemakan,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontUi,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      textTheme: ThemeData(brightness: brightness).textTheme
          .apply(fontFamily: fontUi, bodyColor: body, displayColor: ink),
    );

    return base.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: ink,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: fontUi,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: ink,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: dark ? AppColors.hijauDaun : const Color(0xFFDCE8D5),
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(
            fontFamily: fontUi,
            fontWeight: FontWeight.w600,
            fontSize: 12,
            color: ink,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.emasTipis,
        thickness: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: dark ? AppColors.hijauMuda : AppColors.hijauDaun,
          foregroundColor: dark ? AppColors.malamLatar : Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(
            fontFamily: fontUi,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: dark ? AppColors.emasLembut : AppColors.cokelatKayu,
          side: const BorderSide(color: AppColors.emasTipis),
          textStyle: const TextStyle(
            fontFamily: fontUi,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
