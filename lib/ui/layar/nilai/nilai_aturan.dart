import 'package:studylog_flutter/core/aturan_akademik.dart';
import 'package:studylog_flutter/data/siam_dummy_data.dart';

/// Filter kelulusan untuk layar Rekap Nilai (F-NIL-02).
enum FilterKelulusan {
  semua('Semua'),
  lulus('Lulus'),
  tidakLulus('Tidak Lulus');

  final String label;
  const FilterKelulusan(this.label);
}

/// Pilihan urutan daftar mata kuliah pada Rekap Nilai (F-NIL-03).
enum UrutanNilai {
  semesterTerbaru('Semester Terbaru'),
  namaMk('Nama MK (A-Z)'),
  nilaiTertinggi('Nilai Tertinggi'),
  sksTerbesar('SKS Terbesar');

  final String label;
  const UrutanNilai(this.label);
}

/// Satu entri nilai yang sudah dinormalisasi terhadap BR-NIL-01, BR-NIL-03,
/// dan BR-NIL-04 sehingga layar tidak perlu mengulang logika aturan nilai.
class EntriNilaiTerhitung {
  final NilaiMataKuliah sumber;
  final String hurufNormal;
  final double bobotEfektif;
  final bool lulus;
  final bool diBawahAmbang;
  final bool tertimpaMengulang;

  const EntriNilaiTerhitung({
    required this.sumber,
    required this.hurufNormal,
    required this.bobotEfektif,
    required this.lulus,
    required this.diBawahAmbang,
    required this.tertimpaMengulang,
  });
}

/// Ringkasan KHS satu semester (F-KHS-01 s.d. F-KHS-05).
class RingkasanKhs {
  final int semester;
  final List<EntriNilaiTerhitung> daftarNilai;
  final int sksSemester;
  final int sksLulusSemester;
  final double ips;
  final double ipkSampaiSemester;

  const RingkasanKhs({
    required this.semester,
    required this.daftarNilai,
    required this.sksSemester,
    required this.sksLulusSemester,
    required this.ips,
    required this.ipkSampaiSemester,
  });
}

/// Ringkasan transkrip kumulatif lintas semester (F-NIL-01 s.d. F-NIL-04).
class RekapNilai {
  final double ipk;
  final int sksDitempuhTerhitung;
  final int sksLulusTerhitung;
  final int sksProgresTampil;
  final int targetSksLulus;
  final double rasioProgresSks;
  final List<int> daftarSemester;
  final List<RingkasanKhs> trenPerSemester;
  final Map<String, int> distribusiHuruf;
  final List<EntriNilaiTerhitung> semuaRiwayat;

  const RekapNilai({
    required this.ipk,
    required this.sksDitempuhTerhitung,
    required this.sksLulusTerhitung,
    required this.sksProgresTampil,
    required this.targetSksLulus,
    required this.rasioProgresSks,
    required this.daftarSemester,
    required this.trenPerSemester,
    required this.distribusiHuruf,
    required this.semuaRiwayat,
  });
}

/// Aturan perhitungan KHS dan Rekap Nilai (BR-NIL-01 s.d. BR-NIL-04).
///
/// Seluruh perhitungan memakai tabel bobot tunggal di [AturanAkademik] agar
/// konsisten dengan data aplikasi. Catatan OD-02: bobot B+ (3,50) dan C+ (2,50)
/// di [AturanAkademik] berbeda dari draf awal Bab 3 (3,25 dan 2,25).
class NilaiAturan {
  NilaiAturan._();

  /// Menormalisasi nilai huruf agar spasi dan kapitalisasi tidak memicu selisih.
  static String normalisasiHuruf(String huruf) => huruf.trim().toUpperCase();

  /// Pemetaan nilai huruf ke bobot angka (BR-NIL-01).
  /// Masukan yang tidak dikenal dikembalikan sebagai 0.0 tanpa melempar galat.
  static double bobotDariHuruf(String huruf) =>
      AturanAkademik.bobotDariHuruf(normalisasiHuruf(huruf));

  /// Nilai E (atau huruf tidak dikenal) tidak dihitung sebagai SKS lulus (BR-NIL-04).
  static bool apakahLulus(String huruf) {
    final normal = normalisasiHuruf(huruf);
    return normal != 'E' && AturanAkademik.bobotNilai.containsKey(normal);
  }

  /// Penanda sorotan mata kuliah di bawah ambang pada layar KHS (F-KHS-05).
  static bool apakahDiBawahAmbang(String huruf) {
    final normal = normalisasiHuruf(huruf);
    return normal == 'D' || !apakahLulus(normal);
  }
  /// Menghitung IPS satu semester dengan pembulatan 2 desimal di akhir (BR-NIL-02).
  /// Mengembalikan 0.0 jika daftar kosong atau total SKS bernilai 0.
  static double hitungIps(Iterable<NilaiMataKuliah> daftarSemester) {
    return _hitungRataTertimbang(daftarSemester);
  }

  /// Menghitung IPK kumulatif lintas semester (BR-NIL-02 dan BR-NIL-03).
  /// Jika kode mata kuliah muncul lebih dari sekali, hanya nilai semester terbaru
  /// yang masuk ke perhitungan IPK.
  static double hitungIpk(List<NilaiMataKuliah> semuaNilai) {
    final riwayat = _tandaiRiwayat(semuaNilai);
    final efektif = riwayat
        .where((entri) => !entri.tertimpaMengulang)
        .map((entri) => entri.sumber);
    return _hitungRataTertimbang(efektif);
  }

  /// Daftar nomor semester unik yang tersedia, terurut naik.
  static List<int> daftarSemesterTersedia(Iterable<NilaiMataKuliah> semuaNilai) {
    final himpunan = <int>{for (final item in semuaNilai) item.semester};
    final hasil = himpunan.toList()..sort();
    return List<int>.unmodifiable(hasil);
  }

  /// Menghitung ringkasan KHS satu semester beserta IPK sampai semester tersebut
  /// (F-KHS-01 s.d. F-KHS-05). Semester tanpa data mengembalikan ringkasan kosong
  /// dengan IPS 0.0.
  static RingkasanKhs hitungKhsSemester(
    List<NilaiMataKuliah> semuaNilai,
    int semester,
  ) {
    final semuaRiwayat = _tandaiRiwayat(semuaNilai);
    final daftarSemester = semuaRiwayat
        .where((entri) => entri.sumber.semester == semester)
        .toList(growable: false);

    var sksSemester = 0;
    var sksLulusSemester = 0;
    for (final entri in daftarSemester) {
      if (entri.sumber.sks <= 0) continue;
      sksSemester += entri.sumber.sks;
      if (entri.lulus) {
        sksLulusSemester += entri.sumber.sks;
      }
    }

    final nilaiSampaiSemester = semuaNilai
        .where((item) => item.semester <= semester)
        .toList(growable: false);

    return RingkasanKhs(
      semester: semester,
      daftarNilai: List<EntriNilaiTerhitung>.unmodifiable(daftarSemester),
      sksSemester: sksSemester,
      sksLulusSemester: sksLulusSemester,
      ips: hitungIps(daftarSemester.map((e) => e.sumber)),
      ipkSampaiSemester: hitungIpk(nilaiSampaiSemester),
    );
  }

  /// Menghitung rata-rata tertimbang dengan pembulatan 2 desimal di langkah akhir
  /// menggunakan skala bilangan bulat ratusan agar terhindar dari selisih biner.
  static double _hitungRataTertimbang(Iterable<NilaiMataKuliah> daftar) {
    var totalMutuPersen = 0;
    var totalSks = 0;
    for (final item in daftar) {
      if (item.sks <= 0) continue;
      final bobotPersen = (bobotDariHuruf(item.huruf) * 100).round();
      totalMutuPersen += bobotPersen * item.sks;
      totalSks += item.sks;
    }
    if (totalSks == 0) return 0.0;
    return (totalMutuPersen / totalSks).round() / 100;
  }

  /// Menandai seluruh riwayat nilai termasuk mata kuliah mengulang (BR-NIL-03).
  static List<EntriNilaiTerhitung> _tandaiRiwayat(
    List<NilaiMataKuliah> semuaNilai,
  ) {
    final indeksAktifPerKode = <String, int>{};
    for (var i = 0; i < semuaNilai.length; i++) {
      final kode = semuaNilai[i].kode.trim().toUpperCase();
      final indeksLama = indeksAktifPerKode[kode];
      if (indeksLama == null ||
          semuaNilai[i].semester >= semuaNilai[indeksLama].semester) {
        indeksAktifPerKode[kode] = i;
      }
    }

    return List<EntriNilaiTerhitung>.generate(semuaNilai.length, (i) {
      final item = semuaNilai[i];
      final kode = item.kode.trim().toUpperCase();
      final hurufNormal = normalisasiHuruf(item.huruf);
      return EntriNilaiTerhitung(
        sumber: item,
        hurufNormal: hurufNormal,
        bobotEfektif: bobotDariHuruf(hurufNormal),
        lulus: apakahLulus(hurufNormal),
        diBawahAmbang: apakahDiBawahAmbang(hurufNormal),
        tertimpaMengulang: indeksAktifPerKode[kode] != i,
      );
    }, growable: false);
  }
  /// Menyusun rekap kumulatif lintas semester (F-NIL-01 s.d. F-NIL-04).
  /// Jika [sksDitempuhResmi] dipasok, angka tersebut dipakai untuk progres SKS.
  static RekapNilai hitungRekapKumulatif(
    List<NilaiMataKuliah> semuaNilai, {
    int? sksDitempuhResmi,
    int targetSksLulus = AturanAkademik.targetSksLulus,
  }) {
    final semuaRiwayat = _tandaiRiwayat(semuaNilai);
    final efektif = semuaRiwayat.where((e) => !e.tertimpaMengulang).toList();
    var sksDitempuh = 0;
    var sksLulus = 0;
    final distribusi = <String, int>{'A': 0, 'B': 0, 'C': 0, 'D': 0, 'E': 0};
    for (final entri in efektif) {
      if (entri.sumber.sks > 0) {
        sksDitempuh += entri.sumber.sks;
        if (entri.lulus) sksLulus += entri.sumber.sks;
      }
      final k = entri.hurufNormal.isEmpty ? '' : entri.hurufNormal[0];
      if (distribusi.containsKey(k)) distribusi[k] = distribusi[k]! + 1;
    }

    final daftarSemester = daftarSemesterTersedia(semuaNilai);
    final tren = [
      for (final s in daftarSemester) hitungKhsSemester(semuaNilai, s),
    ];
    final sksTampil = sksDitempuhResmi ?? sksLulus;
    final rasio = targetSksLulus <= 0
        ? 0.0
        : (sksTampil / targetSksLulus).clamp(0.0, 1.0);

    return RekapNilai(
      ipk: _hitungRataTertimbang(efektif.map((e) => e.sumber)),
      sksDitempuhTerhitung: sksDitempuh,
      sksLulusTerhitung: sksLulus,
      sksProgresTampil: sksTampil,
      targetSksLulus: targetSksLulus,
      rasioProgresSks: rasio,
      daftarSemester: daftarSemester,
      trenPerSemester: List<RingkasanKhs>.unmodifiable(tren),
      distribusiHuruf: Map<String, int>.unmodifiable(distribusi),
      semuaRiwayat: List<EntriNilaiTerhitung>.unmodifiable(semuaRiwayat),
    );
  }

  /// Menyaring dan mengurutkan daftar nilai pada layar Rekap (F-NIL-02, F-NIL-03).
  static List<EntriNilaiTerhitung> saringDanUrutkan(
    List<EntriNilaiTerhitung> daftar, {
    int? semester,
    FilterKelulusan filter = FilterKelulusan.semua,
    UrutanNilai urutan = UrutanNilai.semesterTerbaru,
  }) {
    final hasil = daftar.where((entri) {
      if (semester != null && entri.sumber.semester != semester) return false;
      return switch (filter) {
        FilterKelulusan.semua => true,
        FilterKelulusan.lulus => entri.lulus,
        FilterKelulusan.tidakLulus => !entri.lulus,
      };
    }).toList();

    hasil.sort((a, b) {
      final cmpNama = a.sumber.nama.toLowerCase().compareTo(
        b.sumber.nama.toLowerCase(),
      );
      return switch (urutan) {
        UrutanNilai.semesterTerbaru => b.sumber.semester != a.sumber.semester
            ? b.sumber.semester.compareTo(a.sumber.semester)
            : a.sumber.kode.compareTo(b.sumber.kode),
        UrutanNilai.namaMk => cmpNama,
        UrutanNilai.nilaiTertinggi => b.bobotEfektif != a.bobotEfektif
            ? b.bobotEfektif.compareTo(a.bobotEfektif)
            : cmpNama,
        UrutanNilai.sksTerbesar => b.sumber.sks != a.sumber.sks
            ? b.sumber.sks.compareTo(a.sumber.sks)
            : cmpNama,
      };
    });
    return List<EntriNilaiTerhitung>.unmodifiable(hasil);
  }

  /// Memformat angka desimal dengan koma sesuai NF-LOC-02 (contoh: `3,87`).
  static String formatDesimalId(double nilai, {int desimal = 2}) =>
      nilai.toStringAsFixed(desimal).replaceAll('.', ',');
}