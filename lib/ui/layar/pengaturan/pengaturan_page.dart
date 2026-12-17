import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:provider/provider.dart';
import 'package:studylog_flutter/core/tema_siam.dart';
import 'package:studylog_flutter/data/siam_dummy_data.dart';
import 'package:studylog_flutter/ui/komponen/komponen_siam.dart';

import 'pengaturan_view_model.dart';

/// Modul milik Jud Son / Einstain (10%): Pengaturan in-app & pemeliharaan modul lama.
class PengaturanPage extends StatelessWidget {
  const PengaturanPage({super.key});

  static const List<_Anggota> _tim = [
    _Anggota(
      'Muhammad Rengga Wicaksono',
      '2411044',
      'Lead · Arsitektur, UI Remake, Beranda, KRS, LMS',
    ),
    _Anggota(
      'Hanif Ahmad',
      '2411098',
      'Jadwal Kuliah, Jadwal Ujian & Kalender Akademik',
    ),
    _Anggota(
      'Andi Ahmad Harun Arrasyid',
      '2411011',
      'Lihat KRS, Lihat KHS & Rekap Nilai',
    ),
    _Anggota('Syanov Nur Rahmat', '2411056', 'KKP, KKN & Skripsi'),
    _Anggota(
      'Jud Son Phangestu',
      '2411090',
      'Pengaturan & pemeliharaan modul lama',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final vm = context.watch<PengaturanViewModel>();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: bilahKacaSiam(context, judul: 'Pengaturan'),
      body: LatarSiam(
        child: ListView(
          padding: TemaSiam.paddingIsi(context),
          children: [
            // Satu-satunya kartu kaca di layar ini (aturan NF-UI-01).
            const _KartuProfil(profil: SiamDummyData.mahasiswa),
            const SizedBox(height: 24),

            // ---- Mode Tampilan ----
            const _JudulBagian('Mode Tampilan'),
            KartuDaftarSiam(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: GlassSegmentedControl(
                      segments: const [
                        GlassSegment(label: 'Sistem'),
                        GlassSegment(label: 'Terang'),
                        GlassSegment(label: 'Gelap'),
                      ],
                      borderRadius: TemaSiam.radiusSedang,
                      indicatorBorderRadius: TemaSiam.radiusKecil,
                      selectedIndex: _indeksModeTema(vm.modeTema),
                      onSegmentSelected: (indeks) =>
                          vm.ubahModeTema(switch (indeks) {
                            1 => ThemeMode.light,
                            2 => ThemeMode.dark,
                            _ => ThemeMode.system,
                          }),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(_keteranganMode(vm.modeTema), style: teks.bodySmall),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ---- Info Penyimpanan Lokal ----
            const _JudulBagian('Penyimpanan Lokal'),
            KartuDaftarSiam(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        CupertinoIcons.folder_fill,
                        color: TemaSiam.mariner,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Total cache',
                          style: teks.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        formatUkuranCache(vm.totalCacheKb),
                        style: teks.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  for (final item in vm.cache)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.nama, style: teks.bodyMedium),
                                Text(item.keterangan, style: teks.bodySmall),
                              ],
                            ),
                          ),
                          Text(
                            formatUkuranCache(item.ukuranKb),
                            style: teks.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: double.infinity,
                    child: GlassButton.custom(
                      height: 44,
                      surfaceStyle: GlassSurfaceStyle.solid,
                      shape: BentukSiam.kontrol,
                      enabled: !vm.cacheKosong,
                      onTap: () => _konfirmasiBersihkan(context),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            CupertinoIcons.trash,
                            size: 16,
                            color: TemaSiam.mariner,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Bersihkan cache',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Hanya cache dummy. Catatan kuliah dan laporan fasilitas '
                    'tidak ikut terhapus.',
                    style: teks.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ---- Tentang Aplikasi ----
            const _JudulBagian('Tentang Aplikasi'),
            KartuDaftarSiam(
              onTap: () => _bukaTim(context),
              child: Row(
                children: [
                  const Icon(
                    CupertinoIcons.info_circle_fill,
                    color: TemaSiam.mariner,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SIAM Mobile v0.1',
                          style: teks.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Universitas Mulia · Lihat tim pengembang',
                          style: teks.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const Icon(CupertinoIcons.chevron_right, size: 18),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _keteranganMode(ThemeMode mode) => switch (mode) {
    ThemeMode.system => 'Mengikuti pengaturan tema di HP.',
    ThemeMode.light => 'Selalu memakai tampilan terang.',
    ThemeMode.dark => 'Selalu memakai tampilan gelap.',
  };

  static int _indeksModeTema(ThemeMode mode) => switch (mode) {
    ThemeMode.system => 0,
    ThemeMode.light => 1,
    ThemeMode.dark => 2,
  };

  Future<void> _konfirmasiBersihkan(BuildContext context) async {
    // Diambil sebelum await supaya context tidak dipakai setelah jeda async.
    final vm = context.read<PengaturanViewModel>();

    final setuju = await showGlassConfirmationDialog<bool>(
      context: context,
      title: 'Bersihkan cache?',
      message:
          'Cache dummy akan dikosongkan. Catatan kuliah dan laporan '
          'fasilitas tetap aman.',
      actions: [
        GlassConfirmationDialogAction(
          label: 'Bersihkan',
          isDestructive: true,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );

    if (setuju != true) return;
    vm.bersihkanCache();
    if (!context.mounted) return;
    ToastSiam.tampilkan(context, 'Cache dummy dibersihkan.');
  }

  void _bukaTim(BuildContext context) {
    bukaLembarSiam<void>(
      context: context,
      builder: (sheetCtx) {
        final teks = Theme.of(sheetCtx).textTheme;
        // Material + SafeArea wajib: tanpa alas ini lembar transparan dan
        // isi halaman di belakangnya tembus (pola sama dengan lms_page).
        return Material(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(TemaSiam.radiusHero),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(TemaSiam.tepiLayar),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tim Pengembang',
                      style: teks.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'SIAM Mobile v0.1 · Universitas Mulia',
                      style: teks.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    for (final anggota in _tim) ...[
                      KartuDaftarSiam(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              anggota.nama,
                              style: teks.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text('NIM ${anggota.nim}', style: teks.bodySmall),
                            const SizedBox(height: 2),
                            Text(anggota.peran, style: teks.bodySmall),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Anggota {
  final String nama;
  final String nim;
  final String peran;
  const _Anggota(this.nama, this.nim, this.peran);
}

class _JudulBagian extends StatelessWidget {
  final String judul;
  const _JudulBagian(this.judul);

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        judul,
        style: teks.titleSmall?.copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _KartuProfil extends StatelessWidget {
  final ProfilMahasiswa profil;
  const _KartuProfil({required this.profil});

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return KartuKacaSiam(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: TemaSiam.mariner.withValues(alpha: 0.16),
                child: const Icon(
                  CupertinoIcons.person_crop_circle_fill,
                  color: TemaSiam.mariner,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profil.nama,
                      style: teks.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text('NIM ${profil.nim}', style: teks.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _BarisInfo(label: 'Program studi', nilai: profil.prodi),
          _BarisInfo(
            label: 'Kelas',
            nilai: '${profil.kelas} · Semester ${profil.semesterAktif}',
          ),
          _BarisInfo(label: 'Dosen wali', nilai: profil.dosenWali),
          _BarisInfo(label: 'Status', nilai: profil.statusAktif),
        ],
      ),
    );
  }
}

class _BarisInfo extends StatelessWidget {
  final String label;
  final String nilai;
  const _BarisInfo({required this.label, required this.nilai});

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 104, child: Text(label, style: teks.bodySmall)),
          Expanded(
            child: Text(
              nilai,
              style: teks.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
