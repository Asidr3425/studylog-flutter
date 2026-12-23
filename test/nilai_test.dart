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
}