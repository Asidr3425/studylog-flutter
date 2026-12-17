import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:stupid_simple_sheet/stupid_simple_sheet.dart';

import 'package:studylog_flutter/core/tema_siam.dart';

/// Latar gradien + orb lembut khas iOS 26 agar efek refraksi Liquid Glass
/// terlihat hidup saat konten digulir di belakang bar kaca.
class LatarSiam extends StatelessWidget {
  final Widget child;
  const LatarSiam({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final gelap = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(decoration: TemaSiam.latarGradien(context)),
        Positioned(
          top: -90,
          right: -60,
          child: _OrbCahaya(
            ukuran: 260,
            warna: (gelap ? TemaSiam.mariner : const Color(0xFF4CA1F5))
                .withValues(alpha: gelap ? 0.34 : 0.28),
          ),
        ),
        Positioned(
          top: 260,
          left: -80,
          child: _OrbCahaya(
            ukuran: 230,
            warna: (gelap ? const Color(0xFF6C5CE7) : const Color(0xFF81C7FF))
                .withValues(alpha: gelap ? 0.24 : 0.26),
          ),
        ),
        Positioned(
          bottom: -70,
          right: -40,
          child: _OrbCahaya(
            ukuran: 240,
            warna: (gelap ? TemaSiam.emas : const Color(0xFF3DD598)).withValues(
              alpha: gelap ? 0.14 : 0.18,
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _OrbCahaya extends StatelessWidget {
  final double ukuran;
  final Color warna;
  const _OrbCahaya({required this.ukuran, required this.warna});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 55, sigmaY: 55),
        child: Container(
          width: ukuran,
          height: ukuran,
          decoration: BoxDecoration(shape: BoxShape.circle, color: warna),
        ),
      ),
    );
  }
}

/// Kartu Liquid Glass untuk elemen hero/utama (NF-UI-01: pakai hemat,
/// maksimum satu lapisan kaca per layar, jangan tumpuk kaca di atas kaca).
class KartuKacaSiam extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  const KartuKacaSiam({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = TemaSiam.radiusHero,
  });

  @override
  Widget build(BuildContext context) {
    final gelap = Theme.of(context).brightness == Brightness.dark;
    return GlassContainer.card(
      useOwnLayer: true,
      shape: LiquidRoundedSuperellipse(borderRadius: radius),
      padding: padding,
      settings: LiquidGlassSettings(
        thickness: 24,
        blur: 14,
        refractiveIndex: 1.52,
        glassColor: gelap
            ? const Color(0xFF1A2A42).withValues(alpha: 0.36)
            : Colors.white.withValues(alpha: 0.50),
      ),
      child: child,
    );
  }
}

/// Kartu solid/semi-transparan untuk item daftar (NF-UI-03: hindari kaca bertumpuk kaca).
class KartuDaftarSiam extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const KartuDaftarSiam({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final warna = gelap
        ? TemaSiam.kartuSolidGelap.withValues(alpha: 0.88)
        : TemaSiam.kartuSolidTerang.withValues(alpha: 0.88);

    return Material(
      color: warna,
      borderRadius: BorderRadius.circular(TemaSiam.radiusBesar),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(TemaSiam.radiusBesar),
            border: Border.all(
              color: gelap
                  ? Colors.white.withValues(alpha: 0.09)
                  : Colors.white.withValues(alpha: 0.75),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Helper untuk membuka Bottom Sheet gaya iOS 26 via `stupid_simple_sheet`.
Future<T?> bukaLembarSiam<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  return Navigator.of(
    context,
  ).push<T>(StupidSimpleSheetRoute<T>(child: Builder(builder: builder)));
}

/// Tombol kembali gaya iOS 26 untuk bilah atas.
///
/// NF-UI-09: bentuknya squircle (persegi sudut membulat), bukan lingkaran/oval.
/// Tombol ini berbentuk *rounded square* karena squircle radius 16 pada kotak
/// 44x44 terlalu dekat ke lingkaran sehingga tampak seperti bulatan mengambang.
class TombolKembaliSiam extends StatelessWidget {
  final VoidCallback? onTap;
  const TombolKembaliSiam({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GlassIconButton(
      icon: const Icon(CupertinoIcons.back),
      semanticLabel: 'Kembali',
      size: 40,
      shape: GlassIconButtonShape.roundedSquare,
      borderRadius: TemaSiam.radiusKecil,
      surfaceStyle: GlassSurfaceStyle.solid,
      onPressed: onTap ?? () => Navigator.of(context).maybePop(),
    );
  }
}

/// Bentuk sudut resmi SIAM (NF-UI-09).
///
/// Seluruh kontrol memakai squircle dari skala [TemaSiam]; `LiquidOval`
/// (kapsul/oval) dan `StadiumBorder` dilarang karena membuat aplikasi terlihat
/// seperti Android lama, bukan iOS 26.
abstract final class BentukSiam {
  /// Squircle untuk tombol dan kontrol: radius 16.
  static const LiquidShape kontrol = LiquidRoundedSuperellipse(
    borderRadius: TemaSiam.radiusSedang,
  );

  /// Squircle kecil untuk lencana/pil status: radius 12.
  static const LiquidShape kecil = LiquidRoundedSuperellipse(
    borderRadius: TemaSiam.radiusKecil,
  );

  /// Radius numerik untuk widget yang menerima `borderRadius` biasa.
  static const double radiusLencana = TemaSiam.radiusKecil;

  /// Bilah pegangan (grab handle) sheet: tinggi 4 dp, jadi radiusnya wajib di
  /// bawah setengah tinggi supaya tidak menjadi oval (NF-UI-09).
  static const double radiusPegangan = 2;
}

/// Bilah atas bersama untuk seluruh layar SIAM.
///
/// `GlassAppBar` versi widget tidak menambahkan tombol kembali secara
/// otomatis (hanya `GlassAppBar.pinned` yang melakukannya), jadi layar turunan
/// akan terkunci tanpa tombol ini. Pembungkus ini menampilkannya setiap kali
/// rute memang bisa di-pop, dan menyembunyikannya pada tab induk.
///
/// **Jangan pasang kelas ini langsung di slot `appBar:` `Scaffold`.** Pakai
/// [bilahKacaSiam] supaya tinggi yang dilaporkan ke `Scaffold` sudah termasuk
/// inset status bar (NF-UI-10).
class BilahAtasSiam extends StatelessWidget implements PreferredSizeWidget {
  final String judul;
  final List<Widget> aksi;
  final bool tampilkanKembali;
  final PreferredSizeWidget? bawah;

  const BilahAtasSiam({
    super.key,
    required this.judul,
    this.aksi = const <Widget>[],
    this.tampilkanKembali = true,
    this.bawah,
  });

  @override
  Size get preferredSize => Size.fromHeight(
    TemaSiam.tinggiBilahKaca + (bawah?.preferredSize.height ?? 0),
  );

  @override
  Widget build(BuildContext context) {
    final bisaKembali = tampilkanKembali && Navigator.of(context).canPop();
    final gelap = Theme.of(context).brightness == Brightness.dark;
    return GlassAppBar(
      title: Text(judul),
      leading: bisaKembali ? const TombolKembaliSiam() : null,
      actions: aksi.isEmpty ? null : aksi,
      bottom: bawah,
      // Isi bilah disejajarkan dengan tepi kartu di bawahnya. Bawaan paket 8 dp
      // membuat tombol kembali menonjol 12 dp lebih ke kiri daripada kartu,
      // sehingga terlihat "offset" dari seluruh isi layar (NF-UI-11).
      padding: const EdgeInsets.symmetric(horizontal: TemaSiam.tepiLayar),
      // Bilah transparan penuh membuat judul mengambang di atas gradien: terbaca
      // seperti "menempel ke langit" dan tidak ada penanda batas bilah. Bilah ini
      // selalu menampilkan kaca + garis rambutnya supaya header punya jangkar
      // visual dan teksnya terbaca (NF-UI-11).
      surfaceStyle: GlassAppBarSurfaceStyle.fullBlur,
      automaticSurfaceVisibility: false,
      backdropTint: gelap
          ? TemaSiam.tinta.withValues(alpha: 0.55)
          : Colors.white.withValues(alpha: 0.55),
    );
  }
}

/// Bilah atas kaca siap pakai untuk slot `appBar:` `Scaffold`.
///
/// `GlassAppBar` menaruh bilahnya di dalam `SafeArea(top: true)` lalu memberi
/// tinggi 44, sehingga tinggi aslinya = inset status bar + 44. Kalau
/// `preferredSize` tidak ikut menghitung inset itu, `Scaffold` hanya
/// menyediakan 44 dan isi bilah terjepit ke atas: judul menempel ke langit dan
/// tombol kembali tidak sejajar (NF-UI-10).
///
/// Wajib dipanggil di dalam `build` supaya `context` (dan inset status bar)
/// tersedia:
///
/// ```dart
/// Scaffold(
///   extendBodyBehindAppBar: true,
///   appBar: bilahKacaSiam(context, judul: 'Pengaturan'),
///   body: LatarSiam(child: ...),
/// )
/// ```
PreferredSizeWidget bilahKacaSiam(
  BuildContext context, {
  required String judul,
  List<Widget> aksi = const <Widget>[],
  bool tampilkanKembali = true,
  PreferredSizeWidget? bawah,
}) {
  final tinggi =
      MediaQuery.paddingOf(context).top +
      TemaSiam.tinggiBilahKaca +
      (bawah?.preferredSize.height ?? 0);
  return PreferredSize(
    preferredSize: Size.fromHeight(tinggi),
    child: BilahAtasSiam(
      judul: judul,
      aksi: aksi,
      tampilkanKembali: tampilkanKembali,
      bawah: bawah,
    ),
  );
}

/// Toast kaca bersama. Dipakai seluruh modul supaya umpan balik aksi
/// (berhasil/gagal) seragam dan tidak memakai SnackBar Material.
abstract final class ToastSiam {
  static void tampilkan(
    BuildContext context,
    String pesan, {
    bool gagal = false,
    GlassToastPosition posisi = GlassToastPosition.bottom,
  }) {
    GlassToast.show(
      context,
      message: pesan,
      type: gagal ? GlassToastType.error : GlassToastType.success,
      position: posisi,
    );
  }
}

/// Penanda sinkronisasi data (NF-UI-08): "terakhir sinkron ..." atau status
/// sumber data, supaya pengguna tahu apakah yang dilihat berasal dari cache.
class PenandaSinkronSiam extends StatelessWidget {
  final String teks;
  final IconData ikon;
  final bool aktif;

  const PenandaSinkronSiam({
    super.key,
    required this.teks,
    this.ikon = CupertinoIcons.arrow_clockwise,
    this.aktif = false,
  });

  @override
  Widget build(BuildContext context) {
    final warna = aktif ? TemaSiam.mariner : TemaSiam.abu;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(ikon, size: 13, color: warna),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            teks,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: warna,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

/// Kerangka memuat berbentuk blok (bukan lingkaran berputar) agar tata letak
/// tidak melompat saat data tiba (NF-PERF-01 / NF-UI-08).
class KerangkaMemuatSiam extends StatelessWidget {
  final int jumlah;
  final double tinggi;

  const KerangkaMemuatSiam({super.key, this.jumlah = 4, this.tinggi = 78});

  @override
  Widget build(BuildContext context) {
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final warna = (gelap ? Colors.white : TemaSiam.mariner).withValues(
      alpha: gelap ? 0.07 : 0.08,
    );
    return ListView.separated(
      padding: TemaSiam.paddingIsi(context),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: jumlah,
      separatorBuilder: (_, __) => const SizedBox(height: TemaSiam.antarKartu),
      itemBuilder: (_, __) => Container(
        height: tinggi,
        decoration: BoxDecoration(
          color: warna,
          borderRadius: BorderRadius.circular(TemaSiam.radiusBesar),
        ),
      ),
    );
  }
}

/// Keadaan kosong bersama (NF-UI-08): penjelasan + satu tombol tindakan.
class KeadaanKosongSiam extends StatelessWidget {
  final IconData ikon;
  final String judul;
  final String pesan;
  final String? labelAksi;
  final VoidCallback? onAksi;

  const KeadaanKosongSiam({
    super.key,
    required this.ikon,
    required this.judul,
    required this.pesan,
    this.labelAksi,
    this.onAksi,
  });

  @override
  Widget build(BuildContext context) {
    return _KeadaanPusatSiam(
      ikon: ikon,
      warna: TemaSiam.mariner,
      judul: judul,
      pesan: pesan,
      labelAksi: labelAksi,
      onAksi: onAksi,
    );
  }
}

/// Keadaan galat bersama (NF-UI-08): penjelasan + tombol coba lagi.
class KeadaanGalatSiam extends StatelessWidget {
  final String pesan;
  final String labelAksi;
  final VoidCallback? onAksi;

  const KeadaanGalatSiam({
    super.key,
    required this.pesan,
    this.labelAksi = 'Coba lagi',
    this.onAksi,
  });

  @override
  Widget build(BuildContext context) {
    return _KeadaanPusatSiam(
      ikon: CupertinoIcons.exclamationmark_triangle_fill,
      warna: TemaSiam.merah,
      judul: 'Terjadi gangguan',
      pesan: pesan,
      labelAksi: labelAksi,
      onAksi: onAksi,
    );
  }
}

class _KeadaanPusatSiam extends StatelessWidget {
  final IconData ikon;
  final Color warna;
  final String judul;
  final String pesan;
  final String? labelAksi;
  final VoidCallback? onAksi;

  const _KeadaanPusatSiam({
    required this.ikon,
    required this.warna,
    required this.judul,
    required this.pesan,
    this.labelAksi,
    this.onAksi,
  });

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: TemaSiam.tepiLayar * 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: warna.withValues(alpha: 0.13),
                shape: BoxShape.circle,
              ),
              child: Icon(ikon, color: warna, size: 34),
            ),
            const SizedBox(height: 16),
            Text(
              judul,
              textAlign: TextAlign.center,
              style: teks.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(pesan, textAlign: TextAlign.center, style: teks.bodySmall),
            if (labelAksi != null && onAksi != null) ...[
              const SizedBox(height: 18),
              GlassButton.custom(
                height: 46,
                style: GlassButtonStyle.prominent,
                shape: BentukSiam.kontrol,
                onTap: onAksi!,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Text(
                    labelAksi!,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
