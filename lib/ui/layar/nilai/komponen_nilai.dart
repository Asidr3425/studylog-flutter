import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:studylog_flutter/core/tema_siam.dart';
import 'package:studylog_flutter/ui/komponen/komponen_siam.dart';

/// Lencana squircle untuk status KRS, kode MK, dan nilai huruf (NF-UI-09).
class LencanaNilai extends StatelessWidget {
  final String label;
  final Color warnaLatar;
  final Color warnaTeks;

  const LencanaNilai({
    super.key,
    required this.label,
    required this.warnaLatar,
    required this.warnaTeks,
  });

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: warnaLatar,
        borderRadius: BorderRadius.circular(BentukSiam.radiusLencana),
      ),
      child: Text(
        label,
        style: teks.labelSmall?.copyWith(
          color: warnaTeks,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Kolom angka ringkasan di dalam kartu hero (KartuKacaSiam).
class StatRingkasNilai extends StatelessWidget {
  final String label;
  final String nilai;

  const StatRingkasNilai({
    super.key,
    required this.label,
    required this.nilai,
  });

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: teks.labelSmall),
          const SizedBox(height: 2),
          Text(
            nilai,
            style: teks.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

/// Baris metadata dengan ikon Cupertino pada kartu daftar.
class BarisMetaNilai extends StatelessWidget {
  final IconData ikon;
  final String teks;

  const BarisMetaNilai({super.key, required this.ikon, required this.teks});

  @override
  Widget build(BuildContext context) {
    final temaTeks = Theme.of(context).textTheme;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final warnaIkon = gelap
        ? Colors.white.withValues(alpha: 0.68)
        : TemaSiam.tinta.withValues(alpha: 0.62);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(ikon, size: 14, color: warnaIkon),
        ),
        const SizedBox(width: 6),
        Expanded(child: Text(teks, style: temaTeks.bodySmall)),
      ],
    );
  }
}

/// Baris pilihan mendatar bergaya squircle (pemilih semester, filter, urutan).
class PemilihChipNilai<T> extends StatelessWidget {
  final List<T> opsi;
  final T terpilih;
  final String Function(T item) labelBuilder;
  final ValueChanged<T> onPilih;

  const PemilihChipNilai({
    super.key,
    required this.opsi,
    required this.terpilih,
    required this.labelBuilder,
    required this.onPilih,
  });

  @override
  Widget build(BuildContext context) {
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final teks = Theme.of(context).textTheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final item in opsi) ...[
            Material(
              color: terpilih == item
                  ? TemaSiam.mariner
                  : (gelap
                        ? TemaSiam.kartuSolidGelap.withValues(alpha: 0.88)
                        : TemaSiam.kartuSolidTerang.withValues(alpha: 0.88)),
              borderRadius: BorderRadius.circular(BentukSiam.radiusLencana),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onPilih(item),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      BentukSiam.radiusLencana,
                    ),
                    border: Border.all(
                      color: terpilih == item
                          ? TemaSiam.mariner
                          : (gelap
                                ? Colors.white.withValues(alpha: 0.10)
                                : Colors.white.withValues(alpha: 0.80)),
                    ),
                  ),
                  child: Text(
                    labelBuilder(item),
                    style: teks.labelMedium?.copyWith(
                      fontWeight: terpilih == item
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: terpilih == item ? Colors.white : null,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

/// Data satu baris rincian di dalam lembar detail.
class DetailBarisNilai {
  final IconData ikon;
  final String label;
  final String nilai;

  const DetailBarisNilai({
    required this.ikon,
    required this.label,
    required this.nilai,
  });
}

/// Membuka lembar detail gaya iOS 26 via [bukaLembarSiam] (NF-UI-09).
Future<void> bukaLembarDetailNilai({
  required BuildContext context,
  required Widget lencana,
  required String judul,
  required String subjudul,
  required List<DetailBarisNilai> barisDetail,
  String? catatan,
  String? labelAksiSekunder,
  VoidCallback? onAksiSekunder,
}) {
  return bukaLembarSiam<void>(
    context: context,
    builder: (sheetCtx) {
      final teks = Theme.of(sheetCtx).textTheme;
      final gelap = Theme.of(sheetCtx).brightness == Brightness.dark;

      return Material(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(TemaSiam.radiusHero),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              TemaSiam.tepiLayar,
              12,
              TemaSiam.tepiLayar,
              TemaSiam.tepiLayar,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: gelap
                          ? Colors.white.withValues(alpha: 0.24)
                          : TemaSiam.tinta.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(
                        BentukSiam.radiusPegangan,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Align(alignment: Alignment.centerLeft, child: lencana),
                const SizedBox(height: 8),
                Text(
                  judul,
                  style: teks.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(subjudul, style: teks.bodySmall),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: gelap
                        ? Colors.white.withValues(alpha: 0.05)
                        : TemaSiam.permukaanTerang,
                    borderRadius: BorderRadius.circular(TemaSiam.radiusSedang),
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < barisDetail.length; i++) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              barisDetail[i].ikon,
                              size: 18,
                              color: TemaSiam.mariner,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    barisDetail[i].label,
                                    style: teks.labelSmall,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    barisDetail[i].nilai,
                                    style: teks.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (i < barisDetail.length - 1)
                          const Divider(height: 18),
                      ],
                    ],
                  ),
                ),
                if (catatan != null) ...[
                  const SizedBox(height: 14),
                  Text(catatan, style: teks.bodySmall),
                ],
                if (labelAksiSekunder != null && onAksiSekunder != null) ...[
                  const SizedBox(height: 16),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(46),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          TemaSiam.radiusSedang,
                        ),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(sheetCtx);
                      onAksiSekunder();
                    },
                    child: Text(labelAksiSekunder),
                  ),
                ],
                const SizedBox(height: 12),
                GlassButton.custom(
                  height: 48,
                  width: double.infinity,
                  style: GlassButtonStyle.prominent,
                  tintColor: TemaSiam.mariner,
                  shape: BentukSiam.kontrol,
                  onTap: () => Navigator.pop(sheetCtx),
                  child: const Text(
                    'Tutup',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}