import 'package:flutter_test/flutter_test.dart';
import 'package:studylog_flutter/data/siam_dummy_data.dart';
import 'package:studylog_flutter/ui/layar/nilai/nilai_aturan.dart';

void main() {
  group('BR-NIL-01 & status kelulusan — pemetaan nilai huruf', () {
    test('memetakan seluruh nilai huruf sesuai tabel AturanAkademik', () {
      expect(NilaiAturan.bobotDariHuruf('A'), 4.00);
      expect(NilaiAturan.bobotDariHuruf('A-'), 3.75);
      expect(NilaiAturan.bobotDariHuruf('B+'), 3.50);
      expect(NilaiAturan.bobotDariHuruf('B'), 3.00);
      expect(NilaiAturan.bobotDariHuruf('B-'), 2.75);
      expect(NilaiAturan.bobotDariHuruf('C+'), 2.50);
      expect(NilaiAturan.bobotDariHuruf('C'), 2.00);
      expect(NilaiAturan.bobotDariHuruf('D'), 1.00);
      expect(NilaiAturan.bobotDariHuruf('E'), 0.00);
    });

    test(
      'menormalisasi spasi dan huruf kecil, serta mengembalikan 0.0 jika tidak dikenal',
      () {
        expect(NilaiAturan.normalisasiHuruf('  a- '), 'A-');
        expect(NilaiAturan.bobotDariHuruf(' b+ '), 3.50);
        expect(NilaiAturan.bobotDariHuruf(''), 0.00);
        expect(NilaiAturan.bobotDariHuruf('Z'), 0.00);
      },
    );

    test(
      'menentukan status lulus (BR-NIL-04) dan sorotan di bawah ambang (F-KHS-05)',
      () {
        expect(NilaiAturan.apakahLulus('C'), isTrue);
        expect(NilaiAturan.apakahLulus('D'), isTrue);
        expect(NilaiAturan.apakahLulus('E'), isFalse);
        expect(NilaiAturan.apakahLulus('X'), isFalse);

        expect(NilaiAturan.apakahDiBawahAmbang('C'), isFalse);
        expect(NilaiAturan.apakahDiBawahAmbang('D'), isTrue);
        expect(NilaiAturan.apakahDiBawahAmbang('E'), isTrue);
        expect(NilaiAturan.apakahDiBawahAmbang(''), isTrue);
      },
    );
  });
  group('BR-NIL-02 — perhitungan IPS, IPK, pembulatan akhir, dan SKS nol', () {
    test('menghitung IPS tiap semester dan IPK sesuai data SIAM', () {
      final khs1 = NilaiAturan.hitungKhsSemester(SiamDummyData.riwayatNilai, 1);
      final khs2 = NilaiAturan.hitungKhsSemester(SiamDummyData.riwayatNilai, 2);
      final khs3 = NilaiAturan.hitungKhsSemester(SiamDummyData.riwayatNilai, 3);
      final khs4 = NilaiAturan.hitungKhsSemester(SiamDummyData.riwayatNilai, 4);

      // Semester 1 bernilai eksak 39,25 / 10 = 3,925 -> dibulatkan akhir ke 3,93.
      expect(khs1.ips, 3.93);
      expect(khs1.sksSemester, 10);
      expect(khs1.sksLulusSemester, 10);
      expect(khs1.ipkSampaiSemester, 3.93);

      expect(khs2.ips, 3.78);
      expect(khs2.ipkSampaiSemester, 3.85);

      expect(khs3.ips, 3.93);
      expect(khs3.ipkSampaiSemester, 3.88);

      expect(khs4.ips, 3.85);
      expect(khs4.ipkSampaiSemester, SiamDummyData.ipk);
      expect(NilaiAturan.hitungIpk(SiamDummyData.riwayatNilai), 3.87);
    });

    test('membulatkan dua desimal di langkah akhir pada pecahan berulang', () {
      const daftar = <NilaiMataKuliah>[
        NilaiMataKuliah(
          semester: 1,
          kode: 'MK01',
          nama: 'Uji Satu',
          sks: 3,
          huruf: 'A-',
          bobot: 3.75,
        ),
        NilaiMataKuliah(
          semester: 1,
          kode: 'MK02',
          nama: 'Uji Dua',
          sks: 3,
          huruf: 'B+',
          bobot: 3.50,
        ),
        NilaiMataKuliah(
          semester: 1,
          kode: 'MK03',
          nama: 'Uji Tiga',
          sks: 3,
          huruf: 'B',
          bobot: 3.00,
        ),
      ];

      // Total mutu = 30,75; total SKS = 9 -> 3,4166... dibulatkan menjadi 3,42.
      expect(NilaiAturan.hitungIps(daftar), 3.42);
      expect(NilaiAturan.hitungIpk(daftar), 3.42);
    });

    test(
      'mengembalikan 0.0 tanpa NaN pada daftar kosong, SKS nol, dan semester tidak ada',
      () {
        expect(NilaiAturan.hitungIps(const <NilaiMataKuliah>[]), 0.0);
        expect(NilaiAturan.hitungIpk(const <NilaiMataKuliah>[]), 0.0);

        const sksNol = <NilaiMataKuliah>[
          NilaiMataKuliah(
            semester: 1,
            kode: 'MK00',
            nama: 'Mata Kuliah Tanpa SKS',
            sks: 0,
            huruf: 'A',
            bobot: 4.00,
          ),
        ];
        expect(NilaiAturan.hitungIps(sksNol), 0.0);
        expect(NilaiAturan.hitungIpk(sksNol), 0.0);

        final khsKosong = NilaiAturan.hitungKhsSemester(
          SiamDummyData.riwayatNilai,
          99,
        );
        expect(khsKosong.daftarNilai, isEmpty);
        expect(khsKosong.sksSemester, 0);
        expect(khsKosong.ips, 0.0);
      },
    );

    test('mengembalikan daftar semester unik terurut naik', () {
      expect(
        NilaiAturan.daftarSemesterTersedia(SiamDummyData.riwayatNilai),
        const [1, 2, 3, 4],
      );
    });
  });
  group('BR-NIL-03, BR-NIL-04, filter, dan format rekap nilai', () {
    test(
      'mengganti nilai lama saat mengulang (BR-NIL-03) dan mengecualikan E dari SKS lulus (BR-NIL-04)',
      () {
        const sampel = <NilaiMataKuliah>[
          NilaiMataKuliah(
            semester: 1,
            kode: 'IF101',
            nama: 'Algoritma',
            sks: 3,
            huruf: 'E',
            bobot: 0.00,
          ),
          NilaiMataKuliah(
            semester: 1,
            kode: 'IF102',
            nama: 'Basis Data',
            sks: 3,
            huruf: 'B',
            bobot: 3.00,
          ),
          NilaiMataKuliah(
            semester: 2,
            kode: 'if101',
            nama: 'Algoritma',
            sks: 3,
            huruf: 'A',
            bobot: 4.00,
          ),
        ];

        final rekap = NilaiAturan.hitungRekapKumulatif(sampel);
        // Nilai efektif: IF102 (3 SKS, B=3.00) + if101 Sem 2 (3 SKS, A=4.00)
        // Total mutu = 21,00; total SKS = 6 -> IPK = 3,50.
        expect(rekap.ipk, 3.50);
        expect(NilaiAturan.hitungIpk(sampel), 3.50);
        expect(rekap.sksDitempuhTerhitung, 6);
        expect(rekap.sksLulusTerhitung, 6);

        // Ketiga entri tetap tersimpan di riwayat; hanya IF101 semester 1 yang tertimpa.
        expect(rekap.semuaRiwayat, hasLength(3));
        expect(rekap.semuaRiwayat[0].tertimpaMengulang, isTrue);
        expect(rekap.semuaRiwayat[1].tertimpaMengulang, isFalse);
        expect(rekap.semuaRiwayat[2].tertimpaMengulang, isFalse);

        // Distribusi huruf hanya menghitung nilai efektif (1 A, 1 B, 0 E).
        expect(rekap.distribusiHuruf, const {
          'A': 1,
          'B': 1,
          'C': 0,
          'D': 0,
          'E': 0,
        });

        // KHS semester 1 tetap menghitung E sebagai SKS ditempuh, bukan SKS lulus.
        final khs1 = NilaiAturan.hitungKhsSemester(sampel, 1);
        expect(khs1.sksSemester, 6);
        expect(khs1.sksLulusSemester, 3);
        expect(khs1.ips, 1.50);
      },
    );

    test(
      'menghitung progres SKS resmi terhadap 144 SKS dan membatasi rasio di 0..1',
      () {
        final rekapResmi = NilaiAturan.hitungRekapKumulatif(
          SiamDummyData.riwayatNilai,
          sksDitempuhResmi: SiamDummyData.sksDitempuh,
        );
        expect(rekapResmi.sksDitempuhTerhitung, 40);
        expect(rekapResmi.sksLulusTerhitung, 40);
        expect(rekapResmi.sksProgresTampil, 92);
        expect(rekapResmi.targetSksLulus, 144);
        expect(rekapResmi.rasioProgresSks, closeTo(92 / 144, 0.0001));

        final rekapLebih = NilaiAturan.hitungRekapKumulatif(
          SiamDummyData.riwayatNilai,
          sksDitempuhResmi: 160,
        );
        expect(rekapLebih.rasioProgresSks, 1.0);

        final rekapTargetNol = NilaiAturan.hitungRekapKumulatif(
          SiamDummyData.riwayatNilai,
          targetSksLulus: 0,
        );
        expect(rekapTargetNol.rasioProgresSks, 0.0);
      },
    );

    test(
      'menyaring berdasarkan semester/kelulusan dan mengurutkan daftar nilai (F-NIL-02, F-NIL-03)',
      () {
        const sampel = <NilaiMataKuliah>[
          NilaiMataKuliah(
            semester: 1,
            kode: 'IF101',
            nama: 'Kalkulus',
            sks: 4,
            huruf: 'E',
            bobot: 0.00,
          ),
          NilaiMataKuliah(
            semester: 2,
            kode: 'IF201',
            nama: 'Algoritma',
            sks: 3,
            huruf: 'A',
            bobot: 4.00,
          ),
          NilaiMataKuliah(
            semester: 2,
            kode: 'IF202',
            nama: 'Basis Data',
            sks: 2,
            huruf: 'B',
            bobot: 3.00,
          ),
        ];

        final riwayat = NilaiAturan.hitungRekapKumulatif(sampel).semuaRiwayat;

        final tidakLulus = NilaiAturan.saringDanUrutkan(
          riwayat,
          filter: FilterKelulusan.tidakLulus,
        );
        expect(tidakLulus.map((e) => e.sumber.kode), const ['IF101']);

        final sem2Lulus = NilaiAturan.saringDanUrutkan(
          riwayat,
          semester: 2,
          filter: FilterKelulusan.lulus,
          urutan: UrutanNilai.namaMk,
        );
        expect(sem2Lulus.map((e) => e.sumber.kode), const ['IF201', 'IF202']);

        final urutNilai = NilaiAturan.saringDanUrutkan(
          riwayat,
          urutan: UrutanNilai.nilaiTertinggi,
        );
        expect(urutNilai.map((e) => e.sumber.kode), const [
          'IF201',
          'IF202',
          'IF101',
        ]);

        final urutSks = NilaiAturan.saringDanUrutkan(
          riwayat,
          urutan: UrutanNilai.sksTerbesar,
        );
        expect(urutSks.map((e) => e.sumber.kode), const [
          'IF101',
          'IF201',
          'IF202',
        ]);
      },
    );

    test('memformat angka desimal dengan koma sesuai NF-LOC-02', () {
      expect(NilaiAturan.formatDesimalId(3.87), '3,87');
      expect(NilaiAturan.formatDesimalId(4.0), '4,00');
      expect(NilaiAturan.formatDesimalId(3.5, desimal: 1), '3,5');
    });
  });
}