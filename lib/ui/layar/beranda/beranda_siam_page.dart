import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:studylog_flutter/core/aturan_akademik.dart';
import 'package:studylog_flutter/core/tema_siam.dart';
import 'package:studylog_flutter/data/siam_dummy_data.dart';
import 'package:studylog_flutter/ui/komponen/komponen_siam.dart';
import 'package:studylog_flutter/ui/layar/akademik/krs/entri_krs_page.dart';
import 'package:studylog_flutter/ui/layar/jadwal/jadwal_kalender_page.dart';
import 'package:studylog_flutter/ui/layar/lms/lms_page.dart';
import 'package:studylog_flutter/ui/layar/nilai/nilai_khs_page.dart';
import 'package:studylog_flutter/ui/layar/pengaturan/pengaturan_page.dart';
import 'package:studylog_flutter/ui/layar/tugas_akhir/tugas_akhir_page.dart';

/// Beranda utama SIAM Mobile (milik Rengga — 60%).
/// Desain bersih & ringan ala iOS: 1 kartu kaca hero (IPK/SKS),
/// grid aksi cepat 4x2 dengan animasi spring ringan, jadwal terdekat,
/// dan akses modul StudyLog lama.
class BerandaSiamPage extends StatelessWidget {
  final VoidCallback onBukaCatatan;
  final VoidCallback onBukaLaporan;

  const BerandaSiamPage({
    super.key,
    required this.onBukaCatatan,
    required this.onBukaLaporan,
  });

  @override
  Widget build(BuildContext context) {
    final mhs = SiamDummyData.mahasiswa;
    final teks = Theme.of(context).textTheme;
    final batasSks = AturanAkademik.batasSksDariIps(SiamDummyData.ipsTerakhir);
    final jadwalHariIni = SiamDummyData.penawaranKrs.first;

    void bukaHalaman(Widget halaman) {
      Navigator.push(
        context,
        CupertinoPageRoute(builder: (_) => halaman),
      );
    }

    return LatarSiam(
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            TemaSiam.tepiLayar,
            14,
            TemaSiam.tepiLayar,
            120,
          ),
          children: [
            // Header ringkas + tombol Notifikasi & Profil
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SIAM Mobile',
                        style: teks.labelMedium?.copyWith(
                          color: TemaSiam.mariner,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        mhs.nama,
                        style: teks.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${mhs.nim} · ${mhs.prodi} (${mhs.kelas})',
                        style: teks.bodySmall,
                      ),
                    ],
                  ),
                ),
                _TombolIkonRingan(
                  ikon: CupertinoIcons.bell_fill,
                  warna: TemaSiam.mariner,
                  badge: true,
                  onTap: () => _bukaNotifikasi(context),
                ),
                const SizedBox(width: 8),
                _TombolIkonRingan(
                  ikon: CupertinoIcons.person_fill,
                  warna: TemaSiam.marinerTua,
                  onTap: () => bukaHalaman(const PengaturanPage()),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // 1-satunya KartuKacaSiam di Beranda: Ringkasan Akademik
            KartuKacaSiam(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: TemaSiam.hijau.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(
                            BentukSiam.radiusLencana,
                          ),
                        ),
                        child: Text(
                          mhs.statusAktif,
                          style: teks.labelSmall?.copyWith(
                            color: TemaSiam.hijau,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        'Angkatan ${mhs.angkatan}',
                        style: teks.labelSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _StatHero(
                        label: 'IPK',
                        nilai: SiamDummyData.ipk.toStringAsFixed(2),
                        aksen: true,
                      ),
                      _StatHero(
                        label: 'SKS Lulus',
                        nilai:
                            '${SiamDummyData.sksDitempuh}/${AturanAkademik.targetSksLulus}',
                      ),
                      _StatHero(
                        label: 'Jatah KRS',
                        nilai: '$batasSks SKS',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Grid 4x2 Layanan Akademik yang bersih & ringan
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _AksiCepat(
                  ikon: CupertinoIcons.add_circled_solid,
                  warna: TemaSiam.hijau,
                  label: 'Entri KRS',
                  onTap: () => bukaHalaman(const EntriKrsPage()),
                ),
                _AksiCepat(
                  ikon: CupertinoIcons.doc_chart_fill,
                  warna: TemaSiam.mariner,
                  label: 'KRS & KHS',
                  onTap: () => bukaHalaman(const NilaiKhsPage()),
                ),
                _AksiCepat(
                  ikon: CupertinoIcons.calendar,
                  warna: Colors.orange,
                  label: 'Jadwal',
                  onTap: () => bukaHalaman(const JadwalKalenderPage()),
                ),
                _AksiCepat(
                  ikon: CupertinoIcons.collections_solid,
                  warna: Colors.indigo,
                  label: 'LMS',
                  onTap: () => bukaHalaman(const LmsPage()),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _AksiCepat(
                  ikon: CupertinoIcons.book_solid,
                  warna: Colors.deepPurple,
                  label: 'KKP / Skripsi',
                  onTap: () => bukaHalaman(const TugasAkhirPage()),
                ),
                _AksiCepat(
                  ikon: CupertinoIcons.settings_solid,
                  warna: Colors.blueGrey,
                  label: 'Pengaturan',
                  onTap: () => bukaHalaman(const PengaturanPage()),
                ),
                _AksiCepat(
                  ikon: CupertinoIcons.doc_text_fill,
                  warna: TemaSiam.marinerTua,
                  label: 'Catatan',
                  onTap: onBukaCatatan,
                ),
                _AksiCepat(
                  ikon: CupertinoIcons.exclamationmark_triangle_fill,
                  warna: TemaSiam.merah,
                  label: 'Lapor',
                  onTap: onBukaLaporan,
                ),
              ],
            ),
            const SizedBox(height: 22),

            // Kuliah Terdekat
            Text(
              'Kuliah Terdekat',
              style: teks.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: TemaSiam.antarKartu),
            _TileSpring(
              onTap: () => bukaHalaman(const JadwalKalenderPage()),
              child: KartuDaftarSiam(
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: TemaSiam.mariner.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        CupertinoIcons.clock_fill,
                        color: TemaSiam.mariner,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            jadwalHariIni.nama,
                            style: teks.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${jadwalHariIni.hari}, ${jadwalHariIni.jam} · ${jadwalHariIni.ruang}',
                            style: teks.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const Icon(CupertinoIcons.chevron_right, size: 18),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _bukaNotifikasi(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final agenda = SiamDummyData.kalenderAkademik.take(3).toList();
    bukaLembarSiam(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(TemaSiam.tepiLayar),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Notifikasi Akademik',
              style: teks.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            for (final item in agenda) ...[
              KartuDaftarSiam(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(
                      CupertinoIcons.bell_circle_fill,
                      color: TemaSiam.mariner,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.judul,
                            style: teks.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(item.tanggal, style: teks.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatHero extends StatelessWidget {
  final String label;
  final String nilai;
  final bool aksen;

  const _StatHero({
    required this.label,
    required this.nilai,
    this.aksen = false,
  });

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: teks.labelSmall),
          const SizedBox(height: 2),
          Text(
            nilai,
            style: teks.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: aksen ? TemaSiam.mariner : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _TombolIkonRingan extends StatelessWidget {
  final IconData ikon;
  final Color warna;
  final bool badge;
  final VoidCallback onTap;

  const _TombolIkonRingan({
    required this.ikon,
    required this.warna,
    this.badge = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _TileSpring(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: warna.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(ikon, color: warna, size: 20),
          ),
          if (badge)
            Positioned(
              right: 2,
              top: 2,
              child: Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                  color: TemaSiam.merah,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AksiCepat extends StatelessWidget {
  final IconData ikon;
  final Color warna;
  final String label;
  final VoidCallback onTap;

  const _AksiCepat({
    required this.ikon,
    required this.warna,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Expanded(
      child: _TileSpring(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: warna.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(ikon, color: warna, size: 24),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: teks.labelSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _TileSpring extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const _TileSpring({required this.child, required this.onTap});

  @override
  State<_TileSpring> createState() => _TileSpringState();
}

class _TileSpringState extends State<_TileSpring> {
  bool _ditekan = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _ditekan = true),
      onTapUp: (_) {
        setState(() => _ditekan = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _ditekan = false),
      child: AnimatedScale(
        scale: _ditekan ? 0.92 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}
