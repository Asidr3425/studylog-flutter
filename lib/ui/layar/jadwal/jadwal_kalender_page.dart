import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:provider/provider.dart';
import 'package:studylog_flutter/core/tema_siam.dart';
import 'package:studylog_flutter/data/siam_dummy_data.dart';
import 'package:studylog_flutter/ui/komponen/komponen_siam.dart';
import 'package:studylog_flutter/ui/layar/akademik/krs/krs_view_model.dart';

/// Modul milik Hanif (10%): Jadwal Kuliah, Jadwal Ujian, dan Kalender Akademik.
class JadwalKalenderPage extends StatefulWidget {
  const JadwalKalenderPage({super.key});

  @override
  State<JadwalKalenderPage> createState() => _JadwalKalenderPageState();
}

class _JadwalKalenderPageState extends State<JadwalKalenderPage> {
  static const List<String> _urutanHari = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
  ];

  static const List<String> _opsiFilterUjian = ['Semua', 'UTS', 'UAS'];
  static const List<String> _opsiFilterKalender = [
    'Semua',
    'KRS',
    'Ujian',
    'Libur',
    'Akademik',
  ];

  int _tabAktif = 0;
  String _filterUjian = 'Semua';
  String _filterKalender = 'Semua';

  KrsViewModel? _bacaKrsViewModel(BuildContext context) {
    try {
      return context.watch<KrsViewModel>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  Map<String, List<MataKuliahTawaran>> _kelompokkanPerHari(
    List<MataKuliahTawaran> daftarMk,
  ) {
    final peta = <String, List<MataKuliahTawaran>>{
      for (final hari in _urutanHari) hari: <MataKuliahTawaran>[],
    };

    for (final mk in daftarMk) {
      peta.putIfAbsent(mk.hari, () => <MataKuliahTawaran>[]).add(mk);
    }

    for (final daftarHari in peta.values) {
      daftarHari.sort((a, b) => a.menitMulai.compareTo(b.menitMulai));
    }

    return peta;
  }

  @override
  Widget build(BuildContext context) {
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final teks = Theme.of(context).textTheme;
    final krsVm = _bacaKrsViewModel(context);
    final daftarKuliah = krsVm?.dipilih ?? SiamDummyData.penawaranKrs;
    final jadwalPerHari = _kelompokkanPerHari(daftarKuliah);

    final daftarUjian = _filterUjian == 'Semua'
        ? SiamDummyData.jadwalUjian
        : SiamDummyData.jadwalUjian
              .where((u) => u.jenis.toUpperCase() == _filterUjian)
              .toList();

    final daftarAgenda = _filterKalender == 'Semua'
        ? SiamDummyData.kalenderAkademik
        : SiamDummyData.kalenderAkademik
              .where((a) => a.kategori == _filterKalender)
              .toList();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: bilahKacaSiam(context, judul: 'Jadwal & Kalender'),
      body: LatarSiam(
        child: ListView(
          padding: TemaSiam.paddingIsi(context),
          children: [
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
                GlassSegment(label: 'Jadwal Kuliah'),
                GlassSegment(label: 'Jadwal Ujian'),
                GlassSegment(label: 'Kalender'),
              ],
              selectedIndex: _tabAktif,
              onSegmentSelected: (index) => setState(() => _tabAktif = index),
            ),
            const SizedBox(height: 16),
            // Maksimal 1 KartuKacaSiam per layar sebagai kartu ringkasan/hero.
            _buildKartuRingkasan(
              context,
              krsVm: krsVm,
              daftarKuliah: daftarKuliah,
              jadwalPerHari: jadwalPerHari,
            ),
            const SizedBox(height: 18),
            if (_tabAktif == 0)
              ..._buildTabJadwalKuliah(
                context,
                daftarKuliah: daftarKuliah,
                jadwalPerHari: jadwalPerHari,
              )
            else if (_tabAktif == 1)
              ..._buildTabJadwalUjian(context, daftarUjian: daftarUjian)
            else
              ..._buildTabKalender(context, daftarAgenda: daftarAgenda),
          ],
        ),
      ),
    );
  }

  Widget _buildKartuRingkasan(
    BuildContext context, {
    required KrsViewModel? krsVm,
    required List<MataKuliahTawaran> daftarKuliah,
    required Map<String, List<MataKuliahTawaran>> jadwalPerHari,
  }) {
    final teks = Theme.of(context).textTheme;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final warnaSubjudul = gelap ? const Color(0xFF93C5FD) : TemaSiam.marinerTua;

    if (_tabAktif == 0) {
      final totalSks = daftarKuliah.fold<int>(0, (s, mk) => s + mk.sks);
      final hariAktif = jadwalPerHari.values.where((l) => l.isNotEmpty).length;
      final labelStatus = krsVm != null
          ? 'Semester ${SiamDummyData.mahasiswa.semesterAktif} · ${krsVm.status.label}'
          : SiamDummyData.mahasiswa.statusAktif;

      return KartuKacaSiam(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              labelStatus,
              style: teks.labelMedium?.copyWith(
                color: warnaSubjudul,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _StatRingkas(
                  label: 'Mata Kuliah',
                  nilai: '${daftarKuliah.length} MK',
                ),
                _StatRingkas(label: 'Total SKS', nilai: '$totalSks SKS'),
                _StatRingkas(label: 'Hari Kuliah', nilai: '$hariAktif Hari'),
              ],
            ),
          ],
        ),
      );
    }

    if (_tabAktif == 1) {
      final totalUts = SiamDummyData.jadwalUjian
          .where((u) => u.jenis.toUpperCase() == 'UTS')
          .length;
      final totalUas = SiamDummyData.jadwalUjian
          .where((u) => u.jenis.toUpperCase() == 'UAS')
          .length;

      return KartuKacaSiam(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Periode Ujian · Semester ${SiamDummyData.mahasiswa.semesterAktif}',
              style: teks.labelMedium?.copyWith(
                color: warnaSubjudul,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _StatRingkas(
                  label: 'Total Ujian',
                  nilai: '${SiamDummyData.jadwalUjian.length} Jadwal',
                ),
                _StatRingkas(label: 'UTS', nilai: '$totalUts MK'),
                _StatRingkas(label: 'UAS', nilai: '$totalUas MK'),
              ],
            ),
          ],
        ),
      );
    }

    final totalUjianKrs = SiamDummyData.kalenderAkademik
        .where((a) => a.kategori == 'KRS' || a.kategori == 'Ujian')
        .length;
    final totalLibur = SiamDummyData.kalenderAkademik
        .where((a) => a.kategori == 'Libur')
        .length;

    return KartuKacaSiam(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Kalender Akademik · ${SiamDummyData.mahasiswa.statusAktif}',
            style: teks.labelMedium?.copyWith(
              color: warnaSubjudul,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _StatRingkas(
                label: 'Total Agenda',
                nilai: '${SiamDummyData.kalenderAkademik.length} Item',
              ),
              _StatRingkas(
                label: 'KRS & Ujian',
                nilai: '$totalUjianKrs Agenda',
              ),
              _StatRingkas(label: 'Libur', nilai: '$totalLibur Hari'),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _buildTabJadwalKuliah(
    BuildContext context, {
    required List<MataKuliahTawaran> daftarKuliah,
    required Map<String, List<MataKuliahTawaran>> jadwalPerHari,
  }) {
    final teks = Theme.of(context).textTheme;
    final gelap = Theme.of(context).brightness == Brightness.dark;

    if (daftarKuliah.isEmpty) {
      return [
        const _KartuKosong(
          ikon: CupertinoIcons.calendar_badge_minus,
          judul: 'Belum Ada Jadwal Kuliah',
          pesan:
              'Belum ada mata kuliah yang dipilih pada KRS. Tambahkan mata kuliah di menu Entri KRS untuk melihat jadwal mingguan.',
        ),
      ];
    }

    final widgets = <Widget>[];
    for (final entri in jadwalPerHari.entries) {
      final hari = entri.key;
      final daftarHari = entri.value;

      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              Text(
                hari,
                style: teks.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(width: 8),
              _BadgeTeks(
                label: daftarHari.isEmpty
                    ? 'Tidak ada kelas'
                    : '${daftarHari.length} Kelas',
                warnaLatar: daftarHari.isEmpty
                    ? (gelap
                          ? Colors.white.withValues(alpha: 0.08)
                          : TemaSiam.tinta.withValues(alpha: 0.06))
                    : TemaSiam.mariner.withValues(alpha: gelap ? 0.25 : 0.12),
                warnaTeks: daftarHari.isEmpty
                    ? (gelap
                          ? Colors.white.withValues(alpha: 0.65)
                          : TemaSiam.tinta.withValues(alpha: 0.60))
                    : (gelap ? const Color(0xFF93C5FD) : TemaSiam.marinerTua),
              ),
            ],
          ),
        ),
      );

      if (daftarHari.isEmpty) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              'Tidak ada jadwal kuliah pada hari $hari.',
              style: teks.bodySmall?.copyWith(
                color: gelap
                    ? Colors.white.withValues(alpha: 0.55)
                    : TemaSiam.tinta.withValues(alpha: 0.55),
              ),
            ),
          ),
        );
        continue;
      }

      for (final mk in daftarHari) {
        widgets.add(_buildKartuKuliah(context, mk));
        widgets.add(const SizedBox(height: TemaSiam.antarKartu));
      }
      widgets.add(const SizedBox(height: 6));
    }

    return widgets;
  }

  Widget _buildKartuKuliah(BuildContext context, MataKuliahTawaran mk) {
    final teks = Theme.of(context).textTheme;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final warnaAksen = gelap ? const Color(0xFF93C5FD) : TemaSiam.marinerTua;

    return KartuDaftarSiam(
      onTap: () => _bukaDetailKuliah(context, mk),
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
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _BadgeTeks(
                      label: '${mk.kode} · ${mk.kelas}',
                      warnaLatar: TemaSiam.mariner.withValues(
                        alpha: gelap ? 0.24 : 0.12,
                      ),
                      warnaTeks: warnaAksen,
                    ),
                    const SizedBox(width: 6),
                    _BadgeTeks(
                      label: '${mk.sks} SKS',
                      warnaLatar: gelap
                          ? Colors.white.withValues(alpha: 0.10)
                          : TemaSiam.tinta.withValues(alpha: 0.06),
                      warnaTeks: gelap ? Colors.white70 : TemaSiam.tintaKartu,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  mk.nama,
                  style: teks.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                _BarisMeta(
                  ikon: CupertinoIcons.clock,
                  teks: '${mk.jam} · ${mk.ruang}',
                ),
                const SizedBox(height: 4),
                _BarisMeta(ikon: CupertinoIcons.person_fill, teks: mk.dosen),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Icon(CupertinoIcons.chevron_right, size: 16),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildTabJadwalUjian(
    BuildContext context, {
    required List<JadwalUjianItem> daftarUjian,
  }) {
    final widgets = <Widget>[
      _BarisFilterChip(
        opsi: _opsiFilterUjian,
        terpilih: _filterUjian,
        onPilih: (nilai) => setState(() => _filterUjian = nilai),
      ),
      const SizedBox(height: 14),
    ];

    if (daftarUjian.isEmpty) {
      widgets.add(
        _KartuKosong(
          ikon: CupertinoIcons.doc_text_search,
          judul: 'Belum Ada Jadwal $_filterUjian',
          pesan:
              'Jadwal $_filterUjian untuk semester aktif belum dipublikasikan.',
        ),
      );
      return widgets;
    }

    for (final ujian in daftarUjian) {
      widgets.add(_buildKartuUjian(context, ujian));
      widgets.add(const SizedBox(height: TemaSiam.antarKartu));
    }
    return widgets;
  }

  Widget _buildKartuUjian(BuildContext context, JadwalUjianItem ujian) {
    final teks = Theme.of(context).textTheme;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final isUas = ujian.jenis.toUpperCase() == 'UAS';
    final warnaBadge = isUas ? TemaSiam.merah : TemaSiam.mariner;
    final warnaTeksBadge = isUas
        ? (gelap ? const Color(0xFFFCA5A5) : TemaSiam.merah)
        : (gelap ? const Color(0xFF93C5FD) : TemaSiam.marinerTua);

    return KartuDaftarSiam(
      onTap: () => _bukaDetailUjian(context, ujian),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: warnaBadge.withValues(alpha: gelap ? 0.24 : 0.12),
              borderRadius: BorderRadius.circular(TemaSiam.radiusKecil),
            ),
            child: Icon(
              CupertinoIcons.doc_checkmark_fill,
              color: warnaTeksBadge,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _BadgeTeks(
                      label: ujian.jenis,
                      warnaLatar: warnaBadge.withValues(
                        alpha: gelap ? 0.24 : 0.12,
                      ),
                      warnaTeks: warnaTeksBadge,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      ujian.kode,
                      style: teks.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: gelap
                            ? Colors.white70
                            : TemaSiam.tinta.withValues(alpha: 0.72),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  ujian.nama,
                  style: teks.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                _BarisMeta(
                  ikon: CupertinoIcons.calendar,
                  teks: '${ujian.tanggal} · ${ujian.jam}',
                ),
                const SizedBox(height: 4),
                _BarisMeta(
                  ikon: CupertinoIcons.location_solid,
                  teks: ujian.ruang,
                ),
                const SizedBox(height: 4),
                _BarisMeta(
                  ikon: CupertinoIcons.person_badge_plus_fill,
                  teks: 'Pengawas: ${ujian.pengawas}',
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Icon(CupertinoIcons.chevron_right, size: 16),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildTabKalender(
    BuildContext context, {
    required List<AgendaKalender> daftarAgenda,
  }) {
    final widgets = <Widget>[
      _BarisFilterChip(
        opsi: _opsiFilterKalender,
        terpilih: _filterKalender,
        onPilih: (nilai) => setState(() => _filterKalender = nilai),
      ),
      const SizedBox(height: 14),
    ];

    if (daftarAgenda.isEmpty) {
      widgets.add(
        _KartuKosong(
          ikon: CupertinoIcons.calendar,
          judul: 'Belum Ada Agenda $_filterKalender',
          pesan:
              'Tidak ditemukan agenda akademik dengan kategori $_filterKalender.',
        ),
      );
      return widgets;
    }

    for (final agenda in daftarAgenda) {
      widgets.add(_buildKartuAgenda(context, agenda));
      widgets.add(const SizedBox(height: TemaSiam.antarKartu));
    }
    return widgets;
  }

  Widget _buildKartuAgenda(BuildContext context, AgendaKalender agenda) {
    final teks = Theme.of(context).textTheme;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final gaya = _gayaKategori(agenda.kategori, gelap: gelap);

    return KartuDaftarSiam(
      onTap: () => _bukaDetailAgenda(context, agenda),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: gaya.warnaLatar,
              borderRadius: BorderRadius.circular(TemaSiam.radiusKecil),
            ),
            child: Icon(gaya.ikon, color: gaya.warnaTeks, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _BadgeTeks(
                  label: agenda.kategori,
                  warnaLatar: gaya.warnaLatar,
                  warnaTeks: gaya.warnaTeks,
                ),
                const SizedBox(height: 6),
                Text(
                  agenda.judul,
                  style: teks.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                _BarisMeta(
                  ikon: CupertinoIcons.calendar_today,
                  teks: agenda.tanggal,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Icon(CupertinoIcons.chevron_right, size: 16),
          ),
        ],
      ),
    );
  }

  void _bukaDetailKuliah(BuildContext context, MataKuliahTawaran mk) {
    bukaLembarSiam<void>(
      context: context,
      builder: (sheetCtx) {
        final teks = Theme.of(sheetCtx).textTheme;
        final gelap = Theme.of(sheetCtx).brightness == Brightness.dark;
        return _KerangkaLembarDetail(
          badge: _BadgeTeks(
            label: '${mk.kode} · Kelas ${mk.kelas} · ${mk.sks} SKS',
            warnaLatar: TemaSiam.mariner.withValues(alpha: gelap ? 0.25 : 0.12),
            warnaTeks: gelap ? const Color(0xFF93C5FD) : TemaSiam.marinerTua,
          ),
          judul: mk.nama,
          subjudul: 'Detail jadwal perkuliahan semester aktif',
          barisDetail: [
            _DetailBaris(
              ikon: CupertinoIcons.calendar,
              label: 'Hari & Waktu',
              nilai: '${mk.hari}, ${mk.jam}',
            ),
            _DetailBaris(
              ikon: CupertinoIcons.location_solid,
              label: 'Ruang Kelas',
              nilai: mk.ruang,
            ),
            _DetailBaris(
              ikon: CupertinoIcons.person_fill,
              label: 'Dosen Pengampu',
              nilai: mk.dosen,
            ),
            _DetailBaris(
              ikon: CupertinoIcons.group_solid,
              label: 'Peserta Kelas',
              nilai: '${mk.terisi} / ${mk.kuota} mahasiswa',
            ),
          ],
          catatan: Text(
            'Pastikan hadir tepat waktu sesuai jadwal ruang perkuliahan yang tertera pada KRS aktif.',
            style: teks.bodySmall,
          ),
        );
      },
    );
  }

  void _bukaDetailUjian(BuildContext context, JadwalUjianItem ujian) {
    bukaLembarSiam<void>(
      context: context,
      builder: (sheetCtx) {
        final teks = Theme.of(sheetCtx).textTheme;
        final gelap = Theme.of(sheetCtx).brightness == Brightness.dark;
        final isUas = ujian.jenis.toUpperCase() == 'UAS';
        final warnaBadge = isUas ? TemaSiam.merah : TemaSiam.mariner;
        final warnaTeks = isUas
            ? (gelap ? const Color(0xFFFCA5A5) : TemaSiam.merah)
            : (gelap ? const Color(0xFF93C5FD) : TemaSiam.marinerTua);

        return _KerangkaLembarDetail(
          badge: _BadgeTeks(
            label: '${ujian.jenis} · ${ujian.kode}',
            warnaLatar: warnaBadge.withValues(alpha: gelap ? 0.24 : 0.12),
            warnaTeks: warnaTeks,
          ),
          judul: ujian.nama,
          subjudul: 'Detail jadwal pelaksanaan ujian',
          barisDetail: [
            _DetailBaris(
              ikon: CupertinoIcons.calendar,
              label: 'Tanggal Ujian',
              nilai: ujian.tanggal,
            ),
            _DetailBaris(
              ikon: CupertinoIcons.clock,
              label: 'Waktu Pelaksanaan',
              nilai: ujian.jam,
            ),
            _DetailBaris(
              ikon: CupertinoIcons.location_solid,
              label: 'Ruang Ujian',
              nilai: ujian.ruang,
            ),
            _DetailBaris(
              ikon: CupertinoIcons.person_badge_plus_fill,
              label: 'Pengawas',
              nilai: ujian.pengawas,
            ),
          ],
          catatan: Text(
            'Harap hadir minimal 15 menit sebelum ujian dimulai dengan membawa KTM dan kartu peserta ujian.',
            style: teks.bodySmall,
          ),
        );
      },
    );
  }

  void _bukaDetailAgenda(BuildContext context, AgendaKalender agenda) {
    bukaLembarSiam<void>(
      context: context,
      builder: (sheetCtx) {
        final teks = Theme.of(sheetCtx).textTheme;
        final gelap = Theme.of(sheetCtx).brightness == Brightness.dark;
        final gaya = _gayaKategori(agenda.kategori, gelap: gelap);

        return _KerangkaLembarDetail(
          badge: _BadgeTeks(
            label: agenda.kategori,
            warnaLatar: gaya.warnaLatar,
            warnaTeks: gaya.warnaTeks,
          ),
          judul: agenda.judul,
          subjudul: 'Detail agenda kalender akademik',
          barisDetail: [
            _DetailBaris(
              ikon: CupertinoIcons.calendar_today,
              label: 'Tanggal Pelaksanaan',
              nilai: agenda.tanggal,
            ),
            _DetailBaris(
              ikon: gaya.ikon,
              label: 'Kategori',
              nilai: agenda.kategori,
            ),
            _DetailBaris(
              ikon: CupertinoIcons.building_2_fill,
              label: 'Periode Akademik',
              nilai: SiamDummyData.mahasiswa.statusAktif,
            ),
          ],
          catatan: Text(
            _deskripsiKategori(agenda.kategori),
            style: teks.bodySmall,
          ),
        );
      },
    );
  }

  _GayaKategori _gayaKategori(String kategori, {required bool gelap}) {
    switch (kategori) {
      case 'KRS':
        return _GayaKategori(
          ikon: CupertinoIcons.doc_text_fill,
          warnaLatar: TemaSiam.mariner.withValues(alpha: gelap ? 0.25 : 0.12),
          warnaTeks: gelap ? const Color(0xFF93C5FD) : TemaSiam.marinerTua,
        );
      case 'Ujian':
        return _GayaKategori(
          ikon: CupertinoIcons.pencil_circle_fill,
          warnaLatar: TemaSiam.merah.withValues(alpha: gelap ? 0.25 : 0.12),
          warnaTeks: gelap ? const Color(0xFFFCA5A5) : TemaSiam.merah,
        );
      case 'Libur':
        return _GayaKategori(
          ikon: CupertinoIcons.sun_max_fill,
          warnaLatar: TemaSiam.hijau.withValues(alpha: gelap ? 0.24 : 0.16),
          warnaTeks: gelap ? TemaSiam.hijau : const Color(0xFF0F766E),
        );
      case 'Akademik':
      default:
        return _GayaKategori(
          ikon: CupertinoIcons.star_circle_fill,
          warnaLatar: TemaSiam.emas.withValues(alpha: gelap ? 0.22 : 0.20),
          warnaTeks: gelap ? TemaSiam.emas : const Color(0xFF9A6700),
        );
    }
  }

  String _deskripsiKategori(String kategori) {
    switch (kategori) {
      case 'KRS':
        return 'Pastikan konsultasi dengan dosen wali dan ajukan rencana studi sebelum batas waktu berakhir.';
      case 'Ujian':
        return 'Periksa jadwal ruang ujian secara berkala dan penuhi syarat kehadiran minimal untuk mengikuti ujian.';
      case 'Libur':
        return 'Kegiatan perkuliahan dan layanan akademik tatap muka diliburkan pada tanggal tersebut.';
      case 'Akademik':
      default:
        return 'Agenda resmi kalender akademik Universitas Mulia yang berlaku bagi seluruh mahasiswa aktif.';
    }
  }
}

class _GayaKategori {
  final IconData ikon;
  final Color warnaLatar;
  final Color warnaTeks;

  const _GayaKategori({
    required this.ikon,
    required this.warnaLatar,
    required this.warnaTeks,
  });
}

class _StatRingkas extends StatelessWidget {
  final String label;
  final String nilai;

  const _StatRingkas({required this.label, required this.nilai});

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
            style: teks.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _BadgeTeks extends StatelessWidget {
  final String label;
  final Color warnaLatar;
  final Color warnaTeks;

  const _BadgeTeks({
    required this.label,
    required this.warnaLatar,
    required this.warnaTeks,
  });

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Container(
      // Tinggi ≥ 28 dp supaya radius squircle 12 tetap di bawah setengah
      // tinggi, jadi ujungnya persegi membulat, bukan oval (NF-UI-09).
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: warnaLatar,
        borderRadius: BorderRadius.circular(BentukSiam.radiusLencana),
      ),
      child: Text(
        label,
        style: teks.labelSmall?.copyWith(
          color: warnaTeks,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _BarisMeta extends StatelessWidget {
  final IconData ikon;
  final String teks;

  const _BarisMeta({required this.ikon, required this.teks});

  @override
  Widget build(BuildContext context) {
    final temaTeks = Theme.of(context).textTheme;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final warnaIkon = gelap
        ? Colors.white.withValues(alpha: 0.68)
        : TemaSiam.tinta.withValues(alpha: 0.62);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(ikon, size: 14, color: warnaIkon),
        ),
        const SizedBox(width: 6),
        Expanded(child: Text(teks, style: temaTeks.bodySmall)),
      ],
    );
  }
}

class _BarisFilterChip extends StatelessWidget {
  final List<String> opsi;
  final String terpilih;
  final ValueChanged<String> onPilih;

  const _BarisFilterChip({
    required this.opsi,
    required this.terpilih,
    required this.onPilih,
  });

  @override
  Widget build(BuildContext context) {
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final teks = Theme.of(context).textTheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final item in opsi) ...[
            Material(
              color: terpilih == item
                  ? TemaSiam.mariner
                  : (gelap
                        ? TemaSiam.kartuSolidGelap.withValues(alpha: 0.88)
                        : TemaSiam.kartuSolidTerang.withValues(alpha: 0.88)),
              borderRadius: BorderRadius.circular(BentukSiam.radiusLencana),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onPilih(item),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      BentukSiam.radiusLencana,
                    ),
                    border: Border.all(
                      color: terpilih == item
                          ? TemaSiam.mariner
                          : (gelap
                                ? Colors.white.withValues(alpha: 0.10)
                                : Colors.white.withValues(alpha: 0.80)),
                    ),
                  ),
                  child: Text(
                    item,
                    style: teks.labelMedium?.copyWith(
                      fontWeight: terpilih == item
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: terpilih == item ? Colors.white : null,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

class _KartuKosong extends StatelessWidget {
  final IconData ikon;
  final String judul;
  final String pesan;

  const _KartuKosong({
    required this.ikon,
    required this.judul,
    required this.pesan,
  });

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return KartuDaftarSiam(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(ikon, size: 36, color: TemaSiam.mariner),
          const SizedBox(height: 12),
          Text(
            judul,
            textAlign: TextAlign.center,
            style: teks.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(pesan, textAlign: TextAlign.center, style: teks.bodySmall),
        ],
      ),
    );
  }
}

class _KerangkaLembarDetail extends StatelessWidget {
  final Widget badge;
  final String judul;
  final String subjudul;
  final List<_DetailBaris> barisDetail;
  final Widget catatan;

  const _KerangkaLembarDetail({
    required this.badge,
    required this.judul,
    required this.subjudul,
    required this.barisDetail,
    required this.catatan,
  });

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final gelap = Theme.of(context).brightness == Brightness.dark;

    return Material(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(TemaSiam.radiusHero),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            TemaSiam.tepiLayar,
            12,
            TemaSiam.tepiLayar,
            TemaSiam.tepiLayar,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: gelap
                        ? Colors.white.withValues(alpha: 0.24)
                        : TemaSiam.tinta.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(
                      BentukSiam.radiusPegangan,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Align(alignment: Alignment.centerLeft, child: badge),
              const SizedBox(height: 8),
              Text(
                judul,
                style: teks.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 2),
              Text(subjudul, style: teks.bodySmall),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: gelap
                      ? Colors.white.withValues(alpha: 0.05)
                      : TemaSiam.permukaanTerang,
                  borderRadius: BorderRadius.circular(TemaSiam.radiusSedang),
                ),
                child: Column(
                  children: [
                    for (int i = 0; i < barisDetail.length; i++) ...[
                      barisDetail[i],
                      if (i < barisDetail.length - 1) const Divider(height: 18),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              catatan,
              const SizedBox(height: 18),
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Tutup'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailBaris extends StatelessWidget {
  final IconData ikon;
  final String label;
  final String nilai;

  const _DetailBaris({
    required this.ikon,
    required this.label,
    required this.nilai,
  });

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(ikon, size: 18, color: TemaSiam.mariner),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: teks.labelSmall),
              const SizedBox(height: 2),
              Text(
                nilai,
                style: teks.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
