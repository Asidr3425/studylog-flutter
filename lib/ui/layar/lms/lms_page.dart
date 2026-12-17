import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:studylog_flutter/core/tema_siam.dart';
import 'package:studylog_flutter/data/siam_dummy_data.dart';
import 'package:studylog_flutter/ui/komponen/komponen_siam.dart';

/// Modul milik Rengga (60%): LMS (materi, tugas, status unduhan lokal).
class LmsPage extends StatefulWidget {
  const LmsPage({super.key});

  @override
  State<LmsPage> createState() => _LmsPageState();
}

class _LmsPageState extends State<LmsPage> {
  String _filterMk = 'Semua';
  late final Map<String, bool> _unduhan = {
    for (final m in SiamDummyData.materiLms)
      '${m.kodeMk}-${m.pertemuan}': m.sudahUnduh,
  };

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final daftarMk = <String>[
      'Semua',
      ...{for (final m in SiamDummyData.materiLms) m.kodeMk},
    ];
    final daftar = _filterMk == 'Semua'
        ? SiamDummyData.materiLms
        : SiamDummyData.materiLms.where((m) => m.kodeMk == _filterMk).toList();
    final jumlahUnduh = _unduhan.values.where((v) => v).length;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: bilahKacaSiam(context, judul: 'LMS'),
      body: LatarSiam(
        child: ListView(
          padding: TemaSiam.paddingIsi(context),
          children: [
            KartuKacaSiam(
              child: Row(
                children: [
                  const Icon(
                    CupertinoIcons.collections_solid,
                    color: TemaSiam.mariner,
                    size: 28,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Materi & Tugas Semester 5',
                          style: teks.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$jumlahUnduh dari ${SiamDummyData.materiLms.length} berkas tersimpan lokal (bisa dibaca offline).',
                          style: teks.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final mk in daftarMk) ...[
                    GlassButton.custom(
                      useOwnLayer: true,
                      height: 36,
                      shape: BentukSiam.kontrol,
                      tintColor: _filterMk == mk
                          ? TemaSiam.mariner.withValues(alpha: 0.28)
                          : null,
                      onTap: () => setState(() => _filterMk = mk),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Text(
                          mk,
                          style: teks.labelMedium?.copyWith(
                            fontWeight: _filterMk == mk
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: _filterMk == mk ? TemaSiam.marinerTua : null,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            for (final m in daftar) ...[
              _buildKartuMateri(context, m),
              const SizedBox(height: TemaSiam.antarKartu),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildKartuMateri(BuildContext context, MateriLms m) {
    final teks = Theme.of(context).textTheme;
    final kunci = '${m.kodeMk}-${m.pertemuan}';
    final sudahUnduh = _unduhan[kunci] ?? false;

    return KartuDaftarSiam(
      onTap: () => _bukaDetailMateri(context, m, kunci),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            m.tipe == 'Tugas'
                ? CupertinoIcons.doc_checkmark_fill
                : CupertinoIcons.doc_text_fill,
            color: m.tipe == 'Tugas' ? TemaSiam.emas : TemaSiam.mariner,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${m.kodeMk} · Pertemuan ${m.pertemuan} (${m.tipe})',
                  style: teks.labelSmall?.copyWith(
                    color: TemaSiam.mariner,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  m.judul,
                  style: teks.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  '${m.namaMk} · Tenggat ${m.tenggat}',
                  style: teks.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: sudahUnduh ? 'Tersimpan lokal' : 'Unduh offline',
            icon: Icon(
              sudahUnduh
                  ? CupertinoIcons.checkmark_alt_circle_fill
                  : CupertinoIcons.cloud_download,
              color: sudahUnduh ? TemaSiam.hijau : TemaSiam.mariner,
            ),
            onPressed: () => setState(() => _unduhan[kunci] = !sudahUnduh),
          ),
        ],
      ),
    );
  }

  void _bukaDetailMateri(BuildContext context, MateriLms m, String kunci) {
    final sudahUnduh = _unduhan[kunci] ?? false;
    bukaLembarSiam<void>(
      context: context,
      builder: (sheetCtx) {
        final teks = Theme.of(sheetCtx).textTheme;
        return Material(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(TemaSiam.radiusHero),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(TemaSiam.tepiLayar),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${m.kodeMk} · Pertemuan ${m.pertemuan}',
                    style: teks.labelMedium?.copyWith(color: TemaSiam.mariner),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    m.judul,
                    style: teks.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Mata Kuliah: ${m.namaMk}'),
                  Text('Jenis: ${m.tipe} · Tenggat: ${m.tenggat}'),
                  Text(
                    'Status lokal: ${sudahUnduh ? "Tersimpan offline" : "Belum diunduh"}',
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () {
                      setState(() => _unduhan[kunci] = !sudahUnduh);
                      Navigator.pop(sheetCtx);
                    },
                    icon: Icon(
                      sudahUnduh
                          ? CupertinoIcons.trash
                          : CupertinoIcons.cloud_download,
                      size: 18,
                    ),
                    label: Text(
                      sudahUnduh
                          ? 'Hapus Unduhan Lokal'
                          : 'Simpan untuk Offline',
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
