import 'package:flutter/material.dart';

class AppColors {
  // Mengambil sampel warna dari referensi Figma
  static const Color primaryOrange = Color(
    0xFFE86B22,
  ); // Warna background halaman awal
  static const Color darkAccent = Color(
    0xFF331608,
  ); // Warna tombol hitam/coklat gelap
  static const Color background = Color(0xFFFFFFFF); // clean white canvas
  static const Color white = Colors.white;

  static const Color orangeTint1 = Color(0xFFE86B22); // primary metric
  static const Color orangeTint2 = Color(0xFFF0955C); // secondary
  static const Color orangeTint3 = Color(0xFFF7B98A); // tertiary
  static const Color orangeTint4 = Color(0xFFFCDCC2); // subtle/quaternary

  static const Color textMain = Color(0xFF2C2C2C);
  static const Color textMuted = Color(0xFF9E9E9E);

  static const Color border = Color(0xFFF1F1F1);

  /// @deprecated shadow-based elevation dibuang (Linear surface-ladder principle).
  /// Pertahankan hanya utk elemen yg genuinely "mengambang" (modal, dropdown).
  static const Color shadowColor = Color(0x14000000);

  /// @deprecated jangan pakai sbg section/wrapper background luas.
  /// Reserved HANYA: active filter chip, focused input, featured state.
  static const Color orangeTintBg = Color(0xFFFDF4ED);

  // --- Linear surface-ladder tokens (baru) ---
  static const Color surface = Color(0xFFFFFFFF); // card fill, sejajar background — dibedakan via border
  static const Color surfaceFeatured = Color(0xFFFDF4ED); // = orangeTintBg, nama semantic baru
  static const Color focusRing = Color(0xFFE86B22); // = primaryOrange, dipakai eksplisit di focus state
}