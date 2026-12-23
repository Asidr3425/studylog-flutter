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
}