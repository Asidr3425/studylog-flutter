# Bab 5 — Kesenjangan dan Kebutuhan Nonfungsional

## 5.1 Cara Membaca Kesenjangan

Kesenjangan ditulis dalam bentuk tiga kolom: **kondisi sekarang**, **kondisi yang dituju**, **ukuran jaraknya**. Tanpa kolom ketiga, "kesenjangan" hanya jadi keluhan.

## 5.2 Kesenjangan Fungsional

| ID | Kondisi sekarang | Kondisi yang dituju | Ukuran jarak |
|---|---|---|---|
| G-01 | Catatan hanya hidup di memori; hilang saat aplikasi ditutup | Catatan tersimpan permanen di SQLite | 1 tabel, 1 sumber data lokal |
| G-02 | Tidak ada modul akademik sama sekali | 11 modul akademik berjalan | 11 layar + 11 model + 11 repositori |
| G-03 | Tidak ada autentikasi; aplikasi adalah perorangan | Ada sesi masuk, profil mahasiswa, keluar akun | 1 layar masuk, 1 penyimpanan token, 1 gerbang rute |
| G-04 | Tidak ada lapisan cache; sepenuhnya bergantung server | Setiap layar baca punya cermin lokal | 1 basis data, 8 tabel baca-saja |
| G-05 | Unggah berkas hanya foto laporan | Unggah dokumen (KKP/KKN/Skripsi/tugas) | 1 pemilih berkas, 1 antrean unggah, 1 tabel berkas |
| G-06 | Tata letak masih Material, bercampur widget kustom | TabBar, Toolbar, Alert, Context Menu native per platform | 1 lapisan UI adaptif, 1 set komponen bersama |
| G-07 | Belum ada pengaturan sama sekali | 8 fungsi pengaturan | 1 modul, 3 layar |
| G-08 | Tidak ada tes untuk aturan bisnis | Aturan `BR-KRS-*` dan `BR-NIL-*` tertutup tes | ± 14 fungsi murni + 14 tes |

## 5.3 Kesenjangan Nonfungsional

| ID | Kesenjangan |
|---|---|
| GN-01 | Belum ada pengukuran performa pada daftar panjang |
| GN-02 | Belum ada strategi penanganan konflik saat data lokal dan server berbeda |
| GN-03 | Belum ada mekanisme pemulihan untuk unggahan berkas yang terputus |
| GN-04 | Belum ada jalur berbeda untuk pengguna yang tidak punya hak akses modul tertentu |

---

## 5.4 Kebutuhan Nonfungsional

### 5.4.1 Performa

| ID | Kebutuhan | Ukuran | Cara uji |
|---|---|---|---|
| **NF-PERF-01** | Pembukaan dingin aplikasi terasa seketika | Beranda tampil dengan isi < 2 detik pada perangkat kelas menengah | Hentikan proses, ukur dengan stopwatch tiga kali, ambil median |
| **NF-PERF-02** | Daftar panjang tetap mulus | Rata-rata frame < 16 ms saat menggulir 500 baris | Mode `--profile` + timeline DevTools |
| **NF-PERF-03** | Percobaan jaringan punya batas waktu | Setiap permintaan menyerah pada 10 detik | Uji dengan server dimatikan |
| **NF-PERF-04** | Efek kaca tidak mengorbankan mulusnya gulir | Tidak ada *shader compilation jank* pada efek blur | Impeller aktif + timeline profil saat gulir daftar berkaca |
| **NF-PERF-05** | Ukuran aplikasi terkendali | APK rilis < 40 MB | Analisis berkas APK |

### 5.4.2 Ketersediaan dan Kelangsungan

| ID | Kebutuhan | Ukuran |
|---|---|---|
| **NF-OFF-01** | 8 dari 12 modul baru terbaca penuh tanpa jaringan | Uji mode pesawat: layar terisi dari cache |
| **NF-OFF-02** | Penulisan tetap bertahan saat jaringan mati | Simpan 10 KRS draf dengan jaringan mati → semuanya masih ada setelah aplikasi dibuka ulang |
| **NF-OFF-03** | Sinkronisasi tidak pernah menghapus data lokal yang belum terkirim | Uji: buat draf, paksa sinkron, draf tetap ada |

### 5.4.3 Keutuhan Data

| ID | Kebutuhan | Ukuran |
|---|---|---|
| **NF-DATA-01** | Satu gambar waktu pada satu operasi sinkron | Satu operasi sinkron memakai satu transaksi SQLite |
| **NF-DATA-02** | Penyimpanan KRS bersifat atomik | Kegagalan di tengah penyimpanan tidak meninggalkan KRS separuh jadi |
| **NF-DATA-03** | Pembaruan aplikasi tidak menghapus data pengguna | Migrasi berversi; diuji dengan data contoh sebelum-sesudah |
| **NF-DATA-04** | Data yang dikirim ulang tidak menduplikasi | `krsId` dan `berkasId` idempoten; diuji kirim 2× |

### 5.4.4 Penyimpanan

| ID | Kebutuhan | Ukuran |
|---|---|---|
| **NF-STORE-01** | Berkas tugas akhir tersimpan di luar basis data | Berkas fisik di direktori aplikasi; hanya jalur yang di basis data |
| **NF-STORE-02** | Unduhan LMS dapat dibuka tanpa jaringan | Berkas terunduh punya jalur lokal; penanda unduh terlihat |
| **NF-STORE-03** | Pemakaian penyimpanan terlihat dan dapat dibersihkan | Layar pengaturan menampilkan ukuran per kelompok |

### 5.4.5 Keamanan

| ID | Kebutuhan |
|---|---|
| **NF-SEC-01** | Token sesi disimpan di `flutter_secure_storage`, bukan `SharedPreferences` biasa |
| **NF-SEC-02** | Sandi tidak pernah ditulis ke log, dalam bentuk apa pun |
| **NF-SEC-03** | Log debug tidak menyertakan data nilai atau berkas mahasiswa |
| **NF-SEC-04** | Permintaan lokasi hanya diminta saat benar-benar dipakai (modul Laporan Fasilitas) |

### 5.4.6 Antarmuka dan Rasa

| ID | Kebutuhan |
|---|---|
| **NF-UI-01** | Efek kaca dipakai hemat: maksimum satu lapisan kaca per layar |
| **NF-UI-02** | Sudut membulat besar (squircle) dengan skala konsisten 12/16/24/32 |
| **NF-UI-03** | **Dilarang menumpuk kaca di atas kaca** — item daftar memakai warna solid atau semi-transparan |
| **NF-UI-04** | Latar tidak pernah polos: gradien, gambar, atau konten yang dapat digulir |
| **NF-UI-05** | Jarak antar elemen lega: tepi layar minimum 20 dp, antar kartu minimum 12 dp |
| **NF-UI-06** | Impeller wajib aktif di kedua platform |
| **NF-UI-07** | Satu layar hanya boleh punya satu sumber rangka (chrome): `GlassAppBar` + `LatarSiam`, dilarang mencampur `AdaptiveScaffold`, `GlassScaffold`, dan `AppBar` Material |
| **NF-UI-08** | Setiap layar wajib punya empat keadaan: kosong, memuat (kerangka), galat, dan data ada |
| **NF-UI-09** | **Dilarang bentuk oval, kapsul, atau pil.** Semua sudut memakai squircle dari skala `TemaSiam` (12/16/24/32). `LiquidOval`, `StadiumBorder`, dan `borderRadius` ≥ setengah tinggi elemen tidak dipakai |
| **NF-UI-10** | Tinggi bilah atas kaca wajib dilaporkan ke `Scaffold` **termasuk inset status bar** (pakai `bilahKacaSiam`), supaya isi bilah tidak terjepit ke atas |
| **NF-UI-11** | Isi bilah atas wajib sejajar tepi kartu (padding horizontal 20 dp), permukaan bilah selalu tampil (bukan transparan penuh), dan `LiquidGlassWidgets.wrap()` wajib mengisi `brightnessResolver: Theme.maybeBrightnessOf` |

### 5.4.7 Aksesibilitas

| ID | Kebutuhan |
|---|---|
| **NF-A11Y-01** | Seluruh elemen dapat dijangkau pembaca layar; setiap ikon punya label |
| **NF-A11Y-02** | Ukuran teks mengikuti pengaturan sistem tanpa memotong tata letak |
| **NF-A11Y-03** | Rasio kontras teks utama ≥ 4,5:1, termasuk di atas permukaan kaca |
| **NF-A11Y-04** | Sasaran sentuh minimum 44×44 dp |

### 5.4.8 Lokalisasi dan Bahasa

| ID | Kebutuhan |
|---|---|
| **NF-LOC-01** | Seluruh teks antarmuka berbahasa Indonesia; tidak ada teks keras di dalam kode |
| **NF-LOC-02** | Format tanggal `dd MMMM yyyy`, angka memakai pemisah desimal koma |
| **NF-LOC-03** | Zona waktu `Asia/Makassar` sebagai acuan jadwal |

### 5.4.9 Keterpeliharaan

| ID | Kebutuhan |
|---|---|
| **NF-DEV-01** | `flutter analyze` bersih tanpa peringatan di setiap penggabungan |
| **NF-DEV-02** | `flutter test` hijau sebelum penggabungan ke cabang utama |
| **NF-DEV-03** | Satu rute satu berkas; berkas maksimum 300 baris tanpa alasan kuat |
| **NF-DEV-04** | Tidak ada kunci rahasia di dalam kode; seluruhnya lewat konfigurasi |

---

## 5.5 Batas Kapasitas yang Diakui

Bagian ini ditulis karena kejujuran lebih bernilai daripada klaim berlebihan.

| Yang diakui | Batas |
|---|---|
| Data | Diuji hingga ± 500 mata kuliah; di atas itu performa penyaringan belum diuji |
| Berkas | 10 MB per berkas; tidak ada unggah tersegmen |
| Sinkronisasi | Satu arah (unduh) untuk data baca-saja; tidak ada konflik dua arah |
| LMS | Baca berkas dan kirim tugas; tidak ada kuis, forum, atau diskusi |
| Notifikasi | Lokal saja; tidak ada pemberitahuan saat aplikasi tertutup sepenuhnya |

Menyatakan batas secara terbuka di depan dosen **menaikkan** kredibilitas sebuah blueprint, bukan menurunkannya.

## Bukti

- [x] `NF-PERF-01` (pembukaan aplikasi) dapat diukur pada modul lama
- [x] `NF-DATA-04` (idempotensi) terbukti pada modul Campus Report
- [ ] Seluruh `NF-PERF-*` baru — `[BELUM DIUKUR]`