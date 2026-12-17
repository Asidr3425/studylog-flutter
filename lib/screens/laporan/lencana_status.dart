import 'package:flutter/material.dart';

import 'package:studylog_flutter/core/tema_siam.dart';
import 'package:studylog_flutter/models/laporan.dart';

/// Lencana warna status sinkronisasi supaya pengguna bisa membedakan
/// laporan yang sudah aman dari laporan yang perlu perhatian dalam sekali
/// pandang, tanpa membuka detailnya.
class LencanaStatus extends StatelessWidget {
  const LencanaStatus({super.key, required this.status});

  final StatusSinkronisasi status;

  /// Warna diambil dari palet bersama [TemaSiam] supaya lencana ini ikut
  /// berubah saat mode terang/gelap berganti (NF-UI-06).
  static Color warna(StatusSinkronisasi status) => switch (status) {
    StatusSinkronisasi.draft => TemaSiam.abu,
    StatusSinkronisasi.pending => TemaSiam.jingga,
    StatusSinkronisasi.sending => TemaSiam.mariner,
    StatusSinkronisasi.success => TemaSiam.hijau,
    StatusSinkronisasi.failed => TemaSiam.merah,
  };

  @override
  Widget build(BuildContext context) {
    final Color dasar = warna(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: dasar.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: dasar, width: 1.2),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: dasar,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
