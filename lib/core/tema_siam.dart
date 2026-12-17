import 'package:flutter/material.dart';

/// Palet warna resmi SIAM Mobile (berbasis lambang Universitas Mulia)
/// beserta skala radius squircle dan jarak lega sesuai Spesifikasi UI Remake.
class TemaSiam {
  TemaSiam._();

  // Palet utama Universitas Mulia
  static const Color mariner = Color(0xFF267CC9);
  static const Color marinerTua = Color(0xFF15568F);
  static const Color tinta = Color(0xFF0B1220);
  static const Color tintaKartu = Color(0xFF141E30);
  static const Color emas = Color(0xFFFFD400);
  static const Color merah = Color(0xFFE31E24);
  static const Color hijau = Color(0xFF3DD598);
  static const Color jingga = Color(0xFFF59E0B);
  static const Color abu = Color(0xFF64748B);

  // Permukaan solid / semi-transparan untuk item daftar (dilarang kaca bertumpuk kaca)
  static const Color permukaanTerang = Color(0xFFF4F7FB);
  static const Color kartuSolidTerang = Color(0xFFFFFFFF);
  static const Color kartuSolidGelap = Color(0xFF162133);

  // Skala sudut squircle konsisten (NF-UI-02)
  static const double radiusKecil = 12;
  static const double radiusSedang = 16;
  static const double radiusBesar = 24;
  static const double radiusHero = 32;

  // Jarak lega (NF-UI-05)
  static const double tepiLayar = 20;
  static const double antarKartu = 12;

  /// Jarak isi layar yang memakai `GlassAppBar` transparan
  /// (`extendBodyBehindAppBar: true`), supaya konten tidak tertutup bilah atas
  /// dan tidak tertimpa bilah tab kaca di bagian bawah (NF-UI-05).
  static EdgeInsets paddingIsi(BuildContext context, {double bawah = 120}) {
    return EdgeInsets.fromLTRB(
      tepiLayar,
      MediaQuery.of(context).padding.top + kToolbarHeight + 16,
      tepiLayar,
      bawah,
    );
  }

  static ThemeData terang() {
    final skema = ColorScheme.fromSeed(
      seedColor: mariner,
      primary: mariner,
      secondary: marinerTua,
      surface: permukaanTerang,
      error: merah,
      brightness: Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: skema,
      scaffoldBackgroundColor: permukaanTerang,
      cardTheme: CardThemeData(
        color: kartuSolidTerang,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusBesar),
          side: BorderSide(color: mariner.withValues(alpha: 0.10)),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: tinta,
        elevation: 0,
        centerTitle: false,
      ),
    );
  }

  static ThemeData gelap() {
    final skema = ColorScheme.fromSeed(
      seedColor: mariner,
      primary: mariner,
      secondary: emas,
      surface: tinta,
      error: merah,
      brightness: Brightness.dark,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: skema,
      scaffoldBackgroundColor: tinta,
      cardTheme: CardThemeData(
        color: kartuSolidGelap,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusBesar),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
    );
  }

  /// Latar gradien lembut (NF-UI-04: latar tidak pernah polos).
  static BoxDecoration latarGradien(BuildContext context) {
    final gelap = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: gelap
            ? const [Color(0xFF0B1220), Color(0xFF132238), Color(0xFF0E1A2B)]
            : const [Color(0xFFEAF3FC), Color(0xFFF5F8FD), Color(0xFFE3EEF9)],
      ),
    );
  }
}
