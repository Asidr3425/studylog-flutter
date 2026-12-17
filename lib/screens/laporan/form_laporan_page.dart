import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:provider/provider.dart';

import 'package:studylog_flutter/core/tema_siam.dart';
import 'package:studylog_flutter/models/laporan.dart';
import 'package:studylog_flutter/ui/komponen/komponen_siam.dart';
import 'package:studylog_flutter/viewmodels/laporan_view_model.dart';

const List<String> daftarKategori = <String>[
  'Listrik',
  'Pendingin Ruangan',
  'Perabot',
  'Proyektor',
  'Jaringan',
  'Kebersihan',
  'Lain-lain',
];

class FormLaporanPage extends StatefulWidget {
  const FormLaporanPage({super.key});

  @override
  State<FormLaporanPage> createState() => _FormLaporanPageState();
}

class _FormLaporanPageState extends State<FormLaporanPage> {
  final TextEditingController _judul = TextEditingController();
  final TextEditingController _deskripsi = TextEditingController();

  String _kategori = daftarKategori.first;
  String _prioritas = 'sedang';
  String? _photoPath;
  double? _latitude;
  double? _longitude;
  String? _catatanKonteks;
  bool _sibuk = false;

  // Diisi saat validasi gagal; `GlassTextField` tidak punya `validator`
  // seperti `TextFormField`, jadi pesannya ditampilkan manual di bawah kolom.
  String? _galatJudul;
  String? _galatDeskripsi;

  int get _indeksPrioritas => switch (_prioritas) {
    'rendah' => 0,
    'tinggi' => 2,
    _ => 1,
  };

  bool _validasi() {
    final judul = _judul.text.trim();
    final deskripsi = _deskripsi.text.trim();
    setState(() {
      _galatJudul = judul.isEmpty
          ? 'Judul wajib diisi'
          : judul.length < 6
          ? 'Judul terlalu pendek (minimal 6 karakter)'
          : null;
      _galatDeskripsi = deskripsi.isEmpty
          ? 'Deskripsi wajib diisi'
          : deskripsi.length < 20
          ? 'Deskripsi terlalu pendek (minimal 20 karakter)'
          : null;
    });
    return _galatJudul == null && _galatDeskripsi == null;
  }

  @override
  void dispose() {
    _judul.dispose();
    _deskripsi.dispose();
    super.dispose();
  }

  Future<void> _ambilFoto() async {
    final viewModel = context.read<LaporanViewModel>();
    final String idSementara = DateTime.now().microsecondsSinceEpoch.toString();
    final String? jalur = await viewModel.ambilFoto(idSementara);
    if (!mounted) return;
    if (jalur == null) {
      setState(() => _catatanKonteks = 'Pengambilan foto dibatalkan.');
      return;
    }
    setState(() {
      _photoPath = jalur;
      _catatanKonteks = 'Foto tersimpan di: $jalur';
    });
  }

  Future<void> _ambilLokasi() async {
    final viewModel = context.read<LaporanViewModel>();
    final hasil = await viewModel.ambilLokasi();
    if (!mounted) return;
    setState(() {
      _latitude = hasil.latitude;
      _longitude = hasil.longitude;
      _catatanKonteks = hasil.pesan;
    });
  }

  Future<void> _simpan({required bool langsungKirim}) async {
    if (!_validasi()) return;

    setState(() => _sibuk = true);
    final viewModel = context.read<LaporanViewModel>();
    final navigator = Navigator.of(context);

    final laporan =
        Laporan.baru(
          title: _judul.text.trim(),
          category: _kategori,
          description: _deskripsi.text.trim(),
          priority: _prioritas,
        ).copyWith(
          photoPath: _photoPath,
          latitude: _latitude,
          longitude: _longitude,
        );

    await viewModel.simpan(laporan, langsungKirim: langsungKirim);
    if (!mounted) return;
    setState(() => _sibuk = false);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: bilahKacaSiam(context, judul: 'Laporan Baru'),
      body: LatarSiam(
        child: AbsorbPointer(
          absorbing: _sibuk,
          child: ListView(
            padding: TemaSiam.paddingIsi(context),
            children: <Widget>[
              KartuDaftarSiam(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    GlassTextField(
                      controller: _judul,
                      placeholder: 'Judul laporan',
                      surfaceStyle: GlassSurfaceStyle.solid,
                      shape: BentukSiam.kecil,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: (_) {
                        if (_galatJudul != null) {
                          setState(() => _galatJudul = null);
                        }
                      },
                    ),
                    if (_galatJudul != null) _galat(_galatJudul!),
                    const SizedBox(height: 6),
                    Text(
                      'Minimal 6 karakter, misalnya "AC ruang IFB5A mati".',
                      style: teks.labelSmall,
                    ),
                    const SizedBox(height: 16),
                    GlassPicker(
                      value: _kategori,
                      surfaceStyle: GlassSurfaceStyle.solid,
                      shape: BentukSiam.kecil,
                      icon: const Icon(
                        CupertinoIcons.chevron_up_chevron_down,
                        size: 15,
                      ),
                      onTap: _pilihKategori,
                    ),
                    const SizedBox(height: 4),
                    Text('Kategori fasilitas', style: teks.labelSmall),
                    const SizedBox(height: 16),
                    GlassTextArea(
                      controller: _deskripsi,
                      placeholder: 'Deskripsi kerusakan',
                      surfaceStyle: GlassSurfaceStyle.solid,
                      shape: BentukSiam.kecil,
                      minLines: 4,
                      maxLines: 6,
                      onChanged: (_) {
                        if (_galatDeskripsi != null) {
                          setState(() => _galatDeskripsi = null);
                        }
                      },
                    ),
                    if (_galatDeskripsi != null) _galat(_galatDeskripsi!),
                    const SizedBox(height: 6),
                    Text(
                      'Minimal 20 karakter supaya petugas paham.',
                      style: teks.labelSmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _judulBagian('Prioritas'),
              const SizedBox(height: 8),
              GlassSegmentedControl(
                segments: const <GlassSegment>[
                  GlassSegment(label: 'Rendah'),
                  GlassSegment(label: 'Sedang'),
                  GlassSegment(label: 'Tinggi'),
                ],
                borderRadius: TemaSiam.radiusSedang,
                indicatorBorderRadius: TemaSiam.radiusKecil,
                selectedIndex: _indeksPrioritas,
                onSegmentSelected: (indeks) => setState(() {
                  _prioritas = switch (indeks) {
                    0 => 'rendah',
                    2 => 'tinggi',
                    _ => 'sedang',
                  };
                }),
              ),
              const SizedBox(height: 20),
              _judulBagian('Konteks (opsional)'),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _tombolKonteks(
                      ikon: CupertinoIcons.photo,
                      label: _photoPath == null ? 'Ambil Foto' : 'Ganti Foto',
                      onTap: _ambilFoto,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _tombolKonteks(
                      ikon: CupertinoIcons.location,
                      label: _latitude == null ? 'Ambil Lokasi' : 'Perbarui',
                      onTap: _ambilLokasi,
                    ),
                  ),
                ],
              ),
              if (_photoPath != null) ...<Widget>[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(TemaSiam.radiusBesar),
                  child: Image.file(
                    File(_photoPath!),
                    height: 180,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
              if (_latitude != null && _longitude != null) ...<Widget>[
                const SizedBox(height: 10),
                PenandaSinkronSiam(
                  ikon: CupertinoIcons.location_solid,
                  aktif: true,
                  teks:
                      'Koordinat ${_latitude!.toStringAsFixed(6)}, '
                      '${_longitude!.toStringAsFixed(6)}',
                ),
              ],
              if (_catatanKonteks != null) ...<Widget>[
                const SizedBox(height: 10),
                Text(_catatanKonteks!, style: teks.labelSmall),
              ],
              const SizedBox(height: 26),
              GlassButton.custom(
                height: 50,
                width: double.infinity,
                style: GlassButtonStyle.prominent,
                tintColor: TemaSiam.mariner,
                shape: BentukSiam.kontrol,
                enabled: !_sibuk,
                onTap: () => _simpan(langsungKirim: true),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(CupertinoIcons.paperplane_fill, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Antrekan & Kirim',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              GlassButton.custom(
                height: 50,
                width: double.infinity,
                shape: BentukSiam.kontrol,
                enabled: !_sibuk,
                onTap: () => _simpan(langsungKirim: false),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(CupertinoIcons.tray_arrow_down_fill, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Simpan Offline',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              if (_sibuk) ...<Widget>[
                const SizedBox(height: 16),
                const Center(
                  child: GlassProgressIndicator.circular(
                    size: 22,
                    color: TemaSiam.mariner,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _judulBagian(String teks) {
    return Text(
      teks,
      style: Theme.of(
        context,
      ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
    );
  }

  Widget _galat(String pesan) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: <Widget>[
          const Icon(
            CupertinoIcons.exclamationmark_circle,
            size: 13,
            color: TemaSiam.merah,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              pesan,
              style: const TextStyle(fontSize: 11.5, color: TemaSiam.merah),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tombolKonteks({
    required IconData ikon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GlassButton.custom(
      height: 44,
      surfaceStyle: GlassSurfaceStyle.solid,
      shape: BentukSiam.kontrol,
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(ikon, size: 16, color: TemaSiam.mariner),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pilihKategori() async {
    final hasil = await GlassPicker.showSheet<String>(
      context: context,
      items: daftarKategori,
      title: 'Kategori fasilitas',
      itemBuilder: (item) => Text(item),
    );
    if (hasil != null && mounted) {
      setState(() => _kategori = hasil);
    }
  }
}
