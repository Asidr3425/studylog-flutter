import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:provider/provider.dart';
import 'package:studylog_flutter/core/tema_siam.dart';
import 'package:studylog_flutter/data/siam_dummy_data.dart';
import 'package:studylog_flutter/ui/komponen/komponen_siam.dart';

import 'krs_view_model.dart';

/// Modul milik Rengga (60%): Entri KRS penuh (F-KRS-01 s/d F-KRS-07).
class EntriKrsPage extends StatelessWidget {
  const EntriKrsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<KrsViewModel>();
    final teks = Theme.of(context).textTheme;
    final daftar = vm.penawaranTersaring;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: bilahKacaSiam(
        context,
        judul: 'Entri KRS',
        aksi: [
          GlassButton.custom(
            useOwnLayer: true,
            height: 36,
            shape: BentukSiam.kontrol,
            onTap: () => _bukaRingkasanSheet(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    CupertinoIcons.bag_fill,
                    size: 15,
                    color: TemaSiam.mariner,
                  ),
                  const SizedBox(width: 6),
                  Text('${vm.dipilih.length} MK', style: teks.labelMedium),
                ],
              ),
            ),
          ),
        ],
      ),
      body: LatarSiam(
        child: ListView(
          padding: TemaSiam.paddingIsi(context),
          children: [
            KartuKacaSiam(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Semester ${SiamDummyData.mahasiswa.semesterAktif} · ${vm.status.label}',
                        style: teks.labelMedium?.copyWith(
                          color: TemaSiam.marinerTua,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${vm.totalSks} / ${vm.batasSks} SKS',
                        style: teks.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: TemaSiam.mariner,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: (vm.totalSks / vm.batasSks).clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: TemaSiam.mariner.withValues(alpha: 0.14),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sisa kuota ${vm.sisaSks} SKS berdasarkan IPS terakhir ${SiamDummyData.ipsTerakhir}.',
                    style: teks.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GlassSearchBar(
              useOwnLayer: true,
              placeholder: 'Cari kode, nama MK, hari, atau dosen...',
              onChanged: vm.setKataKunci,
            ),
            const SizedBox(height: 16),
            for (final mk in daftar) ...[
              Builder(
                builder: (context) {
                  final dipilih = vm.sudahDipilih(mk.kode);
                  final bentrokDengan = vm.bentrokDenganPilihan(mk);
                  final nonaktif = !dipilih && bentrokDengan != null;
                  return _KartuMk(
                    mk: mk,
                    dipilih: dipilih,
                    bentrokDengan: bentrokDengan,
                    onToggle: nonaktif
                        ? null
                        : () {
                            final hasil = dipilih
                                ? vm.hapus(mk.kode)
                                : vm.tambah(mk);
                            hasil.lipat(
                              jikaBerhasil: (_) {},
                              jikaGagal: (g) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(g.pesan),
                                    backgroundColor: TemaSiam.merah,
                                  ),
                                );
                              },
                            );
                          },
                  );
                },
              ),
              const SizedBox(height: TemaSiam.antarKartu),
            ],
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => _bukaRingkasanSheet(context),
              icon: const Icon(CupertinoIcons.paperplane_fill, size: 18),
              label: Text(
                vm.status == StatusKrs.draft
                    ? 'Tinjau & Ajukan KRS (${vm.totalSks} SKS)'
                    : 'Lihat Ringkasan KRS (${vm.status.label})',
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _bukaRingkasanSheet(BuildContext context) {
    bukaLembarSiam<void>(
      context: context,
      builder: (sheetCtx) {
        final vm = sheetCtx.watch<KrsViewModel>();
        final teks = Theme.of(sheetCtx).textTheme;
        return Material(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(TemaSiam.radiusHero),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(TemaSiam.tepiLayar),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Ringkasan KRS (${vm.totalSks}/${vm.batasSks} SKS)',
                    style: teks.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('Status: ${vm.status.label}', style: teks.bodySmall),
                  const SizedBox(height: 12),
                  if (vm.dipilih.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Text('Belum ada mata kuliah dipilih.'),
                    )
                  else
                    for (final m in vm.dipilih)
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text('${m.kode} · ${m.nama}'),
                        subtitle: Text('${m.hari}, ${m.jam} · ${m.sks} SKS'),
                        trailing: vm.status == StatusKrs.draft
                            ? IconButton(
                                icon: const Icon(
                                  CupertinoIcons.trash,
                                  size: 18,
                                ),
                                onPressed: () => vm.hapus(m.kode),
                              )
                            : null,
                      ),
                  const SizedBox(height: 12),
                  if (vm.status == StatusKrs.draft)
                    FilledButton(
                      onPressed: () {
                        final res = vm.ajukan();
                        res.lipat(
                          jikaBerhasil: (_) => Navigator.pop(sheetCtx),
                          jikaGagal: (g) => ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text(g.pesan))),
                        );
                      },
                      child: const Text('Ajukan ke Dosen Wali'),
                    )
                  else
                    OutlinedButton(
                      onPressed: () {
                        vm.bukaKembaliDraft();
                        Navigator.pop(sheetCtx);
                      },
                      child: const Text('Batalkan Pengajuan (Ubah Draft)'),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _KartuMk extends StatelessWidget {
  final MataKuliahTawaran mk;
  final bool dipilih;
  final MataKuliahTawaran? bentrokDengan;
  final VoidCallback? onToggle;

  const _KartuMk({
    required this.mk,
    required this.dipilih,
    required this.bentrokDengan,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final nonaktif = onToggle == null;
    return Opacity(
      opacity: nonaktif ? 0.45 : 1.0,
      child: KartuDaftarSiam(
        onTap: onToggle,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              dipilih
                  ? CupertinoIcons.checkmark_circle_fill
                  : nonaktif
                  ? CupertinoIcons.nosign
                  : CupertinoIcons.add_circled,
              color: dipilih
                  ? TemaSiam.hijau
                  : nonaktif
                  ? Colors.grey
                  : TemaSiam.mariner,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${mk.kode} · ${mk.nama}',
                    style: teks.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${mk.hari}, ${mk.jam} · ${mk.ruang}',
                    style: teks.bodySmall,
                  ),
                  Text(
                    '${mk.dosen} · ${mk.sks} SKS · Kuota ${mk.terisi}/${mk.kuota}',
                    style: teks.labelSmall,
                  ),
                  if (bentrokDengan != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Bentrok dengan ${bentrokDengan!.kode} (${bentrokDengan!.jam})',
                      style: teks.labelSmall?.copyWith(
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
