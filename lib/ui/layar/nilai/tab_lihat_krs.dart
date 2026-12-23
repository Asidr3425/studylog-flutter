import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:studylog_flutter/core/aturan_akademik.dart';
import 'package:studylog_flutter/core/tema_siam.dart';
import 'package:studylog_flutter/data/siam_dummy_data.dart';
import 'package:studylog_flutter/ui/komponen/komponen_siam.dart';
import 'package:studylog_flutter/ui/layar/akademik/krs/krs_view_model.dart';

import 'komponen_nilai.dart';
import 'nilai_aturan.dart';

/// Tab Lihat KRS (F-LKRS-01 s.d. F-LKRS-04): KRS aktif dari [KrsViewModel]
/// beserta riwayat semester lampau.
class TabLihatKrs extends StatefulWidget {
  final List<NilaiMataKuliah> riwayatNilai;

  const TabLihatKrs({super.key, required this.riwayatNilai});

  @override
  State<TabLihatKrs> createState() => _TabLihatKrsState();
}

class _TabLihatKrsState extends State<TabLihatKrs> {
  late int _semesterDipilih;

  @override
  void initState() {
    super.initState();
    _semesterDipilih = SiamDummyData.mahasiswa.semesterAktif;
  }

  KrsViewModel? _bacaKrsViewModel(BuildContext context) {
    try {
      return context.watch<KrsViewModel>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final krsVm = _bacaKrsViewModel(context);
    final semesterAktif = SiamDummyData.mahasiswa.semesterAktif;
    final riwayatSemester = NilaiAturan.daftarSemesterTersedia(
      widget.riwayatNilai,
    ).reversed.toList();
    final opsiSemester = <int>[
      semesterAktif,
      for (final s in riwayatSemester)
        if (s != semesterAktif) s,
    ];

    final adalahAktif = _semesterDipilih == semesterAktif;
    final daftarAktif = krsVm?.dipilih ?? const <MataKuliahTawaran>[];
    final daftarLampau = widget.riwayatNilai
        .where((item) => item.semester == _semesterDipilih)
        .toList(growable: false);

    final status = krsVm?.status ?? StatusKrs.draft;
    final totalSks = adalahAktif
        ? (krsVm?.totalSks ?? 0)
        : daftarLampau.fold<int>(0, (s, item) => s + item.sks);
    final batasSks =
        krsVm?.batasSks ??
        AturanAkademik.batasSksDariIps(SiamDummyData.ipsTerakhir);
    final jumlahMk = adalahAktif ? daftarAktif.length : daftarLampau.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PemilihChipNilai<int>(
          opsi: opsiSemester,
          terpilih: _semesterDipilih,
          labelBuilder: (s) =>
              s == semesterAktif ? 'Sem $s (Aktif)' : 'Semester $s',
          onPilih: (s) => setState(() => _semesterDipilih = s),
        ),
        const SizedBox(height: 14),
        _buildKartuHero(
          context,
          adalahAktif: adalahAktif,
          status: status,
          totalSks: totalSks,
          batasSks: batasSks,
          jumlahMk: jumlahMk,
        ),
        const SizedBox(height: 16),
        if (adalahAktif)
          ..._buildDaftarAktif(context, daftarAktif)
        else
          ..._buildDaftarLampau(context, daftarLampau),
      ],
    );
  }

  Widget _buildKartuHero(
    BuildContext context, {
    required bool adalahAktif,
    required StatusKrs status,
    required int totalSks,
    required int batasSks,
    required int jumlahMk,
  }) {
    final teks = Theme.of(context).textTheme;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final warnaStatus = !adalahAktif
        ? TemaSiam.hijau
        : switch (status) {
            StatusKrs.disetujui => TemaSiam.hijau,
            StatusKrs.diajukan => TemaSiam.jingga,
            StatusKrs.draft => TemaSiam.mariner,
          };
    final labelStatus = adalahAktif ? status.label : 'Disetujui · Selesai';

    return KartuKacaSiam(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  adalahAktif
                      ? 'KRS Semester $_semesterDipilih · ${SiamDummyData.mahasiswa.kelas}'
                      : 'Riwayat KRS Semester $_semesterDipilih',
                  style: teks.labelMedium?.copyWith(
                    color: gelap ? const Color(0xFF93C5FD) : TemaSiam.marinerTua,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              LencanaNilai(
                label: labelStatus,
                warnaLatar: warnaStatus.withValues(alpha: gelap ? 0.25 : 0.14),
                warnaTeks: warnaStatus == TemaSiam.mariner
                    ? (gelap ? const Color(0xFF93C5FD) : TemaSiam.marinerTua)
                    : warnaStatus,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              StatRingkasNilai(
                label: 'Total SKS',
                nilai: adalahAktif ? '$totalSks / $batasSks' : '$totalSks SKS',
              ),
              StatRingkasNilai(label: 'Mata Kuliah', nilai: '$jumlahMk MK'),
              StatRingkasNilai(
                label: 'Dosen Wali',
                nilai: SiamDummyData.mahasiswa.dosenWali.split(',').first,
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _buildDaftarAktif(
    BuildContext context,
    List<MataKuliahTawaran> daftar,
  ) {
    if (daftar.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: KeadaanKosongSiam(
            ikon: CupertinoIcons.doc_text,
            judul: 'KRS Semester Aktif Kosong',
            pesan:
                'Belum ada mata kuliah yang dipilih. Tambahkan mata kuliah melalui tab KRS untuk melihat rincian di sini.',
          ),
        ),
      ];
    }

    final teks = Theme.of(context).textTheme;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    return [
      for (final mk in daftar) ...[
        KartuDaftarSiam(
          onTap: () => _bukaDetailMkAktif(context, mk),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: TemaSiam.mariner.withValues(alpha: gelap ? 0.24 : 0.12),
                  borderRadius: BorderRadius.circular(TemaSiam.radiusKecil),
                ),
                child: const Icon(
                  CupertinoIcons.book_fill,
                  color: TemaSiam.mariner,
                  size: 20,
                  semanticLabel: 'Mata kuliah KRS',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        LencanaNilai(
                          label: '${mk.kode} · ${mk.kelas}',
                          warnaLatar: TemaSiam.mariner.withValues(
                            alpha: gelap ? 0.24 : 0.12,
                          ),
                          warnaTeks: gelap
                              ? const Color(0xFF93C5FD)
                              : TemaSiam.marinerTua,
                        ),
                        const SizedBox(width: 6),
                        LencanaNilai(
                          label: '${mk.sks} SKS',
                          warnaLatar: gelap
                              ? Colors.white.withValues(alpha: 0.10)
                              : TemaSiam.tinta.withValues(alpha: 0.06),
                          warnaTeks: gelap
                              ? Colors.white70
                              : TemaSiam.tintaKartu,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      mk.nama,
                      style: teks.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    BarisMetaNilai(
                      ikon: CupertinoIcons.clock,
                      teks: '${mk.hari}, ${mk.jam} · ${mk.ruang}',
                    ),
                    const SizedBox(height: 4),
                    BarisMetaNilai(
                      ikon: CupertinoIcons.person_fill,
                      teks: mk.dosen,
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
        ),
        const SizedBox(height: TemaSiam.antarKartu),
      ],
    ];
  }

  List<Widget> _buildDaftarLampau(
    BuildContext context,
    List<NilaiMataKuliah> daftar,
  ) {
    if (daftar.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: KeadaanKosongSiam(
            ikon: CupertinoIcons.doc_text,
            judul: 'Riwayat KRS Tidak Tersedia',
            pesan: 'Belum ada data mata kuliah tercatat untuk semester ini.',
          ),
        ),
      ];
    }

    final teks = Theme.of(context).textTheme;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    return [
      for (final item in daftar) ...[
        KartuDaftarSiam(
          onTap: () => bukaLembarDetailNilai(
            context: context,
            lencana: LencanaNilai(
              label: '${item.kode} · ${item.sks} SKS',
              warnaLatar: TemaSiam.mariner.withValues(alpha: gelap ? 0.24 : 0.12),
              warnaTeks: gelap ? const Color(0xFF93C5FD) : TemaSiam.marinerTua,
            ),
            judul: item.nama,
            subjudul: 'Riwayat KRS Semester ${item.semester}',
            barisDetail: [
              DetailBarisNilai(
                ikon: CupertinoIcons.calendar,
                label: 'Semester Pengambilan',
                nilai: 'Semester ${item.semester}',
              ),
              DetailBarisNilai(
                ikon: CupertinoIcons.book_fill,
                label: 'Bobot SKS',
                nilai: '${item.sks} SKS',
              ),
              DetailBarisNilai(
                ikon: CupertinoIcons.doc_checkmark_fill,
                label: 'Status',
                nilai: 'Selesai · Nilai ${item.huruf}',
              ),
            ],
            catatan:
                'Untuk rincian bobot angka dan IPS semester ini, buka tab Lihat KHS.',
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        LencanaNilai(
                          label: item.kode,
                          warnaLatar: TemaSiam.mariner.withValues(
                            alpha: gelap ? 0.24 : 0.12,
                          ),
                          warnaTeks: gelap
                              ? const Color(0xFF93C5FD)
                              : TemaSiam.marinerTua,
                        ),
                        const SizedBox(width: 6),
                        LencanaNilai(
                          label: '${item.sks} SKS',
                          warnaLatar: gelap
                              ? Colors.white.withValues(alpha: 0.10)
                              : TemaSiam.tinta.withValues(alpha: 0.06),
                          warnaTeks: gelap
                              ? Colors.white70
                              : TemaSiam.tintaKartu,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.nama,
                      style: teks.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(CupertinoIcons.chevron_right, size: 16),
            ],
          ),
        ),
        const SizedBox(height: TemaSiam.antarKartu),
      ],
    ];
  }

  void _bukaDetailMkAktif(BuildContext context, MataKuliahTawaran mk) {
    final gelap = Theme.of(context).brightness == Brightness.dark;
    bukaLembarDetailNilai(
      context: context,
      lencana: LencanaNilai(
        label: '${mk.kode} · Kelas ${mk.kelas} · ${mk.sks} SKS',
        warnaLatar: TemaSiam.mariner.withValues(alpha: gelap ? 0.25 : 0.12),
        warnaTeks: gelap ? const Color(0xFF93C5FD) : TemaSiam.marinerTua,
      ),
      judul: mk.nama,
      subjudul: 'Rincian mata kuliah pada KRS aktif',
      barisDetail: [
        DetailBarisNilai(
          ikon: CupertinoIcons.calendar,
          label: 'Jadwal Kuliah',
          nilai: '${mk.hari}, ${mk.jam}',
        ),
        DetailBarisNilai(
          ikon: CupertinoIcons.location_solid,
          label: 'Ruang Kelas',
          nilai: mk.ruang,
        ),
        DetailBarisNilai(
          ikon: CupertinoIcons.person_fill,
          label: 'Dosen Pengampu',
          nilai: mk.dosen,
        ),
        DetailBarisNilai(
          ikon: CupertinoIcons.group_solid,
          label: 'Kuota Kelas',
          nilai: '${mk.terisi} / ${mk.kuota} mahasiswa',
        ),
      ],
      catatan:
          'Perubahan daftar mata kuliah dilakukan melalui tab KRS selama status masih Draft.',
    );
  }
}