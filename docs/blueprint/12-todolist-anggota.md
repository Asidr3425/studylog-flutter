# To-Do List Pengerjaan Anggota Tim (SIAM Mobile)

Dokumen ini adalah panduan kerja praktis untuk **Hanif Ahmad, Andi Ahmad Harun Arrasyid, Syanov Nur Rahmat, dan Jud Son Phangestu** (masing-masing porsi 10%). Fondasi (`lib/core/`, `lib/data/siam_dummy_data.dart`, `lib/ui/komponen/komponen_siam.dart`) sudah disiapkan di branch `main`.

---

## Aturan Main Git & Coding (Wajib Semua Anggota)

1. **Branch sendiri:** Buat branch dari `siam`, contoh: `feat/hanif-jadwal`, `feat/andi-nilai`, `feat/syanof-ta`, `feat/einstain-pengaturan`.
2. **Jangan sentuh folder orang lain:** Kerjakan hanya di file/folder milik sendiri agar tidak bentrok saat merge.
3. **Aturan Import Flutter:**
   - Dalam 1 fitur & dekat (`0–1` tingkat `../`): pakai relative import.
   - Keluar fitur atau naik `≥ 2` tingkat (`../../` ke atas): pakai `package:studylog_flutter/...`.
4. **Aturan UI Liquid Glass iOS 26:**
   - Bungkus body dengan `LatarSiam(...)`.
   - Bilah atas pakai `bilahKacaSiam(context, judul: '...')` (`extendBodyBehindAppBar: true`). **Jangan `GlassAppBar` atau `BilahAtasSiam` langsung** — tinggi bilah yang dilaporkan ke `Scaffold` jadi salah, isi bilah terjepit ke atas, dan tombol kembali tampak *offset* (`NF-UI-10`, `NF-UI-11`).
   - Jangan mengatur `padding` bilah sendiri; bawaannya sudah rata tepi kartu (20 dp).
   - Jarak isi layar pakai `TemaSiam.paddingIsi(context)`.
   - Pakai `KartuKacaSiam` **maksimal 1 kali** per layar (untuk ringkasan/hero).
   - Item daftar pakai `KartuDaftarSiam` (dilarang menumpuk kaca di atas kaca).
   - Bottom sheet detail pakai `bukaLembarSiam(...)`.
   - **Dilarang bentuk oval/kapsul/pil (`NF-UI-09`):** tombol dan segmen wajib diberi `shape: BentukSiam.kontrol`, `GlassIconButton` wajib `roundedSquare`, lencana/pil pakai `BentukSiam.radiusLencana`. Alasannya: bentuk bawaan paket itu kapsul dan itu yang bikin tampilan kelihatan bukan iOS 26.
   - Empat keadaan wajib ada (`NF-UI-08`): `KeadaanKosongSiam`, `KerangkaMemuatSiam`, `KeadaanGalatSiam`, `PenandaSinkronSiam`.
   - Umpan balik aksi pakai `ToastSiam`, bukan `SnackBar` Material.
5. **Sebelum Push & Buka PR ke `siam`:** Wajib jalankan `flutter analyze` (0 issue) dan `flutter test` (semua hijau).

---

## 1. Hanif (10%) — Jadwal & Kalender Akademik
- **File target:** `lib/ui/layar/jadwal/jadwal_kalender_page.dart`
- **Sumber data:** `SiamDummyData.penawaranKrs` (atau `KrsViewModel.dipilih`), `SiamDummyData.jadwalUjian`, `SiamDummyData.kalenderAkademik`.
- **To-Do:**
  - [ ] Buat 3 tab/segmen di atas (`Jadwal Kuliah`, `Jadwal Ujian`, `Kalender`).
  - [ ] **Jadwal Kuliah:** Kelompokkan per hari (Senin–Jumat), tampilkan jam, ruang, dan dosen dengan `KartuDaftarSiam`.
  - [ ] **Jadwal Ujian:** Tampilkan daftar UTS/UAS dari `SiamDummyData.jadwalUjian` lengkap dengan tanggal, jam, ruang, dan pengawas.
  - [ ] **Kalender Akademik:** Tampilkan agenda dari `SiamDummyData.kalenderAkademik` beserta badge kategori (`KRS`, `Ujian`, `Libur`, `Akademik`).
  - [ ] Tambahkan `bukaLembarSiam` saat salah satu jadwal/agenda diklik untuk melihat detail.

---

## 2. Andi (10%) — Lihat KRS, Lihat KHS & Rekap Nilai
- **File target:** `lib/ui/layar/nilai/nilai_khs_page.dart`
- **Sumber data:** `KrsViewModel` (untuk KRS aktif), `SiamDummyData.riwayatNilai`, `SiamDummyData.ipk`, `SiamDummyData.sksDitempuh`, `AturanAkademik.targetSksLulus`.
- **To-Do:**
  - [ ] Buat 3 tab/segmen (`Lihat KRS`, `Lihat KHS`, `Rekap Nilai`).
  - [ ] **Lihat KRS:** Baca `context.watch<KrsViewModel>()`, tampilkan status KRS (`Draft`/`Diajukan`/`Disetujui`), total SKS, dan daftar MK yang diambil.
  - [ ] **Lihat KHS:** Tambahkan pemilih semester (Semester 1–4) dan hitung IPS semester tersebut dari `SiamDummyData.riwayatNilai`.
  - [ ] **Rekap Nilai:** Tampilkan `KartuKacaSiam` berisi IPK kumulatif (`SiamDummyData.ipk`) dan progres SKS (`92/144`), diikuti daftar seluruh nilai MK.

---

## 3. Syanof (10%) — KKP, KKN & Skripsi
- **File target:** `lib/ui/layar/tugas_akhir/tugas_akhir_page.dart`
- **Sumber data:** `SiamDummyData.tugasAkhir`, `SiamDummyData.sksDitempuh`, `AturanAkademik.minSksKkp`, `minSksKkn`, `minSksSkripsi`.
- **To-Do:**
  - [ ] Tampilkan `KartuKacaSiam` ringkasan SKS ditempuh saat ini (`92 SKS`) vs syarat masing-masing program.
  - [ ] Tampilkan 3 kartu program (**KKP**, **KKN**, **Skripsi**) dari `SiamDummyData.tugasAkhir` dengan indikator memenuhi syarat / belum.
  - [ ] Saat kartu diklik, buka `bukaLembarSiam` berisi detail judul, dosen pembimbing, jumlah bimbingan, dan tombol simulasi pengajuan (jika syarat SKS terpenuhi).

---

## 4. Jud Son Phangestu (10%) — Pengaturan In-App & Pemeliharaan Modul Lama
- **File target:** `lib/ui/layar/pengaturan/pengaturan_page.dart`
- **Sumber data:** `SiamDummyData.mahasiswa`.
- **To-Do:**
  - [ ] Tampilkan `KartuKacaSiam` profil singkat mahasiswa (Nama, NIM, Prodi, Dosen Wali).
  - [ ] Tambahkan pengaturan **Mode Tampilan** (Ikuti Sistem / Terang / Gelap) dan **Info Penyimpanan Lokal** (ringkasan cache & tombol bersihkan cache dummy).
  - [ ] Tambahkan bagian **Tentang Aplikasi** (SIAM Mobile v0.1, Universitas Mulia, daftar anggota tim).
  - [ ] Pastikan akses ke modul lama (`DaftarPage` Catatan Kuliah & `LaporanFasilitasPage` Campus Report) tetap berjalan normal tanpa error setelah UI remake.
