import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import 'package:studylog_flutter/core/aturan_akademik.dart';
import 'package:studylog_flutter/core/tema_siam.dart';
import 'package:studylog_flutter/data/siam_dummy_data.dart';
import 'package:studylog_flutter/ui/komponen/komponen_siam.dart';

/// Modul milik Syanof (10%): KKP, KKN, dan Skripsi.
class TugasAkhirPage extends StatelessWidget {
  const TugasAkhirPage({super.key});

  @override
  Widget build(BuildContext context) {
    final daftarTugas = SiamDummyData.tugasAkhir;
    final sksSekarang = SiamDummyData.sksDitempuh;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: bilahKacaSiam(context, judul: 'KKP, KKN & Skripsi'),
      body: LatarSiam(
        child: ListView(
          padding: TemaSiam.paddingIsi(context),
          children: <Widget>[
            KartuKacaSiam(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Capaian SKS',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        '$sksSekarang',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: TemaSiam.mariner,
                            ),
                      ),
                      const SizedBox(width: 6),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          '/ ${AturanAkademik.targetSksLulus} SKS',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  GlassProgressIndicator.linear(
                    value: (sksSekarang / AturanAkademik.targetSksLulus).clamp(
                      0.0,
                      1.0,
                    ),
                    color: TemaSiam.mariner,
                    height: 6,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            for (final tugas in daftarTugas) ...<Widget>[
              _KartuTugas(tugas: tugas, sksSekarang: sksSekarang),
              const SizedBox(height: TemaSiam.antarKartu),
            ],
          ],
        ),
      ),
    );
  }
}

class _KartuTugas extends StatelessWidget {
  final StatusTugasAkhir tugas;
  final int sksSekarang;

  const _KartuTugas({required this.tugas, required this.sksSekarang});

  bool get _memenuhi => sksSekarang >= tugas.syaratSks;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final warna = _memenuhi ? TemaSiam.hijau : TemaSiam.abu;

    return KartuDaftarSiam(
      onTap: () => _bukaDetail(context),
      child: Row(
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: warna.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(TemaSiam.radiusSedang),
            ),
            child: Icon(
              _memenuhi
                  ? CupertinoIcons.checkmark_seal_fill
                  : CupertinoIcons.lock_fill,
              color: warna,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  tugas.jenis,
                  style: teks.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  tugas.status,
                  style: teks.labelSmall?.copyWith(
                    color: warna,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text('Syarat ${tugas.syaratSks} SKS', style: teks.labelSmall),
              ],
            ),
          ),
          const Icon(CupertinoIcons.chevron_right, size: 18),
        ],
      ),
    );
  }

  void _bukaDetail(BuildContext context) {
    final sisa = tugas.syaratSks - sksSekarang;

    bukaLembarSiam<void>(
      context: context,
      builder: (lembarContext) {
        final teks = Theme.of(lembarContext).textTheme;
        return Material(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(TemaSiam.radiusHero),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(TemaSiam.tepiLayar),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    tugas.jenis,
                    style: teks.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('Status: ${tugas.status}', style: teks.bodySmall),
                  const SizedBox(height: 14),
                  _baris(lembarContext, 'Judul', tugas.judul),
                  _baris(lembarContext, 'Pembimbing', tugas.pembimbing),
                  _baris(
                    lembarContext,
                    'Bimbingan',
                    '${tugas.jumlahBimbingan} kali',
                  ),
                  _baris(lembarContext, 'Syarat SKS', '${tugas.syaratSks} SKS'),
                  _baris(lembarContext, 'SKS saat ini', '$sksSekarang SKS'),
                  const SizedBox(height: 18),
                  if (_memenuhi)
                    GlassButton.custom(
                      height: 48,
                      width: double.infinity,
                      style: GlassButtonStyle.prominent,
                      tintColor: TemaSiam.mariner,
                      shape: BentukSiam.kontrol,
                      onTap: () {
                        Navigator.pop(lembarContext);
                        ToastSiam.tampilkan(
                          context,
                          'Simulasi pengajuan ${tugas.jenis} berhasil.',
                        );
                      },
                      child: const Text(
                        'Simulasi Pengajuan',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    )
                  else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: TemaSiam.abu.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(
                          TemaSiam.radiusBesar,
                        ),
                      ),
                      child: Text(
                        'SKS belum mencukupi. Kurang $sisa SKS lagi untuk '
                        'mendaftar ${tugas.jenis}.',
                        style: teks.labelSmall,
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

  Widget _baris(BuildContext context, String label, String nilai) {
    final teks = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(width: 104, child: Text(label, style: teks.labelSmall)),
          Expanded(
            child: Text(
              nilai,
              style: teks.bodySmall?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
