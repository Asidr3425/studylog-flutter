import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:provider/provider.dart';

import 'package:studylog_flutter/core/tema_siam.dart';
import 'package:studylog_flutter/models/laporan.dart';
import 'package:studylog_flutter/ui/komponen/komponen_siam.dart';
import 'package:studylog_flutter/viewmodels/laporan_view_model.dart';

import 'lencana_status.dart';

class DetailLaporanPage extends StatelessWidget {
  const DetailLaporanPage({super.key, required this.localId});

  final String localId;

  @override
  Widget build(BuildContext context) {
    return Consumer<LaporanViewModel>(
      builder: (context, viewModel, _) {
        Laporan? ditemukan;
        for (final item in viewModel.daftar) {
          if (item.localId == localId) {
            ditemukan = item;
            break;
          }
        }

        if (ditemukan == null) {
          return Scaffold(
            extendBodyBehindAppBar: true,
            appBar: bilahKacaSiam(context, judul: 'Detail Laporan'),
            body: LatarSiam(
              child: Padding(
                padding: EdgeInsets.only(
                  top:
                      MediaQuery.paddingOf(context).top +
                      TemaSiam.tinggiBilahKaca,
                ),
                child: const KeadaanKosongSiam(
                  ikon: CupertinoIcons.doc_text,
                  judul: 'Laporan tidak ditemukan',
                  pesan:
                      'Laporan ini sudah dihapus dari penyimpanan perangkat.',
                ),
              ),
            ),
          );
        }
        final Laporan laporan = ditemukan;
        final teks = Theme.of(context).textTheme;
        final bisaKirim =
            laporan.status == StatusSinkronisasi.draft ||
            laporan.status == StatusSinkronisasi.failed;

        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: const BilahAtasSiam(judul: 'Detail Laporan'),
          body: LatarSiam(
            child: ListView(
              padding: TemaSiam.paddingIsi(context),
              children: <Widget>[
                // Satu-satunya permukaan kaca di layar ini (NF-UI-01).
                KartuKacaSiam(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          LencanaStatus(status: laporan.status),
                          const SizedBox(width: 10),
                          Text(
                            laporan.priority.toUpperCase(),
                            style: teks.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: TemaSiam.abu,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        laporan.title,
                        style: teks.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(laporan.category, style: teks.labelMedium),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                KartuDaftarSiam(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(laporan.description, style: teks.bodyMedium),
                      const SizedBox(height: 16),
                      _baris(context, 'Dibuat', _tanggal(laporan.createdAt)),
                      _baris(context, 'Local ID', laporan.localId),
                      _baris(
                        context,
                        'Server ID',
                        laporan.serverId ?? 'belum ada',
                      ),
                      _baris(
                        context,
                        'Koordinat',
                        laporan.punyaLokasi
                            ? '${laporan.latitude!.toStringAsFixed(6)}, '
                                  '${laporan.longitude!.toStringAsFixed(6)}'
                            : 'tidak dilampirkan',
                      ),
                    ],
                  ),
                ),
                if (laporan.lastError != null) ...<Widget>[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: TemaSiam.merah.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(TemaSiam.radiusBesar),
                      border: Border.all(
                        color: TemaSiam.merah.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Icon(
                          CupertinoIcons.exclamationmark_triangle_fill,
                          size: 16,
                          color: TemaSiam.merah,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            laporan.lastError!,
                            style: teks.labelSmall?.copyWith(
                              color: TemaSiam.merah,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (laporan.punyaFoto) ...<Widget>[
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(TemaSiam.radiusBesar),
                    child: Image.file(
                      File(laporan.photoPath!),
                      height: 260,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        height: 120,
                        alignment: Alignment.center,
                        color: TemaSiam.abu.withValues(alpha: 0.12),
                        child: Text(
                          'Foto tidak ditemukan di perangkat.',
                          style: teks.labelSmall,
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                if (bisaKirim)
                  GlassButton.custom(
                    height: 50,
                    width: double.infinity,
                    style: GlassButtonStyle.prominent,
                    tintColor: TemaSiam.mariner,
                    shape: BentukSiam.kontrol,
                    enabled: !viewModel.memuat,
                    onTap: () async {
                      await viewModel.kirimUlang(laporan.localId);
                      if (!context.mounted) return;
                      final pesan = viewModel.pesan;
                      if (pesan != null) {
                        ToastSiam.tampilkan(
                          context,
                          pesan,
                          gagal: pesan.toLowerCase().startsWith('gagal'),
                        );
                        viewModel.bersihkanPesan();
                      }
                    },
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(CupertinoIcons.arrow_clockwise, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'Coba Kirim Lagi',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                if (bisaKirim) const SizedBox(height: 10),
                GlassButton.custom(
                  height: 50,
                  width: double.infinity,
                  shape: BentukSiam.kontrol,
                  onTap: () => _konfirmasiHapus(context, viewModel, laporan),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        CupertinoIcons.trash,
                        size: 18,
                        color: TemaSiam.merah,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Hapus Laporan',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: TemaSiam.merah,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static String _tanggal(DateTime waktu) {
    final lokal = waktu.toLocal();
    String dua(int angka) => angka.toString().padLeft(2, '0');
    return '${dua(lokal.day)}/${dua(lokal.month)}/${lokal.year} '
        '${dua(lokal.hour)}:${dua(lokal.minute)}';
  }

  Future<void> _konfirmasiHapus(
    BuildContext context,
    LaporanViewModel viewModel,
    Laporan laporan,
  ) async {
    final navigator = Navigator.of(context);
    final setuju = await showGlassConfirmationDialog<bool>(
      context: context,
      title: 'Hapus laporan?',
      message:
          'Laporan "${laporan.title}" akan dihapus dari perangkat dan '
          'tidak bisa dikembalikan.',
      actions: <GlassConfirmationDialogAction>[
        GlassConfirmationDialogAction(
          label: 'Hapus',
          isDestructive: true,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
    if (setuju != true) return;
    await viewModel.hapus(laporan.localId);
    navigator.pop();
  }

  Widget _baris(BuildContext context, String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 92,
            child: Text(label, style: Theme.of(context).textTheme.labelSmall),
          ),
          Expanded(
            child: Text(
              nilai,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
