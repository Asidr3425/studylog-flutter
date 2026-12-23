import 'package:flutter_test/flutter_test.dart';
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
}