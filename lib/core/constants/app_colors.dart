import 'package:flutter/material.dart';

/// Palet warna Pastel Oil Painting sesuai color chart referensi Nadyahsa.
class AppColors {
  AppColors._();

  // Latar belakang utama hangat & lembut di mata
  static const Color cloudCream = Color(0xFFFAF8F5);
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color navPillBg = Color(0xFFF3EFEA);

  // Warna aksen pastel impasto
  static const Color skyBlue = Color(0xFFA9C6DE);
  static const Color coralPink = Color(0xFFF2A7A0);
  static const Color lilacLavender = Color(0xFFC8BFE7);
  static const Color buttercreamYellow = Color(0xFFF5D68E);
  static const Color sageGreen = Color(0xFFBDD1A0);

  // Warna khusus perubahan angka saat hitungan tasbih mencapai/melewati target
  static const Color targetReachedCoral = Color(0xFFE57A73);
  static const Color targetReachedGold = Color(0xFFD49B35);

  // Warna teks kontras tinggi agar nyaman dibaca berlama-lama
  static const Color textPrimary = Color(0xFF3D3B40);
  static const Color textSecondary = Color(0xFF7A7782);
  static const Color borderSoft = Color(0xFFE8E2D9);

  /// Daftar opsi warna pastel & tekstur kanvas untuk folder Doa / Dzikir
  static const List< Map<String, dynamic> > folderThemes = [
    {
      'name': 'Sky Blue',
      'hex': 'FFA9C6DE',
      'color': skyBlue,
      'texture': 'assets/textures/impasto_blue.png',
    },
    {
      'name': 'Coral Pink',
      'hex': 'FFF2A7A0',
      'color': coralPink,
      'texture': 'assets/textures/impasto_pink.png',
    },
    {
      'name': 'Lavender',
      'hex': 'FFC8BFE7',
      'color': lilacLavender,
      'texture': 'assets/textures/impasto_lavender.png',
    },
    {
      'name': 'Buttercream',
      'hex': 'FFF5D68E',
      'color': buttercreamYellow,
      'texture': 'assets/textures/impasto_yellow.png',
    },
    {
      'name': 'Sage Green',
      'hex': 'FFBDD1A0',
      'color': sageGreen,
      'texture': 'assets/textures/impasto_sage.png',
    },
  ];

  /// Mengambil path aset tekstur impasto berdasarkan kode hex folder
  static String textureForHex(String hex) {
    final found = folderThemes.firstWhere(
      (e) => e['hex'] == hex.toUpperCase(),
      orElse: () => folderThemes.first,
    );
    return found['texture'] as String;
  }

  /// Konversi string hex (ARGB) menjadi objek Color Flutter
  static Color colorFromHex(String hex) {
    return Color(int.parse(hex, radix: 16));
  }
}
