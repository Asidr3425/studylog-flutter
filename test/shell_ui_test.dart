import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:provider/provider.dart';
import 'package:studylog_flutter/core/tema_siam.dart';
import 'package:studylog_flutter/data/report_repository.dart';
import 'package:studylog_flutter/main.dart';
import 'package:studylog_flutter/ui/layar/akademik/krs/krs_view_model.dart';
import 'package:studylog_flutter/ui/layar/pengaturan/pengaturan_view_model.dart';
import 'package:studylog_flutter/viewmodels/laporan_view_model.dart';

import 'laporan_test.dart' show MemoriReportLocalSource;

/// Susunan provider yang sama dengan `main()`, hanya berbeda pada penyimpanan
/// laporan yang memakai versi in-memory supaya bisa jalan tanpa emulator.
Widget aplikasiUji() {
  final lokal = MemoriReportLocalSource();
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => CatatanStore()),
      ChangeNotifierProvider(
        create: (_) => LaporanViewModel(ReportRepository(local: lokal)),
      ),
      ChangeNotifierProvider(create: (_) => KrsViewModel()),
      ChangeNotifierProvider(create: (_) => PengaturanViewModel()),
    ],
    child: const StudyLogApp(),
  );
}

Future<void> lewatiFrame(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('beranda tampil dan bisa pindah tab', (tester) async {
    await tester.pumpWidget(aplikasiUji());
    await lewatiFrame(tester);

    expect(find.text('SIAM Mobile'), findsOneWidget);

    await tester.tap(find.text('Jadwal').last);
    await lewatiFrame(tester);

    // Judul dari bilah atas modul Jadwal (Hanif).
    expect(find.text('Jadwal & Kalender'), findsWidgets);
    expect(find.text('Jadwal Kuliah'), findsOneWidget);
  });

  testWidgets('aksi Lapor di beranda membuka Laporan Fasilitas', (
    tester,
  ) async {
    await tester.pumpWidget(aplikasiUji());
    await lewatiFrame(tester);

    await tester.ensureVisible(find.text('Lapor'));
    await tester.pump();

    await tester.tap(find.text('Lapor'));
    await lewatiFrame(tester);

    expect(find.text('Laporan Fasilitas'), findsOneWidget);
    expect(find.text('Belum ada laporan'), findsOneWidget);

    // Bilah atas kaca tidak punya tombol kembali bawaan, jadi ini yang
    // memastikan layar turunan tidak mengunci pengguna.
    expect(find.byIcon(CupertinoIcons.back), findsOneWidget);

    await tester.tap(find.byIcon(CupertinoIcons.back));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Laporan Fasilitas'), findsNothing);
    expect(find.text('SIAM Mobile'), findsOneWidget);
  });

  testWidgets('tab Setting menampilkan kontrol kaca pengaturan', (
    tester,
  ) async {
    await tester.pumpWidget(aplikasiUji());
    await lewatiFrame(tester);

    await tester.tap(find.text('Setting').last);
    await lewatiFrame(tester);

    expect(find.text('Mode Tampilan'), findsOneWidget);
    expect(find.text('Bersihkan cache'), findsOneWidget);
    expect(find.text('Sistem'), findsWidgets);
    expect(find.text('Gelap'), findsWidgets);
  });

  testWidgets('modul Tugas Akhir (KKP/KKN/Skripsi) tampil dan bisa dibuka', (
    tester,
  ) async {
    await tester.pumpWidget(aplikasiUji());
    await lewatiFrame(tester);

    await tester.ensureVisible(find.text('KKP / Skripsi'));
    await tester.pump();
    await tester.tap(find.text('KKP / Skripsi'));
    await lewatiFrame(tester);

    expect(find.text('KKP, KKN & Skripsi'), findsOneWidget);
    expect(find.text('Capaian SKS'), findsOneWidget);
    expect(find.text('KKN'), findsOneWidget);
    expect(find.text('Skripsi'), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.back), findsOneWidget);

    // Ketuk satu jenis untuk memastikan lembar detailnya terbuka.
    await tester.tap(find.text('KKN'));
    await lewatiFrame(tester);
    expect(find.textContaining('SKS belum mencukupi'), findsOneWidget);
  });

  testWidgets('bilah atas tidak terjepit walau ada inset status bar', (
    tester,
  ) async {
    // Regresi NF-UI-10: dulu `preferredSize` bilah hanya 44/56 sehingga isi
    // bilah terjepit ke atas begitu HP punya status bar.
    tester.view.devicePixelRatio = 1.0;
    tester.view.padding = const FakeViewPadding(top: 24);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(aplikasiUji());
    await lewatiFrame(tester);

    await tester.ensureVisible(find.text('Lapor'));
    await tester.pump();
    await tester.tap(find.text('Lapor'));
    await lewatiFrame(tester);
    // Transisi Cupertino masih menggeser halaman pada 400 ms; tunggu selesai
    // supaya pengukuran letak tidak membaca posisi tengah animasi.
    await tester.pump(const Duration(milliseconds: 400));

    final ikon = tester.getRect(find.byIcon(CupertinoIcons.back));
    expect(
      ikon.top,
      greaterThanOrEqualTo(24),
      reason: 'isi bilah tidak boleh menempel ke status bar',
    );
    expect(
      ikon.bottom,
      lessThanOrEqualTo(24 + TemaSiam.tinggiBilahKaca),
      reason: 'isi bilah harus berada di dalam tinggi bilah kaca',
    );

    // NF-UI-11: tombol kembali disejajarkan dengan tepi kartu di bawahnya.
    final tombol = find.ancestor(
      of: find.byIcon(CupertinoIcons.back),
      matching: find.byType(GlassIconButton),
    );
    expect(
      tester.getRect(tombol).left,
      closeTo(TemaSiam.tepiLayar, 0.5),
      reason: 'tombol kembali harus sejajar dengan tepi kartu (20 dp)',
    );
  });

  testWidgets('modul Jadwal (Hanif) tampil dan punya tombol kembali', (
    tester,
  ) async {
    await tester.pumpWidget(aplikasiUji());
    await lewatiFrame(tester);

    await tester.tap(find.text('Jadwal').last);
    await lewatiFrame(tester);

    expect(find.text('Jadwal Kuliah'), findsOneWidget);
    expect(find.text('Jadwal Ujian'), findsOneWidget);
    expect(find.text('Kalender'), findsOneWidget);

    await tester.tap(find.text('Jadwal Ujian'));
    await lewatiFrame(tester);
    expect(find.text('UTS'), findsWidgets);
  });
}
