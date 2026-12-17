import 'package:flutter/material.dart';

/// Satu baris cache dummy pada bagian Info Penyimpanan Lokal.
class ItemCacheDummy {
  final String nama;
  final String keterangan;
  final int ukuranKb;

  const ItemCacheDummy({
    required this.nama,
    required this.keterangan,
    required this.ukuranKb,
  });

  ItemCacheDummy dikosongkan() =>
      ItemCacheDummy(nama: nama, keterangan: keterangan, ukuranKb: 0);
}

/// Mengubah ukuran dalam KB menjadi teks ringkas, misalnya `512 KB` atau `18,0 MB`.
String formatUkuranCache(int kb) {
  if (kb < 1024) return '$kb KB';
  final mb = kb / 1024;
  return '${mb.toStringAsFixed(1).replaceAll('.', ',')} MB';
}

/// State halaman Pengaturan: mode tampilan dan cache dummy.
///
/// Cache di sini hanya data contoh. Membersihkannya tidak menyentuh SQLite
/// milik Catatan Kuliah maupun Laporan Fasilitas (Campus Report).
class PengaturanViewModel extends ChangeNotifier {
  static const List<ItemCacheDummy> _cacheAwal = [
    ItemCacheDummy(
      nama: 'Materi LMS',
      keterangan: 'Berkas materi (dummy)',
      ukuranKb: 18432,
    ),
    ItemCacheDummy(
      nama: 'Pratinjau gambar',
      keterangan: 'Thumbnail kartu (dummy)',
      ukuranKb: 5120,
    ),
    ItemCacheDummy(
      nama: 'Data sementara',
      keterangan: 'Hasil pencarian (dummy)',
      ukuranKb: 640,
    ),
  ];

  ThemeMode _modeTema = ThemeMode.system;
  List<ItemCacheDummy> _cache = List<ItemCacheDummy>.of(_cacheAwal);

  ThemeMode get modeTema => _modeTema;

  List<ItemCacheDummy> get cache => List<ItemCacheDummy>.unmodifiable(_cache);

  int get totalCacheKb =>
      _cache.fold<int>(0, (jumlah, item) => jumlah + item.ukuranKb);

  bool get cacheKosong => totalCacheKb == 0;

  void ubahModeTema(ThemeMode mode) {
    if (mode == _modeTema) return;
    _modeTema = mode;
    notifyListeners();
  }

  void bersihkanCache() {
    if (cacheKosong) return;
    _cache = [for (final item in _cache) item.dikosongkan()];
    notifyListeners();
  }
}
