import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:studylog_flutter/core/tema_siam.dart';
import 'package:studylog_flutter/data/siam_dummy_data.dart';
import 'package:studylog_flutter/ui/komponen/komponen_siam.dart';

import 'nilai_aturan.dart';
import 'tab_lihat_khs.dart';
import 'tab_lihat_krs.dart';
import 'tab_rekap_nilai.dart';

/// Modul milik Andi (10%): Lihat KRS, Lihat KHS, dan Rekap Nilai.
class NilaiKhsPage extends StatefulWidget {
  final List<NilaiMataKuliah>? riwayatNilai;
  final int? sksDitempuhResmi;
  final bool memuat;
  final String? pesanGalat;
  final VoidCallback? onCobaLagi;
  final int tabAwal;
  final String statusSinkron;

  const NilaiKhsPage({
    super.key,
    this.riwayatNilai,
    this.sksDitempuhResmi,
    this.memuat = false,
    this.pesanGalat,
    this.onCobaLagi,
    this.tabAwal = 0,
    this.statusSinkron = 'Data lokal SIAM · Tersinkron',
  });

  @override
  State<NilaiKhsPage> createState() => _NilaiKhsPageState();
}

class _NilaiKhsPageState extends State<NilaiKhsPage> {
  late int _tabAktif;
  late int _semesterKhs;

  List<NilaiMataKuliah> get _riwayatAktif =>
      widget.riwayatNilai ?? SiamDummyData.riwayatNilai;

  int? get _sksResmiAktif => widget.riwayatNilai == null
      ? (widget.sksDitempuhResmi ?? SiamDummyData.sksDitempuh)
      : widget.sksDitempuhResmi;

  @override
  void initState() {
    super.initState();
    _tabAktif = widget.tabAwal.clamp(0, 2);
    final daftarSem = NilaiAturan.daftarSemesterTersedia(_riwayatAktif);
    _semesterKhs = daftarSem.isEmpty ? 1 : daftarSem.last;
  }

  @override
  void didUpdateWidget(covariant NilaiKhsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.riwayatNilai != widget.riwayatNilai) {
      final daftarSem = NilaiAturan.daftarSemesterTersedia(_riwayatAktif);
      if (daftarSem.isNotEmpty && !daftarSem.contains(_semesterKhs)) {
        _semesterKhs = daftarSem.last;
      }
    }
  }

  void _bukaKhsSemester(int semester) {
    setState(() {
      _semesterKhs = semester;
      _tabAktif = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: bilahKacaSiam(context, judul: 'KRS, KHS & Nilai'),
      body: LatarSiam(child: _buildIsi(context)),
    );
  }

  Widget _buildIsi(BuildContext context) {
    if (widget.memuat) {
      return const KerangkaMemuatSiam();
    }

    if (widget.pesanGalat != null) {
      return Padding(
        padding: EdgeInsets.only(
          top: MediaQuery.paddingOf(context).top + TemaSiam.tinggiBilahKaca,
        ),
        child: KeadaanGalatSiam(
          pesan: widget.pesanGalat!,
          onAksi: widget.onCobaLagi,
        ),
      );
    }

    final gelap = Theme.of(context).brightness == Brightness.dark;
    final teks = Theme.of(context).textTheme;

    return ListView(
      padding: TemaSiam.paddingIsi(context),
      children: [
        PenandaSinkronSiam(
          teks: widget.statusSinkron,
          ikon: CupertinoIcons.checkmark_shield,
        ),
        const SizedBox(height: 12),
        GlassSegmentedControl(
          useOwnLayer: true,
          height: 44,
          borderRadius: TemaSiam.radiusSedang,
          indicatorBorderRadius: TemaSiam.radiusKecil,
          labelPadding: const EdgeInsets.symmetric(horizontal: 6),
          backgroundColor: gelap
              ? TemaSiam.kartuSolidGelap.withValues(alpha: 0.72)
              : Colors.white.withValues(alpha: 0.58),
          indicatorColor: gelap
              ? TemaSiam.mariner.withValues(alpha: 0.34)
              : TemaSiam.mariner.withValues(alpha: 0.16),
          selectedTextStyle: teks.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: gelap ? Colors.white : TemaSiam.marinerTua,
          ),
          unselectedTextStyle: teks.labelMedium?.copyWith(
            fontWeight: FontWeight.w500,
            color: gelap
                ? Colors.white.withValues(alpha: 0.72)
                : TemaSiam.tinta.withValues(alpha: 0.70),
          ),
          segments: const [
            GlassSegment(label: 'Lihat KRS'),
            GlassSegment(label: 'Lihat KHS'),
            GlassSegment(label: 'Rekap Nilai'),
          ],
          selectedIndex: _tabAktif,
          onSegmentSelected: (index) => setState(() => _tabAktif = index),
        ),
        const SizedBox(height: 16),
        if (_tabAktif == 0)
          TabLihatKrs(riwayatNilai: _riwayatAktif)
        else if (_tabAktif == 1)
          TabLihatKhs(
            riwayatNilai: _riwayatAktif,
            semesterDipilih: _semesterKhs,
            onPilihSemester: (sem) => setState(() => _semesterKhs = sem),
          )
        else
          TabRekapNilai(
            riwayatNilai: _riwayatAktif,
            sksDitempuhResmi: _sksResmiAktif,
            onLihatKhsSemester: _bukaKhsSemester,
          ),
      ],
    );
  }
}