import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:provider/provider.dart';

import 'package:studylog_flutter/core/tema_siam.dart';
import 'package:studylog_flutter/models/laporan.dart';
import 'package:studylog_flutter/ui/komponen/komponen_siam.dart';
import 'package:studylog_flutter/viewmodels/laporan_view_model.dart';

import 'detail_laporan_page.dart';
import 'form_laporan_page.dart';
import 'lencana_status.dart';

class LaporanFasilitasPage extends StatefulWidget {
  const LaporanFasilitasPage({super.key});

  @override
  State<LaporanFasilitasPage> createState() => _LaporanFasilitasPageState();
}

class _LaporanFasilitasPageState extends State<LaporanFasilitasPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<LaporanViewModel>().muat();
    });
  }

  Future<void> _bukaForm() async {
    await Navigator.of(
      context,
    ).push(CupertinoPageRoute<void>(builder: (_) => const FormLaporanPage()));
    _toastPesanTerakhir();
  }

  Future<void> _bukaDetail(Laporan laporan) async {
    await Navigator.of(context).push(
      CupertinoPageRoute<void>(
        builder: (_) => DetailLaporanPage(localId: laporan.localId),
      ),
    );
    _toastPesanTerakhir();
  }

  Future<void> _kirimSemua() async {
    await context.read<LaporanViewModel>().kirimSemuaAntrean();
    _toastPesanTerakhir();
  }

  /// `LaporanViewModel.pesan` sudah diisi setiap aksi selesai, tetapi versi
  /// Material tidak pernah menampilkannya. Di sini pesan itu dipanen sekali
  /// lalu dibersihkan supaya tidak muncul berulang.
  void _toastPesanTerakhir() {
    if (!mounted) return;
    final viewModel = context.read<LaporanViewModel>();
    final pesan = viewModel.pesan;
    if (pesan == null) return;
    ToastSiam.tampilkan(
      context,
      pesan,
      gagal: pesan.toLowerCase().startsWith('gagal'),
    );
    viewModel.bersihkanPesan();
  }

  @override
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: bilahKacaSiam(
        context,
        judul: 'Laporan Fasilitas',
        aksi: <Widget>[
          GlassIconButton(
            icon: const Icon(CupertinoIcons.cloud_upload),
            semanticLabel: 'Kirim seluruh antrean',
            shape: GlassIconButtonShape.roundedSquare,
            borderRadius: BentukSiam.radiusLencana,
            onPressed: _kirimSemua,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: LatarSiam(
        child: Consumer<LaporanViewModel>(
          builder: (context, viewModel, _) {
            if (viewModel.memuat && viewModel.daftar.isEmpty) {
              return const KerangkaMemuatSiam(jumlah: 5);
            }

            if (viewModel.daftar.isEmpty) {
              return Padding(
                padding: EdgeInsets.only(
                  top:
                      MediaQuery.paddingOf(context).top +
                      TemaSiam.tinggiBilahKaca,
                ),
                child: KeadaanKosongSiam(
                  ikon: CupertinoIcons.exclamationmark_bubble,
                  judul: 'Belum ada laporan',
                  pesan:
                      'Laporkan fasilitas kampus yang rusak. Laporan tetap '
                      'tersimpan di perangkat walau tanpa jaringan.',
                  labelAksi: 'Buat Laporan',
                  onAksi: _bukaForm,
                ),
              );
            }

            return CustomScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: <Widget>[
                CupertinoSliverRefreshControl(onRefresh: viewModel.muat),
                SliverPadding(
                  padding: TemaSiam.paddingIsi(context, bawah: 110),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate(<Widget>[
                      _ringkasan(viewModel),
                      const SizedBox(height: 16),
                      for (final laporan in viewModel.daftar) ...<Widget>[
                        _kartu(laporan),
                        const SizedBox(height: TemaSiam.antarKartu),
                      ],
                    ]),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: GlassButton.custom(
        height: 52,
        style: GlassButtonStyle.prominent,
        tintColor: TemaSiam.mariner,
        shape: BentukSiam.kontrol,
        onTap: _bukaForm,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(CupertinoIcons.add, size: 18),
              SizedBox(width: 8),
              Text(
                'Laporan Baru',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ringkasan(LaporanViewModel viewModel) {
    final teks = Theme.of(context).textTheme;
    return KartuDaftarSiam(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                CupertinoIcons.tray_full,
                size: 18,
                color: TemaSiam.mariner,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${viewModel.daftar.length} laporan tersimpan lokal',
                  style: teks.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              _PilRingkas(
                label: 'Draft',
                jumlah: viewModel.jumlahDraft,
                warna: TemaSiam.abu,
              ),
              const SizedBox(width: 8),
              _PilRingkas(
                label: 'Perlu kirim',
                jumlah: viewModel.daftar
                    .where((l) => l.status.perluDikirim)
                    .length,
                warna: TemaSiam.jingga,
              ),
              const SizedBox(width: 8),
              _PilRingkas(
                label: 'Gagal',
                jumlah: viewModel.jumlahGagal,
                warna: TemaSiam.merah,
              ),
            ],
          ),
          const SizedBox(height: 10),
          const PenandaSinkronSiam(
            teks: 'Tarik ke bawah untuk memuat ulang dari penyimpanan lokal',
          ),
        ],
      ),
    );
  }

  Widget _kartu(Laporan laporan) {
    final teks = Theme.of(context).textTheme;
    final warna = LencanaStatus.warna(laporan.status);
    return KartuDaftarSiam(
      onTap: () => _bukaDetail(laporan),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: warna.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(TemaSiam.radiusSedang),
            ),
            child: Icon(
              laporan.punyaFoto
                  ? CupertinoIcons.photo
                  : CupertinoIcons.doc_text_fill,
              color: warna,
              size: 21,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  laporan.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: teks.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Row(
                  children: <Widget>[
                    LencanaStatus(status: laporan.status),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        laporan.category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: teks.labelSmall,
                      ),
                    ),
                  ],
                ),
                if (laporan.status == StatusSinkronisasi.failed &&
                    laporan.lastError != null) ...<Widget>[
                  const SizedBox(height: 6),
                  Text(
                    laporan.lastError!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: teks.labelSmall?.copyWith(
                      color: TemaSiam.merah,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(CupertinoIcons.chevron_right, size: 18),
        ],
      ),
    );
  }
}

class _PilRingkas extends StatelessWidget {
  final String label;
  final int jumlah;
  final Color warna;

  const _PilRingkas({
    required this.label,
    required this.jumlah,
    required this.warna,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(BentukSiam.radiusLencana),
      ),
      child: Text(
        '$label $jumlah',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: warna,
        ),
      ),
    );
  }
}
