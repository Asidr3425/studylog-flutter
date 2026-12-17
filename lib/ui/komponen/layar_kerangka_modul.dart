import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:studylog_flutter/core/tema_siam.dart';
import 'komponen_siam.dart';

/// Templat layar kerangka agar setiap anggota tim (Hanif, Andi, Syanof, Einstain)
/// memiliki titik mendarat yang seragam di foldernya masing-masing.
class LayarKerangkaModul extends StatelessWidget {
  final String judul;
  final String subjudul;
  final String pemilik;
  final IconData ikon;
  final List<String> rencanaFitur;

  const LayarKerangkaModul({
    super.key,
    required this.judul,
    required this.subjudul,
    required this.pemilik,
    required this.ikon,
    required this.rencanaFitur,
  });

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: bilahKacaSiam(context, judul: judul),
      body: LatarSiam(
        child: ListView(
          padding: TemaSiam.paddingIsi(context),
          children: [
            KartuKacaSiam(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: TemaSiam.mariner.withValues(alpha: 0.16),
                    child: Icon(ikon, color: TemaSiam.mariner, size: 26),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          judul,
                          style: teks.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(subjudul, style: teks.bodySmall),
                        const SizedBox(height: 6),
                        Text(
                          'Penanggung jawab: $pemilik',
                          style: teks.labelSmall?.copyWith(
                            color: TemaSiam.mariner,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: TemaSiam.antarKartu * 1.5),
            for (final item in rencanaFitur) ...[
              KartuDaftarSiam(
                child: Row(
                  children: [
                    const Icon(
                      CupertinoIcons.checkmark_circle,
                      size: 18,
                      color: TemaSiam.mariner,
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(item, style: teks.bodyMedium)),
                  ],
                ),
              ),
              const SizedBox(height: TemaSiam.antarKartu),
            ],
          ],
        ),
      ),
    );
  }
}
