import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:studylog_flutter/core/tema_siam.dart';
import 'package:studylog_flutter/data/siam_dummy_data.dart';
import 'package:studylog_flutter/ui/komponen/komponen_siam.dart';

import 'komponen_nilai.dart';
import 'nilai_aturan.dart';

/// Tab Rekap Nilai (F-NIL-01 s.d. F-NIL-04): IPK kumulatif, progres 144 SKS,
/// distribusi nilai A-E, serta penyaringan dan pengurutan lintas semester.
class TabRekapNilai extends StatefulWidget {
  final List<NilaiMataKuliah> riwayatNilai;
  final int? sksDitempuhResmi;
  final ValueChanged<int>? onLihatKhsSemester;

  const TabRekapNilai({
    super.key,
    required this.riwayatNilai,
    this.sksDitempuhResmi,
    this.onLihatKhsSemester,
  });

  @override
  State<TabRekapNilai> createState() => _TabRekapNilaiState();
}

class _TabRekapNilaiState extends State<TabRekapNilai> {
  int? _semesterFilter;
  FilterKelulusan _filter = FilterKelulusan.semua;
  UrutanNilai _urutan = UrutanNilai.semesterTerbaru;

  void _resetFilter() {
    setState(() {
      _semesterFilter = null;
      _filter = FilterKelulusan.semua;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.riwayatNilai.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: KeadaanKosongSiam(
          ikon: CupertinoIcons.doc_chart,
          judul: 'Belum Ada Rekap Nilai',
          pesan: 'Riwayat nilai mata kuliah lintas semester belum tersedia.',
        ),
      );
    }

    final rekap = NilaiAturan.hitungRekapKumulatif(
      widget.riwayatNilai,
      sksDitempuhResmi: widget.sksDitempuhResmi,
    );
    final tersaring = NilaiAturan.saringDanUrutkan(
      rekap.semuaRiwayat,
      semester: _semesterFilter,
      filter: _filter,
      urutan: _urutan,
    );
    final opsiSemester = <int?>[null, ...rekap.daftarSemester];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildKartuHero(context, rekap),
        const SizedBox(height: 14),
        _buildDistribusi(context, rekap),
        const SizedBox(height: 14),
        PemilihChipNilai<int?>(
          opsi: opsiSemester,
          terpilih: _semesterFilter,
          labelBuilder: (s) => s == null ? 'Semua Sem' : 'Sem $s',
          onPilih: (s) => setState(() => _semesterFilter = s),
        ),
        const SizedBox(height: 10),
        PemilihChipNilai<FilterKelulusan>(
          opsi: FilterKelulusan.values,
          terpilih: _filter,
          labelBuilder: (f) => f.label,
          onPilih: (f) => setState(() => _filter = f),
        ),
        const SizedBox(height: 10),
        PemilihChipNilai<UrutanNilai>(
          opsi: UrutanNilai.values,
          terpilih: _urutan,
          labelBuilder: (u) => u.label,
          onPilih: (u) => setState(() => _urutan = u),
        ),
        const SizedBox(height: 16),
        if (tersaring.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: KeadaanKosongSiam(
              ikon: CupertinoIcons.search,
              judul: 'Tidak Ada Mata Kuliah Cocok',
              pesan:
                  'Ubah penyaring semester atau status kelulusan untuk melihat daftar nilai.',
              labelAksi: 'Reset Filter',
              onAksi: _resetFilter,
            ),
          )
        else
          for (final entri in tersaring) ...[
            _buildKartuItem(context, entri),
            const SizedBox(height: TemaSiam.antarKartu),
          ],
      ],
    );
  }

  Widget _buildKartuHero(BuildContext context, RekapNilai rekap) {
    final teks = Theme.of(context).textTheme;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final persen = (rekap.rasioProgresSks * 100).round();

    return KartuKacaSiam(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Transkrip Kumulatif · ${SiamDummyData.mahasiswa.prodi}',
                  style: teks.labelMedium?.copyWith(
                    color: gelap ? const Color(0xFF93C5FD) : TemaSiam.marinerTua,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              LencanaNilai(
                label: '$persen% SKS',
                warnaLatar: TemaSiam.mariner.withValues(
                  alpha: gelap ? 0.25 : 0.14,
                ),
                warnaTeks: gelap ? const Color(0xFF93C5FD) : TemaSiam.marinerTua,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              StatRingkasNilai(
                label: 'IPK Kumulatif',
                nilai: NilaiAturan.formatDesimalId(rekap.ipk),
              ),
              StatRingkasNilai(
                label: 'Progres SKS',
                nilai: '${rekap.sksProgresTampil}/${rekap.targetSksLulus}',
              ),
              StatRingkasNilai(
                label: 'Total MK',
                nilai: '${rekap.semuaRiwayat.length} MK',
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(BentukSiam.radiusPegangan),
            child: LinearProgressIndicator(
              value: rekap.rasioProgresSks,
              minHeight: 8,
              backgroundColor: gelap
                  ? Colors.white.withValues(alpha: 0.12)
                  : TemaSiam.tinta.withValues(alpha: 0.08),
              valueColor: const AlwaysStoppedAnimation<Color>(TemaSiam.mariner),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDistribusi(BuildContext context, RekapNilai rekap) {
    final teks = Theme.of(context).textTheme;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    const huruf = ['A', 'B', 'C', 'D', 'E'];

    return KartuDaftarSiam(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Distribusi Nilai',
            style: teks.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final h in huruf)
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: gelap
                          ? Colors.white.withValues(alpha: 0.06)
                          : TemaSiam.permukaanTerang,
                      borderRadius: BorderRadius.circular(TemaSiam.radiusKecil),
                    ),
                    child: Column(
                      children: [
                        Text(
                          h,
                          style: teks.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: _warnaHuruf(h, gelap: gelap),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${rekap.distribusiHuruf[h] ?? 0}',
                          style: teks.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKartuItem(BuildContext context, EntriNilaiTerhitung entri) {
    final teks = Theme.of(context).textTheme;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final mk = entri.sumber;
    final bobotTeks = NilaiAturan.formatDesimalId(entri.bobotEfektif);
    final warna = _warnaHuruf(entri.hurufNormal, gelap: gelap);

    return KartuDaftarSiam(
      onTap: () => _bukaDetail(context, entri, warna),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: warna.withValues(alpha: gelap ? 0.24 : 0.14),
              borderRadius: BorderRadius.circular(TemaSiam.radiusKecil),
            ),
            child: Text(
              entri.hurufNormal,
              style: teks.titleSmall?.copyWith(
                color: warna,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    LencanaNilai(
                      label: '${mk.kode} · Sem ${mk.semester}',
                      warnaLatar: TemaSiam.mariner.withValues(
                        alpha: gelap ? 0.24 : 0.12,
                      ),
                      warnaTeks: gelap
                          ? const Color(0xFF93C5FD)
                          : TemaSiam.marinerTua,
                    ),
                    LencanaNilai(
                      label: '${mk.sks} SKS · $bobotTeks',
                      warnaLatar: gelap
                          ? Colors.white.withValues(alpha: 0.10)
                          : TemaSiam.tinta.withValues(alpha: 0.06),
                      warnaTeks: gelap ? Colors.white70 : TemaSiam.tintaKartu,
                    ),
                    if (entri.tertimpaMengulang)
                      LencanaNilai(
                        label: 'Riwayat Lama',
                        warnaLatar: TemaSiam.abu.withValues(alpha: 0.18),
                        warnaTeks: gelap ? Colors.white70 : TemaSiam.abu,
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  mk.nama,
                  style: teks.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Salin nilai ${mk.kode}',
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            icon: const Icon(CupertinoIcons.doc_on_doc, size: 18),
            onPressed: () {
              Clipboard.setData(
                ClipboardData(
                  text:
                      '${mk.kode} ${mk.nama} (Sem ${mk.semester}): ${entri.hurufNormal} ($bobotTeks), ${mk.sks} SKS',
                ),
              );
              ToastSiam.tampilkan(
                context,
                'Nilai ${mk.kode} disalin ke papan klip.',
              );
            },
          ),
        ],
      ),
    );
  }

  void _bukaDetail(
    BuildContext context,
    EntriNilaiTerhitung entri,
    Color warna,
  ) {
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final mk = entri.sumber;
    final bobotTeks = NilaiAturan.formatDesimalId(entri.bobotEfektif);

    bukaLembarDetailNilai(
      context: context,
      lencana: LencanaNilai(
        label: '${mk.kode} · Nilai ${entri.hurufNormal} ($bobotTeks)',
        warnaLatar: warna.withValues(alpha: gelap ? 0.24 : 0.14),
        warnaTeks: warna,
      ),
      judul: mk.nama,
      subjudul: 'Transkrip Semester ${mk.semester}',
      barisDetail: [
        DetailBarisNilai(
          ikon: CupertinoIcons.calendar,
          label: 'Semester Pengambilan',
          nilai: 'Semester ${mk.semester}',
        ),
        DetailBarisNilai(
          ikon: CupertinoIcons.book_fill,
          label: 'Bobot SKS',
          nilai: '${mk.sks} SKS',
        ),
        DetailBarisNilai(
          ikon: CupertinoIcons.checkmark_seal_fill,
          label: 'Status Kelulusan',
          nilai: entri.lulus ? 'Lulus' : 'Tidak Lulus (nilai E)',
        ),
      ],
      catatan: entri.tertimpaMengulang
          ? 'Nilai ini disimpan sebagai riwayat; perhitungan IPK memakai nilai mengulang terbaru.'
          : 'Termasuk dalam perhitungan IPK kumulatif.',
      labelAksiSekunder: widget.onLihatKhsSemester != null
          ? 'Lihat KHS Semester ${mk.semester}'
          : null,
      onAksiSekunder: widget.onLihatKhsSemester != null
          ? () => widget.onLihatKhsSemester!(mk.semester)
          : null,
    );
  }

  Color _warnaHuruf(String huruf, {required bool gelap}) {
    if (huruf.startsWith('A')) {
      return gelap ? TemaSiam.hijau : const Color(0xFF0F766E);
    }
    if (huruf.startsWith('B')) {
      return gelap ? const Color(0xFF93C5FD) : TemaSiam.marinerTua;
    }
    if (huruf.startsWith('C')) {
      return gelap ? TemaSiam.jingga : const Color(0xFFB45309);
    }
    return gelap ? const Color(0xFFFCA5A5) : TemaSiam.merah;
  }
}