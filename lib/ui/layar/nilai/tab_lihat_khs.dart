import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:studylog_flutter/core/tema_siam.dart';
import 'package:studylog_flutter/data/siam_dummy_data.dart';
import 'package:studylog_flutter/ui/komponen/komponen_siam.dart';

import 'komponen_nilai.dart';
import 'nilai_aturan.dart';

/// Tab Lihat KHS (F-KHS-01 s.d. F-KHS-05): nilai per semester, IPS/IPK,
/// SKS lulus vs ditempuh, grafik batang IPS, dan sorotan nilai di bawah ambang.
class TabLihatKhs extends StatelessWidget {
  final List<NilaiMataKuliah> riwayatNilai;
  final int semesterDipilih;
  final ValueChanged<int> onPilihSemester;

  const TabLihatKhs({
    super.key,
    required this.riwayatNilai,
    required this.semesterDipilih,
    required this.onPilihSemester,
  });

  @override
  Widget build(BuildContext context) {
    final daftarSemester = NilaiAturan.daftarSemesterTersedia(riwayatNilai);
    if (daftarSemester.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: KeadaanKosongSiam(
          ikon: CupertinoIcons.doc_chart,
          judul: 'Belum Ada Data KHS',
          pesan: 'Riwayat hasil studi per semester belum tersedia.',
        ),
      );
    }

    final khs = NilaiAturan.hitungKhsSemester(riwayatNilai, semesterDipilih);
    final tren = [
      for (final s in daftarSemester)
        NilaiAturan.hitungKhsSemester(riwayatNilai, s),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PemilihChipNilai<int>(
          opsi: daftarSemester,
          terpilih: semesterDipilih,
          labelBuilder: (s) => 'Semester $s',
          onPilih: onPilihSemester,
        ),
        const SizedBox(height: 14),
        _buildKartuHero(context, khs),
        const SizedBox(height: 14),
        _GrafikIpsSemester(
          tren: tren,
          semesterAktif: semesterDipilih,
          onPilihSemester: onPilihSemester,
        ),
        const SizedBox(height: 16),
        if (khs.daftarNilai.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: KeadaanKosongSiam(
              ikon: CupertinoIcons.doc_text_search,
              judul: 'Nilai Semester Belum Terbit',
              pesan: 'Belum ada mata kuliah yang dinilai pada semester ini.',
            ),
          )
        else
          for (final entri in khs.daftarNilai) ...[
            _buildKartuNilai(context, entri),
            const SizedBox(height: TemaSiam.antarKartu),
          ],
      ],
    );
  }

  Widget _buildKartuHero(BuildContext context, RingkasanKhs khs) {
    final teks = Theme.of(context).textTheme;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    return KartuKacaSiam(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'KHS Semester ${khs.semester}',
                  style: teks.labelMedium?.copyWith(
                    color: gelap ? const Color(0xFF93C5FD) : TemaSiam.marinerTua,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              LencanaNilai(
                label: 'Lulus ${khs.sksLulusSemester}/${khs.sksSemester} SKS',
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
                label: 'IPS Semester',
                nilai: NilaiAturan.formatDesimalId(khs.ips),
              ),
              StatRingkasNilai(
                label: 'IPK s.d. Sem ${khs.semester}',
                nilai: NilaiAturan.formatDesimalId(khs.ipkSampaiSemester),
              ),
              StatRingkasNilai(
                label: 'SKS Ditempuh',
                nilai: '${khs.sksSemester} SKS',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKartuNilai(BuildContext context, EntriNilaiTerhitung entri) {
    final teks = Theme.of(context).textTheme;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final mk = entri.sumber;
    final gaya = _gayaMutu(entri, gelap: gelap);
    final bobotTeks = NilaiAturan.formatDesimalId(entri.bobotEfektif);

    return KartuDaftarSiam(
      onTap: () => _bukaDetailNilai(context, entri, gaya),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: gaya.latar,
              borderRadius: BorderRadius.circular(TemaSiam.radiusKecil),
            ),
            child: Text(
              entri.hurufNormal,
              style: teks.titleSmall?.copyWith(
                color: gaya.teks,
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
                      label: mk.kode,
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
                    if (entri.diBawahAmbang)
                      LencanaNilai(
                        label: 'Di Bawah Ambang',
                        warnaLatar: TemaSiam.merah.withValues(
                          alpha: gelap ? 0.26 : 0.14,
                        ),
                        warnaTeks: gelap
                            ? const Color(0xFFFCA5A5)
                            : TemaSiam.merah,
                      ),
                    if (entri.tertimpaMengulang)
                      LencanaNilai(
                        label: 'Diganti Mengulang',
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
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Icon(CupertinoIcons.chevron_right, size: 16),
          ),
        ],
      ),
    );
  }

  void _bukaDetailNilai(
    BuildContext context,
    EntriNilaiTerhitung entri,
    _GayaMutu gaya,
  ) {
    final mk = entri.sumber;
    final bobotTeks = NilaiAturan.formatDesimalId(entri.bobotEfektif);
    final mutuTeks = NilaiAturan.formatDesimalId(entri.bobotEfektif * mk.sks);

    bukaLembarDetailNilai(
      context: context,
      lencana: LencanaNilai(
        label: '${mk.kode} · Nilai ${entri.hurufNormal} ($bobotTeks)',
        warnaLatar: gaya.latar,
        warnaTeks: gaya.teks,
      ),
      judul: mk.nama,
      subjudul: 'Rincian hasil studi Semester ${mk.semester}',
      barisDetail: [
        DetailBarisNilai(
          ikon: CupertinoIcons.book_fill,
          label: 'Bobot SKS',
          nilai: '${mk.sks} SKS',
        ),
        DetailBarisNilai(
          ikon: CupertinoIcons.chart_bar_fill,
          label: 'Nilai Huruf & Angka',
          nilai: '${entri.hurufNormal} ($bobotTeks) · Mutu $mutuTeks',
        ),
        DetailBarisNilai(
          ikon: CupertinoIcons.checkmark_seal_fill,
          label: 'Status Kelulusan',
          nilai: entri.lulus
              ? (entri.diBawahAmbang ? 'Lulus (Di Bawah Ambang)' : 'Lulus')
              : 'Tidak Lulus (SKS tidak dihitung lulus)',
        ),
      ],
      catatan: entri.tertimpaMengulang
          ? 'Nilai ini disimpan sebagai riwayat dan sudah digantikan nilai semester lebih baru pada perhitungan IPK.'
          : 'IPS dan IPK dibulatkan 2 desimal di akhir perhitungan.',
      labelAksiSekunder: 'Salin Nilai',
      onAksiSekunder: () {
        Clipboard.setData(
          ClipboardData(
            text:
                '${mk.kode} ${mk.nama} (Sem ${mk.semester}): ${entri.hurufNormal} ($bobotTeks), ${mk.sks} SKS',
          ),
        );
        ToastSiam.tampilkan(context, 'Nilai ${mk.kode} disalin ke papan klip.');
      },
    );
  }

  _GayaMutu _gayaMutu(EntriNilaiTerhitung entri, {required bool gelap}) {
    if (entri.diBawahAmbang) {
      return _GayaMutu(
        latar: TemaSiam.merah.withValues(alpha: gelap ? 0.26 : 0.14),
        teks: gelap ? const Color(0xFFFCA5A5) : TemaSiam.merah,
      );
    }
    if (entri.hurufNormal.startsWith('A')) {
      return _GayaMutu(
        latar: TemaSiam.hijau.withValues(alpha: gelap ? 0.24 : 0.16),
        teks: gelap ? TemaSiam.hijau : const Color(0xFF0F766E),
      );
    }
    if (entri.hurufNormal.startsWith('B')) {
      return _GayaMutu(
        latar: TemaSiam.mariner.withValues(alpha: gelap ? 0.25 : 0.14),
        teks: gelap ? const Color(0xFF93C5FD) : TemaSiam.marinerTua,
      );
    }
    return _GayaMutu(
      latar: TemaSiam.jingga.withValues(alpha: gelap ? 0.24 : 0.16),
      teks: gelap ? TemaSiam.jingga : const Color(0xFFB45309),
    );
  }
}

class _GrafikIpsSemester extends StatelessWidget {
  final List<RingkasanKhs> tren;
  final int semesterAktif;
  final ValueChanged<int> onPilihSemester;

  const _GrafikIpsSemester({
    required this.tren,
    required this.semesterAktif,
    required this.onPilihSemester,
  });

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final gelap = Theme.of(context).brightness == Brightness.dark;

    return KartuDaftarSiam(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Perbandingan IPS Antarsemester',
            style: teks.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 132,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final item in tren)
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(TemaSiam.radiusKecil),
                      onTap: () => onPilihSemester(item.semester),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              NilaiAturan.formatDesimalId(item.ips),
                              style: teks.labelSmall?.copyWith(
                                fontWeight: item.semester == semesterAktif
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              height: item.ips <= 0
                                  ? 4
                                  : 26 + (item.ips / 4.0) * 58,
                              decoration: BoxDecoration(
                                color: item.semester == semesterAktif
                                    ? TemaSiam.mariner
                                    : TemaSiam.mariner.withValues(
                                        alpha: gelap ? 0.30 : 0.20,
                                      ),
                                borderRadius: BorderRadius.circular(
                                  item.ips <= 0
                                      ? BentukSiam.radiusPegangan
                                      : TemaSiam.radiusKecil,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Sem ${item.semester}',
                              style: teks.labelSmall?.copyWith(
                                fontWeight: item.semester == semesterAktif
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GayaMutu {
  final Color latar;
  final Color teks;
  const _GayaMutu({required this.latar, required this.teks});
}