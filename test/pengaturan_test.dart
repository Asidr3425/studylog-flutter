import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studylog_flutter/ui/layar/pengaturan/pengaturan_view_model.dart';

void main() {
  group('PengaturanViewModel', () {
    test('mode tampilan awal mengikuti sistem', () {
      expect(PengaturanViewModel().modeTema, ThemeMode.system);
    });

    test('ubahModeTema mengganti mode dan memberi tahu pendengar', () {
      final vm = PengaturanViewModel();
      var dipanggil = 0;
      vm.addListener(() => dipanggil++);

      vm.ubahModeTema(ThemeMode.dark);
      expect(vm.modeTema, ThemeMode.dark);
      expect(dipanggil, 1);

      // Mode yang sama tidak memicu notifikasi lagi.
      vm.ubahModeTema(ThemeMode.dark);
      expect(dipanggil, 1);
    });

    test('bersihkanCache mengosongkan total cache dummy', () {
      final vm = PengaturanViewModel();
      expect(vm.totalCacheKb, greaterThan(0));
      expect(vm.cacheKosong, isFalse);

      vm.bersihkanCache();

      expect(vm.totalCacheKb, 0);
      expect(vm.cacheKosong, isTrue);
    });
  });

  group('formatUkuranCache', () {
    test('KB di bawah 1024 ditulis apa adanya', () {
      expect(formatUkuranCache(512), '512 KB');
    });

    test('1024 KB ke atas ditulis dalam MB dengan koma', () {
      expect(formatUkuranCache(18432), '18,0 MB');
      expect(formatUkuranCache(1536), '1,5 MB');
    });
  });
}
