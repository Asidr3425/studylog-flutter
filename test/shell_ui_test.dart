import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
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

    // Judul muncul dua kali: pada bilah atas dan pada kartu hero modul.
    expect(find.text('Jadwal & Kalender'), findsWidgets);
    expect(find.text('Penanggung jawab: Hanif'), findsOneWidget);
  });

  testWidgets('aksi Lapor di beranda membuka Laporan Fasilitas',
      (tester) async {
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

  testWidgets('tab Setting menampilkan kontrol kaca pengaturan',
      (tester) async {
    await tester.pumpWidget(aplikasiUji());
    await lewatiFrame(tester);

    await tester.tap(find.text('Setting').last);
    await lewatiFrame(tester);

    expect(find.text('Mode Tampilan'), findsOneWidget);
    expect(find.text('Bersihkan cache'), findsOneWidget);
    expect(find.text('Sistem'), findsWidgets);
    expect(find.text('Gelap'), findsWidgets);
  });
}