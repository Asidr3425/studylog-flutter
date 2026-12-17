import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:studylog_flutter/core/tema_siam.dart';
import 'package:studylog_flutter/data/report_repository.dart';
import 'package:studylog_flutter/screens/laporan/detail_laporan_page.dart';
import 'package:studylog_flutter/screens/laporan/form_laporan_page.dart';
import 'package:studylog_flutter/screens/laporan/laporan_fasilitas_page.dart';
import 'package:studylog_flutter/viewmodels/laporan_view_model.dart';

import 'laporan_test.dart' show MemoriReportLocalSource, laporanContoh;

/// Membungkus layar Campus Report dengan provider yang sama seperti `main()`,
/// tetapi memakai penyimpanan in-memory supaya bisa dijalankan tanpa emulator.
Widget bungkusLaporan(Widget layar, LaporanViewModel viewModel) {
  return ChangeNotifierProvider<LaporanViewModel>.value(
    value: viewModel,
    child: MaterialApp(
      theme: TemaSiam.terang(),
      home: layar,
    ),
  );
}

/// Memberi waktu satu putaran frame untuk `initState` + `muat()` yang
/// dijadwalkan lewat `addPostFrameCallback`.
Future<void> tungguMuat(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('daftar laporan menampilkan keadaan kosong yang menjelaskan',
      (tester) async {
    final viewModel = LaporanViewModel(
      ReportRepository(local: MemoriReportLocalSource()),
    );

    await tester.pumpWidget(
      bungkusLaporan(const LaporanFasilitasPage(), viewModel),
    );
    await tungguMuat(tester);

    expect(find.text('Laporan Fasilitas'), findsOneWidget);
    expect(find.text('Belum ada laporan'), findsOneWidget);
    expect(find.text('Buat Laporan'), findsOneWidget);
  });

  testWidgets('daftar laporan menampilkan kartu dari penyimpanan lokal',
      (tester) async {
    final lokal = MemoriReportLocalSource();
    final laporan = laporanContoh();
    await lokal.simpan(laporan);
    final viewModel = LaporanViewModel(ReportRepository(local: lokal));

    await tester.pumpWidget(
      bungkusLaporan(const LaporanFasilitasPage(), viewModel),
    );
    await tungguMuat(tester);

    expect(find.text('AC ruang IFB5A mati'), findsOneWidget);
    expect(find.text('Catatan Baru'), findsNothing);
    expect(find.text('Laporan Baru'), findsOneWidget);
    expect(find.text('Draft 1'), findsOneWidget);
  });

  testWidgets('detail laporan menampilkan isi dan tombol tindakan',
      (tester) async {
    final lokal = MemoriReportLocalSource();
    final laporan = laporanContoh();
    await lokal.simpan(laporan);
    final viewModel = LaporanViewModel(ReportRepository(local: lokal));
    await viewModel.muat();

    await tester.pumpWidget(
      bungkusLaporan(DetailLaporanPage(localId: laporan.localId), viewModel),
    );
    await tungguMuat(tester);

    expect(find.text('Detail Laporan'), findsOneWidget);
    expect(find.text('AC ruang IFB5A mati'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Hapus Laporan'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();

    expect(find.text('Hapus Laporan'), findsOneWidget);
  });

  testWidgets('form menolak simpan saat judul dan deskripsi kosong',
      (tester) async {
    final viewModel = LaporanViewModel(
      ReportRepository(local: MemoriReportLocalSource()),
    );

    await tester.pumpWidget(bungkusLaporan(const FormLaporanPage(), viewModel));
    await tungguMuat(tester);

    expect(find.text('Laporan Baru'), findsOneWidget);
    expect(find.text('Judul wajib diisi'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Simpan Offline'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();

    await tester.tap(find.text('Simpan Offline'));
    await tester.pump();

    await tester.scrollUntilVisible(
      find.text('Judul wajib diisi'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();

    expect(find.text('Judul wajib diisi'), findsOneWidget);
    expect(viewModel.daftar, isEmpty);
  });
}