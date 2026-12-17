# 09 — Spesifikasi Perombakan UI (iOS 26 + Liquid Glass)

## 9.1 Ringkasan Arahan

Rombak seluruh tampilan menjadi rasa aplikasi iOS 26, tetap berjalan baik di Android. Tiga paket bertanggung jawab, dan satu aturan orkestrasi menyatukan mereka.

| Peran | Paket | Versi terpasang | Kegunaan |
|---|---|---|---|
| Struktur & adaptasi platform | `adaptive_platform_ui` | `1.0.2` | TabBar, Toolbar, Alert, Context Menu, pemilih tanggal/waktu, kontrol adaptif |
| Permukaan kaca & gerak | `liquid_glass_widgets` | `1.26.1` | Kartu kaca, tombol kaca, segmen, sheet modal, pegangan gulir, animasi pegas |
| Modal & bottom sheet | `stupid_simple_sheet` | `0.9.1+1` | Sheet dengan penyerahan gulir → seret, fisika pegas sejati |
| Ikon | `cupertino_icons` | `2.0.0` | Ikon setara SF Symbols pada ekosistem Flutter |

### Pemeriksaan kesesuaian lingkungan

| Syarat paket | Kebutuhan | Lingkungan proyek | Status |
|---|---|---|---|
| `liquid_glass_widgets` | Flutter ≥ 3.41.0, Dart ≥ 3.5.0 | Flutter **3.47.9**, Dart **3.13.7** | ✅ |
| `adaptive_platform_ui` | Dart ^3.9.2, iOS target 15.0+ | Dart 3.13.7 | ✅ |
| `stupid_simple_sheet` | Dart ≥ 3.5.0, Flutter ≥ 3.10.0 | terpenuhi | ✅ |
| `cupertino_icons` | — | akan dipasang | ✅ |

Kenaikan target iOS ke **15.0** wajib dicatat: ini permintaan `adaptive_platform_ui` dan harus diubah di `ios/Podfile` serta pengaturan proyek Xcode. Masuk sebagai butir Sprint 0.

## 9.2 Aturan Orkestrasi Kaca — Paling Penting di Bab Ini

Ada dua paket yang keduanya menyediakan rangka layar (chrome). **Tidak boleh keduanya dipakai pada satu layar yang sama.**

| Wilayah | Pemilik tunggal | Yang dipegang |
|---|---|---|
| **Rangka layar** (chrome) | `adaptive_platform_ui` | `AdaptiveScaffold`, `AdaptiveAppBar`, `AdaptiveBottomNavigationBar`, `AdaptiveAlertDialog`, `AdaptiveContextMenu`, pemilih tanggal/waktu, pemilih berkas |
| **Permukaan konten** | `liquid_glass_widgets` | `GlassContainer`, `GlassGroupedSection`, `GlassListTile`, `GlassButton`, `GlassIconButton`, `GlassSegmentedControl`, `GlassSearchBar`, `GlassStepper`, `GlassDisclosureGroup` |
| **Sheet modal** | `stupid_simple_sheet` | `StupidSimpleGlassSheetRoute` untuk sheet yang berisi daftar panjang |

Alasan memilih `adaptive_platform_ui` sebagai pemilik rangka: paket itulah yang memilih secara otomatis antara kaca iOS 26 asli (iOS ≥ 26), Cupertino lama (iOS < 26), dan Material (Android). Memakai rangka pihak lain akan memaksa rasa iOS muncul di Android — justru kebalikan dari tujuannya.

Alasan memilih `liquid_glass_widgets` sebagai pemilik permukaan konten: ia menyediakan `GlassSurfaceStyle.solid` yang secara eksplisit mematikan biaya shader pada daftar yang padat. Ini jawaban langsung atas larangan "hindari kaca bertumpuk kaca".

> **`NF-UI-07` (baru):** satu layar hanya boleh memiliki satu sumber rangka. Ditegakkan lewat tinjauan kode, bukan disiplin pribadi.

## 9.3 Larangan dan Cara Memenuhinya

| Arahan Lead | Cara teknis memenuhinya |
|---|---|
| Hindari kaca bertumpuk kaca | Daftar dan item memakai `GlassGroupedSection(surfaceStyle: GlassSurfaceStyle.solid)` atau `GlassContainer.card` bergaya solid; kaca hanya pada rangka, tombol, dan kontrol interaktif |
| Item daftar memakai warna solid/semi-transparan | `GlassListTile` di dalam `GlassGroupedSection` bergaya solid; tidak ada `GlassContainer` kaca di dalam kartu kaca |
| Latar tidak boleh polos | `GlassScaffold` dengan `GlassBackgroundSource`: gradien lembut bernuansa Universitas Mulia, atau gambar, atau isi yang dapat digulir |
| Sudut membulat besar (squircle) | Skala `sudut.dart`: `kecil 12` · `sedang 16` · `besar 24` · `sangatBesar 32`; dipakai konsisten, tidak ada angka radius lepas di dalam layar |
| Spasi lega | Tepi layar minimum 20 dp, antar kartu minimum 12 dp, di dalam kartu minimum 16 dp |
| Impeller wajib aktif | Diverifikasi di Android (default pada versi Flutter ini) **dan** iOS (perlu dipastikan pada `Info.plist`: `FLTEnableImpeller = true`) |

## 9.4 Sistem Desain

### 9.4.1 Palet

Warna diambil dari lambang Universitas Mulia yang sudah dipakai pada ikon aplikasi.

| Nama | Nilai | Pemakaian |
|---|---|---|
| Mariner | `#267CC9` | Warna aksen utama, bilah terpilih, tautan |
| Mariner tua | `#15568F` | Keadaan ditekan, tepi kartu pada mode terang |
| Emas | `#FFD400` | Penanda prestasi, sorotan nilai tinggi, aksen sekunder |
| Merah | `#E31E24` | Peringatan, status gagal, tenggat terlewat |
| Tinta | `#0B1220` | Teks utama mode terang |
| Kaca terang | `#FFFFFF` @ 72% | Permukaan kartu solid mode terang |
| Kaca gelap | `#101826` @ 82% | Permukaan kartu solid mode gelap |

Tema lama `colorSchemeSeed: Colors.indigo` **diganti** dengan Mariner `#267CC9` supaya lambang, ikon, dan antarmuka berbicara dalam satu bahasa warna.

### 9.4.2 Tipografi

| Peran | Ukuran | Bobot |
|---|---|---|
| Judul besar (large title) | 34 | W600 |
| Judul layar | 22 | W600 |
| Judul bagian | 17 | W600 |
| Isi | 17 | W400 |
| Keterangan | 15 | W400 |
| Keterangan kecil | 13 | W400 |

Seluruhnya mengikuti pengaturan ukuran teks sistem (`NF-A11Y-02`).

### 9.4.3 Gerak

Seluruh animasi memakai pegas, bukan durasi tetap.

| Kejadian | Parameter pegas |
|---|---|
| Tekan tombol | `stiffness 500`, `dampingRatio 0.7` |
| Buka sheet | `stiffness 320`, `dampingRatio 0.85` |
| Pindah tab | `stiffness 400`, `dampingRatio 0.9` |
| Munculnya kartu (berurutan) | `stiffness 380`, `dampingRatio 0.8`, tunda 40 ms per kartu |
| Tarik untuk menyegarkan | pegas bawaan `GlassScrollEdgeEffect` |

Hormati *Reduce Motion*: bila aktif, animasi pegas diganti peralihan langsung (`NF-A11Y-01`).

## 9.5 Komponen Bersama

Dibuat sekali oleh Lead, dipakai semua orang. Ini yang mencegah setiap anggota menulis versi kacanya sendiri.

| Komponen | Berkas | Dipakai oleh |
|---|---|---|
| `KartuKaca` | `ui/komponen/kartu_kaca.dart` | Semua modul |
| `PilSKS` | `ui/komponen/pil_sks.dart` | KRS, KHS, Rekap Nilai |
| `TahapProgress` | `ui/komponen/tahap_progress.dart` | KKP, KKN, Skripsi |
| `PilihanSemester` | `ui/komponen/pilihan_semester.dart` | KRS, KHS, Jadwal |
| `KeadaanKosong` | `ui/komponen/keadaan_kosong.dart` | Semua modul |
| `KeadaanGalat` | `ui/komponen/keadaan_galat.dart` | Semua modul |
| `KerangkaMemuat` | `ui/komponen/kerangka_memuat.dart` | Semua modul |
| `PenandaSinkron` | `ui/komponen/penanda_sinkron.dart` | Semua modul baca |

**`NF-UI-08` (baru):** setiap layar wajib memakai empat komponen keadaan (`KeadaanKosong`, `KeadaanGalat`, `KerangkaMemuat`, `PenandaSinkron`). Layar yang menampilkan daftar kosong tanpa penjelasan dianggap belum selesai.

## 9.6 Rangka Navigasi

```
AdaptiveScaffold
├── AdaptiveAppBar          judul + aksi utama modul
├── GlassScrollEdgeEffect   tepi gulir yang memudar (bukan bilah kaca tambahan)
├── isi layar               dapat digulir, berlatar gradien
└── AdaptiveBottomNavigationBar
      Beranda · Akademik · LMS · Tugas Akhir · Lainnya
```

| Tab | Ikon (Cupertino) | Aksi utama |
|---|---|---|
| Beranda | `house.fill` | — |
| Akademik | `graduationcap.fill` | Menu enam modul |
| LMS | `book.pages.fill` | Tiga sub-tab |
| Tugas Akhir | `doc.text.fill` | Tiga modul |
| Lainnya | `ellipsis.circle.fill` | Catatan, Laporan Fasilitas, Pengaturan |

Judul besar (`GlassLargeTitle`) dipakai pada tab induk; layar turunan memakai judul biasa di toolbar.

## 9.7 Pola Layar Baku

Setiap layar mengikuti satu pola yang sama, supaya hasilnya konsisten walau ditulis lima orang.

```
LATAR           gradien Mariner tua → Tinta (mode gelap) atau putih → biru sangat muda (mode terang)
   ↓
TOOLBAR         judul + aksi (AdaptiveAppBar)
   ↓
PENANDA SINKRON "terakhir sinkron 14:32" bila data dari cache
   ↓
ISI
   ├── memuat  → KerangkaMemuat (bentuk kerangka, bukan lingkaran berputar)
   ├── kosong  → KeadaanKosong + satu tombol tindakan
   ├── galat   → KeadaanGalat + tombol coba lagi
   └── ada     → daftar atau kartu, gaya solid
   ↓
Aksi utama      AdaptiveFloatingActionButton bila menambah/mengirim
```

Alasan memakai kerangka alih-alih lingkaran berputar: kerangka menjaga bentuk tata letak sehingga tidak ada lompatan saat data tiba (`NF-PERF-01`).

## 9.8 Pola Per Modul

| Modul | Pola khas |
|---|---|
| Beranda | Kartu ringkas: ujian terdekat, tugas mendekati tenggat, agenda hari ini |
| Jadwal Kuliah | `GlassSegmentedControl` hari di bawah toolbar; kartu solid, penanda tepi berwarna untuk kelas berlangsung |
| Jadwal Ujian | Kartu besar hitung mundur; daftar solid di bawahnya |
| Kalender | Grid bulat besar; titik berwarna per jenis agenda |
| KHS | `GlassSegmentedControl` semester; grafik batang sederhana dari `Container` — **tanpa pustaka grafik** |
| Rekap Nilai | Tabel dapat digulir mendatar; baris judul menempel |
| KRS | Penghitung SKS sebagai pil di toolbar; keranjang di bagian bawah; kirim lewat `AdaptiveAlertDialog` konfirmasi |
| LMS | Tiga sub-tab; penanda unduh; unggah tugas lewat `StupidSimpleGlassSheetRoute` |
| Tugas Akhir | `TahapProgress` bersama; berkas sebagai `GlassDisclosureGroup` |
| Pengaturan | `GlassGroupedSection` gaya *inset grouped*; aksi berbahaya memakai `showGlassConfirmationDialog` |
| Catatan | Daftar solid, tambah lewat sheet |
| Laporan Fasilitas | Dipertahankan, hanya disapu ke komponen bersama |

## 9.9 Pemeriksaan Sebelum Menyatakan Sebuah Layar Selesai

- [ ] Latar bukan warna polos
- [ ] Tidak ada dua lapisan kaca bertumpuk
- [ ] Item daftar memakai gaya solid
- [ ] Radius hanya dari skala `sudut.dart`
- [ ] Empat keadaan lengkap (kosong, memuat, galat, ada)
- [ ] Mode terang dan gelap diperiksa berdampingan
- [ ] Diperiksa pada pembesaran teks sistem maksimum
- [ ] Jarak: tepi ≥ 20 dp, antar kartu ≥ 12 dp
- [ ] Semua ikon memakai `cupertino_icons` dan punya label
- [ ] Tidak ada warna keras di dalam layar; seluruhnya dari `tema/warna.dart`
- [ ] Tidak ada bentuk oval/kapsul/pil: seluruh tombol, segmen, dan lencana memakai `BentukSiam` (`NF-UI-09`)
- [ ] Slot `appBar:` memakai `bilahKacaSiam(context, ...)`, bukan `GlassAppBar`/`BilahAtasSiam` langsung (`NF-UI-10`)
- [ ] Isi bilah atas sejajar tepi kartu: tombol kembali rata pada 20 dp (`NF-UI-11`)

## 9.10 Hal yang Paling Sering Salah

| Kesalahan | Akibat | Pencegahan |
|---|---|---|
| `GlassContainer` di dalam `GlassContainer` | Shader bertumpuk, gulir tersendat, tampak keruh | Tinjauan kode; gaya solid untuk isi |
| Memakai `AdaptiveScaffold` **dan** `GlassScaffold` di satu layar | Dua rangka bertumpuk, tombol menutupi tombol | `NF-UI-07` |
| Radius ditulis lepas (`12`, `18`, `20`) | Bentuk tidak konsisten antar layar | Selalu dari `sudut.dart` |
| Lupa `LiquidGlassWidgets.initialize()` di `main()` | Efek kaca tampil tanpa blur | Panggil sebelum `runApp` |
| Lupa `ScrollDragBehavior` pada isi sheet | Seret-untuk-menutup berhenti bekerja | Bungkus `ScrollConfiguration` |
| Target iOS masih 13.0 | Pemasangan gagal di iOS | Naikkan ke 15.0 di Sprint 0 |
| Tombol/segmen memakai bentuk bawaan paket (`LiquidOval`) | Ujungnya kapsul penuh, terlihat seperti Android lama, bukan iOS 26 | Selalu isi `shape: BentukSiam.kontrol` |
| Lencana/pil memakai `BorderRadius.circular(20)` pada tinggi ±22 dp | Otomatis jadi oval/pil | Pakai `BentukSiam.radiusLencana` (12) |
| Tombol ikon bundar (`GlassIconButton` bawaan) | Lingkaran penuh di dalam rangka persegi, tampak tidak sebidang | `shape: GlassIconButtonShape.roundedSquare` + `borderRadius: BentukSiam.radiusLencana` |
| `appBar:` diisi `GlassAppBar`/`BilahAtasSiam` langsung | Tinggi bilah yang dilaporkan ke `Scaffold` tidak memuat inset status bar; isi bilah terjepit ke atas dan judul menempel ke langit | Selalu `bilahKacaSiam(context, ...)` (`NF-UI-10`) |
| Bilah memakai padding bawaan paket (8 dp) | Tombol kembali menonjol 12 dp lebih ke kiri daripada tepi kartu, terlihat *offset* | `padding: EdgeInsets.symmetric(horizontal: TemaSiam.tepiLayar)` (`NF-UI-11`) |
| Bilah dibiarkan transparan penuh pada posisi gulir 0 | Judul mengambang di atas gradien tanpa batas bilah: sulit dibaca dan terasa menempel ke langit | `surfaceStyle: fullBlur` + `automaticSurfaceVisibility: false` + `backdropTint` (`NF-UI-11`) |
| `LiquidGlassWidgets.wrap()` tanpa `brightnessResolver` | Mesin kaca menebak mode gelap: kontras label rusak begitu mode terang dipaksa dari Pengaturan | Isi `brightnessResolver: Theme.maybeBrightnessOf` (`NF-UI-11`) |

## 9.11 Bentuk: Squircle, Bukan Oval (`NF-UI-09`)

Aplikasi ini **tidak boleh punya bentuk oval, kapsul, atau pil**. Ujung yang membulat penuh pada elemen memanjang (tombol lebar, segmen, lencana status, kolom isian) adalah tanda Android lama dan langsung merusak rasa iOS 26. Semua elemen memakai **squircle** — persegi dengan sudut membulat dari skala `TemaSiam`.

### Aturan

1. **Selalu isi `shape:`** pada `GlassButton` dan `GlassButton.custom`. Bentuk bawaan paket adalah `LiquidOval` (kapsul) dan itu dilarang.
2. **Radius selalu dari skala `TemaSiam`**: `radiusKecil` 12, `radiusSedang` 16, `radiusBesar` 24, `radiusHero` 32. Tidak ada angka radius lepas di dalam layar.
3. **`GlassIconButton` wajib `roundedSquare`**, bukan `circle` bawaan.
4. **`GlassSegmentedControl` wajib diberi `borderRadius` dan `indicatorBorderRadius`**, karena bawaannya `GlassDefaults.capsuleRadius` (kapsul).
5. **Lencana status dan pil kecil memakai `BentukSiam.radiusLencana`** (12). Jangan `circular(20)`; pada tinggi ±22 dp angka itu membentuk oval.
6. Dilarang: `LiquidOval`, `OvalBorder`, `StadiumBorder`, `BorderRadius.circular(x)` dengan `x ≥ tinggi / 2`, dan `shape` bawaan paket yang tidak diisi.

### Sumber bentuk bersama

Tersedia di `lib/ui/komponen/komponen_siam.dart`, dipakai semua anggota tim:

| Nama | Nilai | Dipakai untuk |
|---|---|---|
| `BentukSiam.kontrol` | `LiquidRoundedSuperellipse(16)` | Tombol, tombol ikon, segmen, kolom isian |
| `BentukSiam.kecil` | `LiquidRoundedSuperellipse(12)` | Kontrol kecil / dalam kartu padat |
| `BentukSiam.radiusLencana` | `12` (angka) | `BoxDecoration` lencana status, pil hitung, badge |

Contoh pemakaian:

```dart
GlassButton.custom(
  height: 50,
  width: double.infinity,
  style: GlassButtonStyle.prominent,
  tintColor: TemaSiam.mariner,
  shape: BentukSiam.kontrol,   // wajib: tanpa ini bentuknya oval
  onTap: _simpan,
  child: const Text('Simpan'),
)
```

### Pengecualian yang sah

- **Lingkaran untuk avatar** (`CircleAvatar`, foto profil) tetap boleh; itu bukan oval.
- **`GlassTabBar`** tetap dipakai apa adanya karena bentuk pilnya milik chrome navigasi sistem iOS 26, bukan bentuk yang kita tulis sendiri.
- **Sudut atas bottom sheet** memakai `TemaSiam.radiusHero` (32) — tetap squircle, bukan oval.

Ditegakkan lewat tinjauan kode dan butir checklist §9.9, bukan disiplin pribadi.

## 9.12 Bilah Atas: Tinggi, Penjajaran, dan Permukaan (`NF-UI-10` & `NF-UI-11`)

Tiga kesalahan di sekitar bilah atas pernah lolos ke perangkat sekaligus. Ketiganya kasat mata tetapi tidak tertangkap `flutter test` biasa, jadi ditulis di sini sebagai aturan.

### 9.12.1 Tinggi yang dilaporkan harus memuat inset status bar

`GlassAppBar` menggambar bilahnya di dalam `SafeArea(top: true)` dengan tinggi 44, jadi tinggi aslinya **inset status bar + 44** — bukan 44 dan bukan `kToolbarHeight` (56) milik Material.

| Cara memasang | Yang dilaporkan | Yang dipakai | Hasil |
|---|---|---|---|
| `GlassAppBar` langsung | 44 | 24 + 44 | isi bilah terjepit ke atas |
| `BilahAtasSiam` langsung | 56 | 24 + 44 | 12 dp ruang mati di bawah bilah |
| **`bilahKacaSiam(context, …)`** | 24 + 44 | 24 + 44 | pas |

`preferredSize` tidak menerima `BuildContext`, jadi angka inset hanya bisa dibaca dari dalam `build`. Itulah alasan `bilahKacaSiam` berbentuk fungsi, bukan kelas.

### 9.12.2 Isi bilah sejajar tepi kartu

Padding bawaan `GlassAppBar` adalah 8 dp. Karena kartu memakai tepi 20 dp, tombol kembali tampak menonjol 12 dp keluar dari garis isi layar dan terbaca sebagai *offset*. Bilah SIAM memakai `padding: EdgeInsets.symmetric(horizontal: TemaSiam.tepiLayar)` sehingga tombol kembali rata pada 20 dp — dan tombol aksi rata 20 dp dari kanan.

### 9.12.3 Permukaan bilah tidak boleh transparan penuh

`GlassAppBarSurfaceStyle.automatic` membuat permukaan hilang total pada posisi gulir 0. Di atas latar gradien, judul lalu mengambang tanpa batas bilah: sulit dibaca dan terasa menempel ke langit. Bilah SIAM memakai:

```dart
GlassAppBar(
  surfaceStyle: GlassAppBarSurfaceStyle.fullBlur,
  automaticSurfaceVisibility: false, // permukaan tampil sejak posisi gulir 0
  backdropTint: gelap
      ? TemaSiam.tinta.withValues(alpha: 0.55)
      : Colors.white.withValues(alpha: 0.55),
  padding: const EdgeInsets.symmetric(horizontal: TemaSiam.tepiLayar),
  // ...
)
```

Catatan bukti: blur ini dirender shader Impeller. Di `flutter test` (Skia) permukaannya tidak tampil, jadi efek ini hanya bisa diverifikasi di perangkat.

### 9.12.4 `brightnessResolver` wajib untuk `MaterialApp`

Tanpa `brightnessResolver`, mesin kaca menebak mode gelap. Saat pengguna memaksa mode terang dari Pengaturan sementara OS gelap (atau sebaliknya), label dan tepi kontrol tetap dirender untuk latar yang salah sehingga kontrasnya rusak.

```dart
LiquidGlassWidgets.wrap(
  adaptiveQuality: true,
  brightnessResolver: Theme.maybeBrightnessOf, // NF-UI-11
  child: const Aplikasi(),
);
```

## Bukti

- [x] Versi dan kesesuaian keempat paket diverifikasi terhadap Flutter 3.47.9 / Dart 3.13.7
- [x] Palet dan lambang Universitas Mulia sudah diekstrak dan dipakai pada ikon aplikasi (commit `4dffd22`)
- [ ] `adaptive_platform_ui`, `liquid_glass_widgets`, `stupid_simple_sheet` terpasang — `[BELUM DIPASANG]` — rencana Sprint 0
- [ ] `FLTEnableImpeller` diverifikasi di kedua platform — `[BELUM DIVERIFIKASI]`