# Kumi — Panduan Kerja Stitch → Figma

**Versi:** 2.0
**Target:** Wireframe, mockup, dan prototype Kumi MVP v1.0
**Estimasi:** 5 hari kerja
**Acuan desain:** [`05-ui-ux-wireframe.md`](./05-ui-ux-wireframe.md)
**Sumber kebenaran:** aplikasi Flutter di `lib/`

> **Perubahan v2.0**
> 1. Achievement **bukan** layar terpisah. Grid ada di Profile, detailnya bottom sheet — sama dengan `lib/features/profile/presentation/profile_screen.dart`.
> 2. Setiap prompt kini **mandiri**: sudah berisi gaya, layout, dan copy. Tidak ada placeholder yang harus diisi manual.
> 3. Semua bagian merujuk ke **satu tabel inventaris** di §1.2, sehingga jumlah layar tidak lagi berbeda-beda antar-bagian.

---

## 1. Ringkasan

### 1.1 Peran alat

| Artefak | Dibuat di | Sumber |
|---|---|---|
| Wireframe (lo-fi) | Figma | ASCII di `05-ui-ux-wireframe.md` §4–§8 |
| Mockup (hi-fi) | Stitch → Figma | Prompt P0–P8 di §3 |
| Prototype (klik) | Figma | Frame mockup + overlay + smart animate |
| Handoff | Figma | Nama komponen = nama widget Flutter |

### 1.2 Inventaris kanonik

Ini daftar **frame inti**. Frame interaktif tambahan (`M5`, `M6`, `ST5`–`ST9`, `SB1`) ada di [`08-stitch-interaction-prompts.md`](./08-stitch-interaction-prompts.md) §2.

| Kode | Nama | Jenis | Prompt | Frame Figma |
|---|---|---|---|---|
| `S1` | Splash | Layar | P1 | 1 |
| `S2` | Login | Layar | P2 | 1 |
| `S3` | Home | Layar | P3 | 1 |
| `S4` | Tasks | Layar | P4 | 1 |
| `S5` | Profile | Layar | P6 | 1 |
| `M1` | Form tugas | Modal bottom sheet | P5 | 1 |
| `M2` | Edit nama | Dialog | P8 | 1 |
| `M3` | Detail badge | Bottom sheet | P8 | 1 |
| `M4` | Menu tugas | Popup menu | P8 | 1 |
| `D1` | Hapus tugas | Dialog | P8 | 1 |
| `D2` | Logout | Dialog | P8 | 1 |
| `ST1` | Home loading | State | P7 | 1 |
| `ST2` | Tasks empty | State | P7 | 1 |
| `ST3` | Home error | State | P7 | 1 |
| `ST4` | Home offline | State (opsional) | P7 | 1 |

**Total: 15 frame inti (14 wajib + 1 opsional `ST4`) + 1 style sheet.** Delapan frame interaktif tambahan ada di `08` §2.

Catatan penting:

- **Achievement bukan layar.** Grid 3 kolom ada di dalam `S5`, dan tap badge membuka `M3`.
- `ST4` opsional karena mode offline belum diimplementasikan di aplikasi. Kalau waktu mepet, lewati dan hapus dari DoD.
- Rute aplikasi hanya `/`, `/login`, `/home`, `/tasks`, `/profile` (`lib/main.dart`).

### 1.3 Aturan yang tidak boleh dilanggar

1. Stitch **tidak** dipakai untuk wireframe. Output-nya selalu mockup jadi.
2. Semua layar di-generate dalam **satu project Stitch** agar gaya terbawa.
3. Maksimal **2 putaran revisi** per layar. Sisanya diperbaiki di Figma.
4. Halaman `90 Stitch Import` hanya arsip. Jangan bekerja di sana.
5. Mockup tidak boleh menjanjikan hal yang tidak ada di aplikasi Flutter.
6. Prompt P0–P8 **sudah lengkap**. Jangan menambahkan blok gaya atau catatan lain saat copy-paste.
7. State interaktif (pressed, focus, error) dan koneksi prototype **tidak** dibuat di Stitch. Semua dibuat di Figma (§4.5, §4.6).

---

## 2. Persiapan File Figma (30 menit, Hari 1)

Buat satu file: **`Kumi — UI/UX v1.0`**.

### 2.1 Struktur halaman

```
00 Cover & Info      → judul, versi, nama tim, link prototype
01 Flow              → diagram alur + anotasi panah
02 Wireframe         → lo-fi grayscale, beranotasi
03 Mockup            → semua frame + koneksi prototype
04 Components        → variables, text styles, component set
90 Stitch Import     → arsip hasil Stitch (jangan dipakai kerja)
```

### 2.2 Variables — Color

Buat di `04 Components`, koleksi **`Kumi / Color`**:

| Nama variable | Nilai | Alias kode |
|---|---|---|
| `kumi/primary` | `#E07A3F` | `AppColors.primary` |
| `kumi/primary-dark` | `#B85E2A` | `AppColors.primaryDark` |
| `kumi/secondary` | `#2F4858` | `AppColors.secondary` |
| `kumi/surface` | `#FFF8F2` | `AppColors.surface` |
| `kumi/surface-alt` | `#FFFFFF` | `AppColors.surfaceAlt` |
| `kumi/accent` | `#5FA88A` | `AppColors.accent` |
| `kumi/warning` | `#D9A441` | `AppColors.warning` |
| `kumi/danger` | `#C7524A` | `AppColors.danger` |
| `kumi/muted` | `#8A8F94` | `AppColors.muted` |
| `kumi/fox-cream` | `#FFF3E6` | `AppColors.foxCream` |

### 2.3 Variables — Number

Koleksi **`Kumi / Spacing`**: `4 / 8 / 12 / 16 / 24 / 32`, plus `screen-padding = 20`.
Koleksi **`Kumi / Radius`**: `card = 16`, `button = 14`, `pill = 999`.

### 2.4 Text styles

Delapan style ini menutup semua teks di semua frame.

| Style | Size | Weight | Line height | Dipakai di |
|---|---|---|---|---|
| `Display/Streak` | 40 | Bold | 1.1 | Angka stat card |
| `H1/Screen` | 24 | Bold | 1.25 | Judul layar, headline Login |
| `Title/Large` | 22 | Bold | 1.3 | Greeting Home, nama Profile |
| `H2/Card` | 18 | SemiBold | 1.3 | Judul kartu/seksi |
| `Body/Default` | 14 | Regular | 1.45 | Teks utama |
| `Caption/Meta` | 12 | Regular | 1.3 | Metadata, email |
| `Bubble/Speech` | 15 | Medium | 1.35 | Speech bubble |
| `Wordmark` | 28 | Bold | 1.1 | Teks "KUMI" di Splash |

### 2.5 Frame dasar

- Ukuran: **390 × 844** untuk semua frame.
- Safe area atas 47, bawah 34.
- Padding horizontal **20**.
- Grid: 4 kolom, gutter 16, margin 20 (opsional).

---

## 3. Prompt Stitch

### 3.1 Cara pakai

1. Buka Stitch, buat **satu project baru**, mode mobile.
2. Paste **P0**, tunggu selesai. Ini mengunci gaya.
3. Paste **P1 sampai P7 berurutan**, satu per satu. Tunggu tiap layar selesai sebelum lanjut.
4. Lanjut ke **I0–I13** di [`08-stitch-interaction-prompts.md`](./08-stitch-interaction-prompts.md) untuk overlay dan state interaktif. **Lewati P8** — P8 hanya versi cepat kalau kuota Stitch mepet.
5. Setiap blok sudah mandiri. **Jangan menambah atau menggabungkan** teks dari blok lain.
6. Kalau hasil melenceng, revisi dengan kalimat di §3.12. Maksimal 2 revisi per layar.
7. Ekspor ke Figma setelah semua selesai, bukan di tengah jalan.
8. Stitch hanya menghasilkan state **default**. State pressed, focus, error, dan koneksi antar-frame dibuat di Figma (§4.5 dan §4.6).

### 3.2 P0 — Style Sheet

```
Design a UI style guide sheet for a mobile app called "Kumi", a warm daily companion app for students and young workers. Mobile portrait 390x844, Material 3, light theme only. Flat vector style, no stock photos, no 3D, no neon, no gradients.

Colors: primary #E07A3F, primary-dark #B85E2A, text #2F4858, background #FFF8F2, card #FFFFFF, success #5FA88A, warning #D9A441, danger #C7524A, muted #8A8F94, fox cream #FFF3E6.

Typography: Plus Jakarta Sans. Display 40 bold, H1 24 bold, Title 22 bold, H2 18 semibold, Body 14 regular, Caption 12 regular.

Spacing scale: 4, 8, 12, 16, 24, 32. Screen padding 20.
Radius: cards 16, buttons 14, chips fully rounded. Minimum touch target 48dp.

Show in one vertical sheet, each section labeled in English:
1. Color swatches with hex labels.
2. Typography scale with sample text.
3. Spacing blocks.
4. Radius examples.
5. Core components: primary button "Simpan", secondary button "Batal", text field with label "Judul", selected chip "Semua", unselected chip "Selesai", task card, stat card, earned achievement tile, locked achievement tile.

Background #FFF8F2. All UI copy in Bahasa Indonesia.
```

### 3.3 P1 — Splash (`S1`)

```
Design the Splash screen of "Kumi", a warm daily companion app.

Style: mobile 390x844, Material 3, light theme, calm and warm. Primary #E07A3F, text #2F4858, background #FFF8F2, muted #8A8F94, fox cream #FFF3E6. Font Plus Jakarta Sans. All copy in Bahasa Indonesia.

Layout, centered from top to bottom:
- Rounded placeholder area 120x120, background #FFF3E6, with the label "MASCOT" centered in muted color. Do not draw an animal.
- Wordmark "KUMI" 28 bold, color #2F4858, letter spacing 2.
- Tagline "Teman kecil untuk harimu" 14 regular, color #8A8F94.
- Three small dots near the bottom as a loading indicator: first dot #E07A3F, the other two #8A8F94.

No buttons, no input fields, no navigation bar.
```

### 3.4 P2 — Login (`S2`)

```
Design the Login screen of "Kumi", a warm daily companion app.

Style: mobile 390x844, Material 3, light theme, calm and warm. Primary #E07A3F, text #2F4858, background #FFF8F2, card #FFFFFF, muted #8A8F94, fox cream #FFF3E6. Font Plus Jakarta Sans. All copy in Bahasa Indonesia.

Layout, centered vertically:
- Rounded placeholder area 160x160, background #FFF3E6, with the label "MASCOT" centered in muted color. Do not draw an animal.
- Headline "Halo, aku Kumi!" 24 bold, color #2F4858.
- Two-line body text "Aku bantu kamu mengatur hari jadi lebih ringan." 14 regular, color #8A8F94.
- Full-width button, height 52, radius 14, white background, 1dp border #2F4858. Inside: the official Google "G" logo on the left and the text "Lanjutkan dengan Google" 16 semibold, color #2F4858.
- Small legal text below, 12 regular, color #8A8F94: "Dengan masuk, kamu setuju pada Ketentuan Layanan."

No email field. No password field. No sign-up form. No social buttons other than Google.
```

### 3.5 P3 — Home (`S3`)

```
Design the Home screen of "Kumi", a warm daily companion app.

Style: mobile 390x844, Material 3, light theme, calm and warm. Primary #E07A3F, text #2F4858, background #FFF8F2, card #FFFFFF, accent #5FA88A, warning #D9A441, muted #8A8F94, fox cream #FFF3E6. Cards radius 16, padding 20. Font Plus Jakarta Sans. All copy in Bahasa Indonesia.

Layout, top to bottom:
- Header row: on the left, greeting "Hai, Rani" 22 bold with the date "Senin, 19 Oktober" 12 regular muted below it. On the right, a circular avatar 36dp with cream background and the initial "R" in primary color.
- Mascot card, full width, radius 16, background #FFF3E6. Inside: a 140x140 placeholder labeled "MASCOT" centered (do not draw an animal), and below it a speech bubble with the text "Halo! Ada 2 tugas menunggumu hari ini." 15 medium, maximum 3 lines.
- Progress row: label "Hari ini" 14 semibold on the left, "2 / 5" 14 semibold on the right. Below it a rounded progress bar 8dp tall, 40% filled in #E07A3F, track #EADFD6.
- Section row: title "Jadwal berikutnya" 18 bold on the left, text button "Lihat semua" 14 in primary color on the right.
- A card with 3 task rows separated by thin dividers:
  1. empty circle + "09.00" + "Kuis Mobile"
  2. empty circle + "15.00" + "Revisi Bab 3"
  3. filled check circle + "08.40" + "Baca jurnal" with strikethrough and muted text
- Bottom navigation bar with 3 items: "Home" active in primary, "Tugas", "Profil". Icons above labels.
```

### 3.6 P4 — Tasks (`S4`)

```
Design the Tasks screen of "Kumi", a warm daily companion app.

Style: mobile 390x844, Material 3, light theme, calm and warm. Primary #E07A3F, text #2F4858, background #FFF8F2, card #FFFFFF, accent #5FA88A, warning #D9A441, danger #C7524A, muted #8A8F94. Cards radius 16, buttons 14, chips pill, padding 20. Font Plus Jakarta Sans. All copy in Bahasa Indonesia.

Layout, top to bottom:
- Screen title "Tugas" 24 bold.
- Date selector card, radius 16, white: left chevron, centered text "19 Okt 2026" 14 semibold, right chevron.
- Filter chips row: "Semua" selected (primary filled, white text), "Belum" and "Selesai" unselected (white with 1dp border #2F4858 at 15% opacity).
- Group header "BELUM SELESAI (3)" 12 semibold uppercase, muted.
- Three task cards, radius 16, white, 1dp light border:
  1. empty circle + "Revisi Bab 3" 16 semibold + meta "15.00 · 2 jam lagi" in #D9A441 + vertical three-dot menu on the right.
  2. empty circle + "Kuis Mobile" 16 semibold + meta "09.00 · Terlambat" in #C7524A.
  3. empty circle + "Laporan Praktikum" 16 semibold + meta "20.00" in muted.
- Group header "SELESAI (1)" 12 semibold uppercase, muted.
- One completed card: filled check circle + "Baca jurnal" 16 semibold with strikethrough and muted color + meta "08.40".
- Floating action button, circular, 56dp, primary color, white plus icon, bottom right above the navigation bar.
- Bottom navigation bar with "Tugas" active.
```

### 3.7 P5 — Form tugas (`M1`)

```
Design a task creation form as a modal bottom sheet over a dimmed Tasks screen, for the app "Kumi".

Style: mobile 390x844, Material 3, light theme, calm and warm. Primary #E07A3F, text #2F4858, background #FFF8F2, card #FFFFFF, muted #8A8F94. Inputs radius 12, button radius 14, padding 20. Font Plus Jakarta Sans. All copy in Bahasa Indonesia.

Sheet content, top to bottom:
- Drag handle centered at the top.
- Title "Tugas baru" 24 bold.
- Label "Judul *" 14 semibold, then a filled input containing "Belajar Statistik".
- Label "Deskripsi" 14 semibold, then a taller multiline input, empty, about 100dp tall.
- Label "Tenggat *" 14 semibold, then a filled input showing "19 Okt 2026, 21.00" with a calendar icon on the right.
- Label "Pengingat" 14 semibold, then 3 chips: "Tidak" selected, "15 mnt", "30 mnt".
- Full-width primary button "Simpan", height 52, radius 14, background #E07A3F, white 16 semibold text.

The sheet has radius 24 on the top corners only. Dimmed scrim behind it. No email, no password, no priority field, no category field.
```

> `M1` ini adalah **mode buat** (judul "Tugas baru", isian contoh "Belajar Statistik"). Untuk **mode edit**, buat variant `M1` di Figma dengan judul "Edit tugas" dan isian dari tugas yang diketuk — jangan generate ulang di Stitch. Setelah "Simpan" berhasil, layar tujuan adalah `ST9` di [`08`](./08-stitch-interaction-prompts.md).

### 3.8 P6 — Profile (`S5`)

```
Design the Profile screen of "Kumi", a warm daily companion app.

Style: mobile 390x844, Material 3, light theme, calm and warm. Primary #E07A3F, text #2F4858, background #FFF8F2, card #FFFFFF, accent #5FA88A, muted #8A8F94, fox cream #FFF3E6. Cards radius 16, padding 20. Font Plus Jakarta Sans. All copy in Bahasa Indonesia.

Layout, top to bottom:
- Screen title "Profil" 24 bold.
- Centered avatar 88dp, cream background, initial "R" 28 bold in primary color. No photo.
- Name "Rani Putri" 22 bold, centered.
- Email "rani@example.com" 12 regular, centered, muted.
- Centered text button "Edit nama" 14, primary color.
- Two stat cards side by side, equal width, radius 16, white: left shows "4" in 40 bold with label "Streak"; right shows "18" in 40 bold with label "Selesai".
- Section row: title "Achievement" 18 bold on the left, "3 / 6" 14 semibold muted on the right.
- A 3-column grid of 6 achievement tiles, radius 16, nearly square:
  1. "Langkah Pertama" — earned: cream background, primary medal icon, name 12 semibold.
  2. "Produktif" — earned: cream background, primary medal icon, name 12 semibold.
  3. "Sangat Produktif" — locked: white background, muted lock icon, muted name.
  4. "Tiga Hari" — earned: cream background, primary fire icon, name 12 semibold.
  5. "Seminggu Konsisten" — locked: white background, muted lock icon, muted name.
  6. "Sebulan Penuh" — locked: white background, muted lock icon, muted name.
- Full-width outlined button "Keluar", height 52, danger color #C7524A, 1dp danger border.
- Bottom navigation bar with "Profil" active.

This is a single Profile screen. Do not create a separate Achievements screen and do not add a back arrow.
```

### 3.9 P7 — State (`ST1`–`ST4`)

```
Create 4 mobile frames side by side, each 390x844, for the app "Kumi". Label each frame in English above it.

Style: mobile 390x844, Material 3, light theme, calm and warm. Primary #E07A3F, text #2F4858, background #FFF8F2, card #FFFFFF, warning #D9A441, muted #8A8F94, fox cream #FFF3E6. Cards radius 16, padding 20. Font Plus Jakarta Sans. All UI copy in Bahasa Indonesia.

Frame 1 — "Home loading": skeleton placeholders only. Gray rounded blocks for the mascot card, the progress bar, and 3 task rows. No real text.

Frame 2 — "Tasks empty": a 160x160 placeholder labeled "MASCOT" (do not draw an animal), headline "Tidak ada tugas" 18 bold, body "Tambahkan tugas untuk tanggal ini." 14 muted, and a primary button "Tambah tugas".

Frame 3 — "Home error": the normal Home layout, with an inline error card near the top: small warning icon, text "Gagal memuat. Coba lagi." 14, and a text button "Coba lagi" in primary color.

Frame 4 — "Home offline": the normal Home layout, plus a thin banner at the top of the content area with muted background and the text "Mode offline" 12.
```

### 3.10 P8 — Overlay (versi cepat)

> Versi gabungan untuk hemat kuota. Untuk hasil lebih rapi, generate satu per satu memakai **I1–I6** di [`08-stitch-interaction-prompts.md`](./08-stitch-interaction-prompts.md).

```
Create 5 mobile overlay states for the app "Kumi", each shown over a dimmed background, 390x844.

Style: mobile 390x844, Material 3, light theme, calm and warm. Primary #E07A3F, text #2F4858, background #FFF8F2, card #FFFFFF, danger #C7524A, muted #8A8F94, fox cream #FFF3E6. Dialog radius 24, popup radius 12, padding 24. Font Plus Jakarta Sans. All copy in Bahasa Indonesia.

1. Edit name dialog: title "Edit nama" 22 bold, a filled input with label "Nama" containing "Rani Putri", and two buttons "Batal" (secondary) and "Simpan" (primary).
2. Badge detail bottom sheet: drag handle, a large primary medal icon, title "Langkah Pertama" 22 bold, description "Selesaikan tugas pertamamu" 14 muted centered, and a line "Diraih 12 Okt 2026" 12 semibold in #5FA88A. No button.
3. Task menu popup: a small white card radius 12 with a subtle shadow, anchored to a three-dot icon on a task card, containing two rows: "Edit" 14 in text color, and "Hapus" 14 in #C7524A.
4. Delete confirmation dialog: title "Hapus tugas ini?" 22 bold, body "\"Revisi Bab 3\" akan dihapus permanen." 14, buttons "Batal" (secondary) and "Hapus" (danger).
5. Logout confirmation dialog: title "Keluar dari Kumi?" 22 bold, body "Kamu perlu masuk kembali untuk melihat tugasmu." 14, buttons "Batal" (secondary) and "Keluar" (danger).
```

### 3.11 Tabel Copy UI

Gunakan persis string ini. Sumbernya `lib/`, jadi mockup dan aplikasi tidak berbeda.

| Layar | String |
|---|---|
| Splash | `KUMI` · `Teman kecil untuk harimu` |
| Login | `Halo, aku Kumi!` · `Aku bantu kamu mengatur hari jadi lebih ringan.` · `Lanjutkan dengan Google` · `Dengan masuk, kamu setuju pada Ketentuan Layanan.` |
| Home | `Hai, Rani` · `Senin, 19 Oktober` · `Hari ini` · `2 / 5` · `Jadwal berikutnya` · `Lihat semua` |
| Navigasi | `Home` · `Tugas` · `Profil` |
| Tasks | `Tugas` · `Semua` · `Belum` · `Selesai` · `BELUM SELESAI (3)` · `SELESAI (1)` · `2 jam lagi` · `Terlambat` |
| Form | `Tugas baru` · `Judul *` · `Deskripsi` · `Tenggat *` · `Pengingat` · `Tidak` · `15 mnt` · `30 mnt` · `Simpan` |
| Validasi | `Judul wajib diisi` · `Tenggat sudah lewat` |
| Profil | `Profil` · `Rani Putri` · `rani@example.com` · `Edit nama` · `Streak` · `Selesai` · `Achievement` · `3 / 6` · `Keluar` |
| Badge | `Langkah Pertama` · `Produktif` · `Sangat Produktif` · `Tiga Hari` · `Seminggu Konsisten` · `Sebulan Penuh` |
| Dialog | `Hapus tugas ini?` · `"Revisi Bab 3" akan dihapus permanen.` · `Keluar dari Kumi?` · `Kamu perlu masuk kembali untuk melihat tugasmu.` · `Batal` · `Hapus` · `Keluar` |
| Empty | `Tidak ada tugas` · `Tambahkan tugas untuk tanggal ini.` · `Tambah tugas` · `Belum ada tugas hari ini` · `Belum ada badge` · `Selesaikan tugas pertamamu untuk membuka badge.` |
| Bubble | `Halo! Ada 2 tugas menunggumu hari ini.` · `Yeay! Satu tugas selesai. Aku bangga sama kamu!` |

### 3.12 Kalimat Perbaikan Cepat

| Masalah | Prompt revisi |
|---|---|
| Warna meleset | `Change the primary color to exactly #E07A3F everywhere. Background must be exactly #FFF8F2.` |
| Terlalu ramai | `Simplify. Remove all decorative elements. Keep only the elements I listed.` |
| Ada field email/password | `Remove every email and password input. Only Google Sign-In exists.` |
| Spacing sempit | `Increase screen horizontal padding to 20 and spacing between sections to 24.` |
| Teks Inggris | `Translate all visible UI text to Bahasa Indonesia. Keep the same layout.` |
| Nav bar hilang | `Add a bottom navigation bar with exactly 3 items: Home, Tugas, Profil.` |
| Ada layar Achievements | `Remove the separate Achievements screen. Achievements are a grid inside Profile only.` |
| Maskot digambar | `Replace the mascot drawing with a 140x140 rounded placeholder labeled MASCOT.` |

### 3.13 Maskot Kumi

Stitch tidak bisa menggambar karakter custom. Jangan mengulang prompt untuk memaksa. Pakai placeholder, lalu tempel aset asli di Figma.

Aset SVG dibuat dari `_FoxPainter` di `lib/shared/widgets/kumi_mascot.dart`:

| File | Mood | Dipakai di |
|---|---|---|
| `docs/design/kumi-mascot-idle.svg` | mata titik | `S1`, `S2`, `S3` |
| `docs/design/kumi-mascot-happy.svg` | mata melengkung | Perayaan tugas selesai |
| `docs/design/kumi-mascot-sleepy.svg` | mata garis | `ST2` empty state |

Langkah:

1. Pastikan prompt memakai placeholder `MASCOT`, bukan permintaan menggambar rubah.
2. Import frame Stitch ke Figma.
3. Drag `kumi-mascot-idle.svg`, taruh di atas placeholder, lalu hapus placeholder.
4. Jadikan komponen `KumiMascot` dengan variant `state = idle / happy / sleepy`.
5. Ganti semua placeholder `MASCOT` dengan instance komponen.

Catatan: implementasi Flutter hanya menggambar **kepala** rubah, bukan tubuh duduk. SVG mengikuti implementasi.

---

## 4. Import ke Figma

### 4.1 Langkah import

1. Di Stitch, pilih frame → **Copy to Figma**.
2. Paste ke halaman **`90 Stitch Import`**. Beri nama sesuai kode: `S1-Splash`, `S2-Login`, `S3-Home`, `S4-Tasks`, `S5-Profile`, `M1-Form`, `M2`, `M3`, `M4`, `D1`, `D2`, `ST1`–`ST4`. Frame dari `08` memakai nama di `08` §5.4.
3. **Jangan** mengerjakan apa pun di halaman ini.

### 4.2 Strategi per frame

| Frame | Strategi | Alasan |
|---|---|---|
| `S3` Home, `S4` Tasks, `M1` Form | **Gambar ulang** dengan auto-layout | Banyak elemen berulang, wajib jadi komponen |
| `S1` Splash, `S2` Login, `S5` Profile | **Rapikan langsung** hasil import | Struktur sederhana |
| `M2`–`M6`, `D1`, `D2`, `ST1`–`ST9` | **Gambar ulang** | Ukurannya kecil, lebih cepat dibuat sendiri |

### 4.3 Urutan pembersihan per frame

1. Set frame ke **390 × 844**, hapus background ganda.
2. Ganti semua fill warna dengan **Variables** (`Select all with same fill` → assign variable).
3. Terapkan **Text styles** ke semua teks.
4. Ganti elemen berulang dengan **instance komponen**.
5. Aktifkan **Auto layout** pada header, daftar, dan kartu.
6. Cek padding horizontal 20 dan jarak antar-section 24.
7. Bandingkan dengan screenshot aplikasi Flutter di 390 × 844.

### 4.4 Komponen wajib (page `04 Components`)

Nama harus sama dengan tabel komponen di `05-ui-ux-wireframe.md` §10.

| Komponen | Variants |
|---|---|
| `KumiMascot` | `state = idle / happy / sleepy` |
| `KumiSpeechBubble` | `visible = true / false` |
| `TaskCard` | `status = default / done / overdue`, `menu = false / true` |
| `DailyProgressBar` | `value = 0 / 40 / 100` |
| `StatCard` | `type = streak / completed` |
| `AchievementTile` | `state = earned / locked` |
| `EmptyState` | `context = home / tasks` |
| `ErrorRetry` | `inline = true` |
| `KumiButton` | `variant = primary / secondary / danger`, `state = default / loading / disabled` |
| `KumiInput` | `state = default / focus / error` |
| `KumiChip` | `selected = true / false` |
| `KumiBottomNav` | `active = home / tasks / profile` |

### 4.5 State interaktif (pressed, focus, error)

Stitch hanya menghasilkan state **default**. Semua state di bawah ini dibuat di Figma sebagai variant, bukan di Stitch.

| Komponen | State | Visual | Durasi |
|---|---|---|---|
| `KumiButton` primary | pressed | fill `kumi/primary-dark` `#B85E2A`, teks putih | 100 ms |
| `KumiButton` secondary | pressed | fill `kumi/fox-cream` `#FFF3E6`, border tetap | 100 ms |
| `KumiButton` danger | pressed | fill `kumi/danger` opacity 90% | 100 ms |
| `KumiButton` semua | loading | spinner putih 20dp menggantikan label, lebar tetap | — |
| `KumiButton` semua | disabled | opacity 40% | — |
| Tombol teks (`Edit nama`, `Lihat semua`, `Coba lagi`) | pressed | teks `kumi/primary-dark` | 100 ms |
| `KumiInput` | focus | border `kumi/primary` 2dp, label primary | 150 ms |
| `KumiInput` | error | border `kumi/danger` 2dp, helper text danger | — |
| `KumiChip` | pressed | border dan teks `kumi/primary` | 100 ms |
| `KumiChip` | selected | fill `kumi/primary`, teks putih | 150 ms |
| `TaskCard` | pressed | fill `kumi/surface` `#FFF8F2` | 100 ms |
| Checkbox tugas | checked | fill `kumi/primary`, ikon centang putih | 150 ms |
| `AchievementTile` | pressed | fill `kumi/fox-cream` | 100 ms |
| `KumiBottomNav` item | pressed | ikon dan label `kumi/primary-dark` | 100 ms |
| `KumiBottomNav` item | active | ikon dan label `kumi/primary` | 150 ms |
| FAB | pressed | fill `kumi/primary-dark`, scale 0.96 | 100 ms |
| `KumiMascot` | pressed | scale 0.94 | 80 ms |

Cara memasang di Figma:

1. Buat variant `state = default / pressed / loading / disabled` pada setiap komponen.
2. Di frame prototype, tambahkan interaksi **While pressing** → `Change to` variant `pressed`.
3. Jangan membuat frame layar terpisah untuk pressed state. Cukup variant.

### 4.6 Peta koneksi prototype

Gunakan tabel ini saat menyambungkan frame di Hari 4. Kolom "Aksi" adalah jenis interaksi Figma.

| No | Elemen | Trigger | Aksi | Tujuan / Perubahan | Animasi |
|---|---|---|---|---|---|
| 1 | `S1` Splash | After delay 1200 ms | Navigate | `S2` Login | Instant |
| 2 | Tombol Google | While pressing | Change to | `KumiButton` pressed | 100 ms |
| 3 | Tombol Google | On click | Navigate | `S3` Home | Smart Animate 250 ms |
| 4 | Bottom nav | On click | Navigate | `S3` / `S4` / `S5` | Smart Animate 250 ms |
| 5 | `S3` "Lihat semua" | On click | Navigate | `S4` Tasks | Smart Animate 250 ms |
| 6 | `S3` item jadwal | On click | Open overlay | `M1` Form (mode edit) | Move in 250 ms |
| 7 | `S4` FAB | While pressing | Change to | FAB pressed | 100 ms |
| 8 | `S4` FAB | On click | Open overlay | `M1` Form | Move in 250 ms |
| 9 | `M1` "Simpan" (valid) | On click | Close overlay + Change to | `ST9` Tasks setelah tugas dibuat | Smart Animate 250 ms |
| 10 | `M1` "Batal" / drag down | On click | Close overlay | `S4` | Move out 200 ms |
| 11 | Checkbox tugas | On click | Change to | `TaskCard` done + checkbox checked | Smart Animate 200 ms |
| 12 | Checkbox tugas | On click | Change to | `DailyProgressBar` 40 → 60 | Smart Animate 400 ms |
| 13 | Maskot | While pressing | Change to | `KumiMascot` pressed | 80 ms |
| 14 | Maskot | On click | Change to | `KumiMascot` happy + bubble visible | Smart Animate 200 ms |
| 15 | Bubble | After delay 6000 ms | Change to | bubble hidden | Fade 200 ms |

Interaksi overlay (Edit nama, Logout, badge, menu tugas, hapus, date picker, badge baru, filter, tugas baru) ada di [`08-stitch-interaction-prompts.md`](./08-stitch-interaction-prompts.md) §4, baris A1–A23.

Pengaturan overlay (berlaku untuk `M1`–`M6`, `D1`, `D2`; detail di `08` §5.1):

- Position: **Manual**, bottom center untuk sheet, center untuk dialog.
- Background: scrim hitam 40%.
- **Close when clicking outside**: aktif.
- Overlay tidak boleh menutupi seluruh layar tanpa jalan keluar.

Catatan: Figma tidak bisa mengubah teks di dalam instance secara dinamis. Untuk perubahan seperti nama setelah "Simpan", gunakan dua variant `S5` (sebelum/sesudah), bukan mencoba mengedit teks lewat prototype.

---

## 5. Checklist Harian

### Hari 1 — Setup & Wireframe

**Target:** file Figma siap + 5 layar + 1 modal wireframe beranotasi.

- [ ] Buat file `Kumi — UI/UX v1.0` dan 6 halaman (00–04, 90).
- [ ] Isi halaman `00 Cover`: judul, versi, anggota tim, link prototype (kosong dulu).
- [ ] Buat koleksi variable `Kumi / Color` (10 item).
- [ ] Buat koleksi variable `Kumi / Spacing` dan `Kumi / Radius`.
- [ ] Buat 8 text style sesuai §2.4.
- [ ] Buat frame master 390 × 844 dengan safe area.
- [ ] Wireframe lo-fi `S1` Splash.
- [ ] Wireframe lo-fi `S2` Login.
- [ ] Wireframe lo-fi `S3` Home.
- [ ] Wireframe lo-fi `S4` Tasks.
- [ ] Wireframe lo-fi `M1` Form (modal).
- [ ] Wireframe lo-fi `S5` Profile, termasuk grid Achievement di dalamnya.
- [ ] Semua wireframe grayscale, tanpa foto, tanpa warna brand.
- [ ] Tambahkan anotasi bernomor: aksi → hasil (ambil dari §6.4 dan §7.4 dokumen `05`).
- [ ] Buat halaman `01 Flow`: tempel diagram dari §3 dan hubungkan dengan panah.
- [ ] Cek: tidak ada frame Achievement terpisah.

**Selesai bila:** 6 frame wireframe ada, alurnya menyambung, dan Achievement hanya muncul di dalam Profile.

### Hari 2 — Generate Mockup di Stitch

**Target:** 15 frame inti + 8 frame interaktif tambahan (`08`) ter-generate.

- [ ] Buat project Stitch baru, mode mobile.
- [ ] Paste **P0** (style sheet).
- [ ] Paste **P1** (Splash).
- [ ] Paste **P2** (Login).
- [ ] Paste **P3** (Home).
- [ ] Paste **P4** (Tasks).
- [ ] Paste **P5** (Form).
- [ ] Paste **P6** (Profile).
- [ ] Paste **P7** (4 state).
- [ ] Paste **P8** (versi cepat overlay) **atau** lanjut ke **I0–I13** di `08` (disarankan).
- [ ] Pastikan tidak ada layar Achievements terpisah.
- [ ] Pastikan area maskot memakai placeholder `MASCOT`.
- [ ] Pastikan Login tidak punya field email/password.
- [ ] Review konsistensi: header, nav bar, radius, oranye, copy Indonesia.
- [ ] Pilih satu varian terbaik per frame, tandai sisanya `alt`.

**Selesai bila:** 15 frame inti dan 8 frame interaktif dari `08` ada, tidak ada duplikasi Achievement, dan tidak ada revisi besar yang tersisa.

### Hari 3 — Finalisasi Mockup di Figma

**Target:** mockup bersih, berbasis komponen, semua state ada.

- [ ] Import semua frame ke `90 Stitch Import` dengan nama berkode.
- [ ] Gambar ulang `S3` Home dengan auto-layout.
- [ ] Gambar ulang `S4` Tasks dengan auto-layout.
- [ ] Gambar ulang `M1` Form sebagai bottom sheet.
- [ ] Rapikan `S1`, `S2`, dan `S5`.
- [ ] Import 3 SVG dari `docs/design/` menjadi komponen `KumiMascot`.
- [ ] Ganti semua placeholder `MASCOT` dengan instance `KumiMascot`.
- [ ] Ganti semua fill ke Variables.
- [ ] Terapkan text styles ke seluruh teks.
- [ ] Buat `KumiButton`, `KumiInput`, `KumiChip`, `KumiBottomNav`.
- [ ] Buat `TaskCard`, `DailyProgressBar`, `StatCard`, `AchievementTile`.
- [ ] Buat `EmptyState`, `ErrorRetry`, `KumiSpeechBubble`.
- [ ] Buat variant `pressed` untuk `KumiButton`, `KumiChip`, `TaskCard`, `AchievementTile`, `KumiBottomNav`, FAB, dan `KumiMascot`.
- [ ] Buat variant `focus` dan `error` untuk `KumiInput`.
- [ ] Frame state: `ST1`–`ST9` (termasuk dari `08`).
- [ ] Frame overlay: `M2`–`M6`, `D1`, `D2`.
- [ ] Cek kontras teks ≥ 4.5:1 (plugin Stark atau Able).
- [ ] Cek semua target sentuh ≥ 48 × 48.
- [ ] Bandingkan tiap frame dengan screenshot aplikasi Flutter.

**Selesai bila:** tidak ada warna lepas dari variable, dan setiap frame bisa dirakit ulang dari komponen.

### Hari 4 — Prototype

**Target:** prototype bisa diklik dari Splash sampai Logout tanpa jalan buntu.

- [ ] Ikuti peta koneksi §4.6 baris 1–25.
- [ ] Pasang `While pressing` pada semua tombol, chip, kartu, dan maskot.
- [ ] Set setiap overlay: bottom center atau center, scrim 40%, close on click outside.
- [ ] Tandai `S1` sebagai Flow Starting Point bernama `Onboarding`.
- [ ] `S1` Splash: `After delay 1200ms` → `S2` Login.
- [ ] `S2` Login: tap tombol Google → `S3` Home.
- [ ] `S3` Home: bottom nav → `S4` Tasks dan `S5` Profile.
- [ ] `S3` Home: "Lihat semua" → `S4` Tasks.
- [ ] `S3` Home: tap item jadwal → `M1` Form (mode edit).
- [ ] `S4` Tasks: FAB → `M1` Form sebagai **overlay**.
- [ ] `M1` Form: "Simpan" valid → tutup overlay → `ST9` Tasks setelah tugas dibuat.
- [ ] `ST9` FAB → `M1` Form (mode buat).
- [ ] `S4` Tasks: tap lingkaran centang → state card `done`.
- [ ] `S3` Home: progress bar `Smart Animate` 40 → 60.
- [ ] `S3` Home: tap maskot → bubble muncul (variant swap + smart animate).
- [ ] `S3` Home: centang tugas → bubble `task_done`.
- [ ] `S5` Profile: "Edit nama" → `M2`.
- [ ] `S5` Profile: grid badge → `M3` detail badge.
- [ ] `S5` Profile: "Keluar" → `D2` → `S2` Login.
- [ ] `S3`/`S4` centang tugas → `M5` Badge baru (bila badge baru).
- [ ] `M1` field Tenggat → `M6` Date picker.
- [ ] `S4` chip "Selesai" → `ST8` Tasks filter Selesai.
- [ ] `S4` Tasks: menu `⋮` → `M4` Menu tugas.
- [ ] `M4` "Edit" → `M1` Form (mode edit).
- [ ] `M4` "Hapus" → `D1`.
- [ ] Beri nama flow: `Onboarding`, `Kelola Tugas`, `Selesaikan Tugas`, `Profil`.
- [ ] Uji sendiri dari awal sampai akhir minimal 2 kali; perbaiki link yang mati.
- [ ] Set share: *Anyone with the link can view* dan *Prototype* aktif.

**Selesai bila:** tidak ada frame tanpa jalan kembali, dan semua tombol utama bereaksi.

### Hari 5 — Validasi, Ekspor, Dokumentasi

**Target:** paket deliverable siap dinilai.

- [ ] Usability test singkat dengan 3 orang (bukan anggota tim).
- [ ] Minta mereka menyelesaikan 3 tugas: tambah tugas, selesaikan tugas, cari badge.
- [ ] Catat: berhasil/gagal, waktu, dan komentar.
- [ ] Perbaiki 3 temuan teratas.
- [ ] Ekspor semua frame ke PNG 2× (satu folder per kode frame).
- [ ] Gabungkan PDF: Cover → Flow → Wireframe → Mockup → State.
- [ ] Salin link prototype ke halaman `00 Cover`.
- [ ] Tulis 1 halaman rationale: masalah, keputusan desain, hasil uji.
- [ ] Pastikan `90 Stitch Import` disembunyikan.
- [ ] Backup file Figma (`.fig`).

**Selesai bila:** orang lain bisa membuka PDF, memahami alurnya, lalu mencoba prototype tanpa Anda jelaskan.

---

## 6. Definition of Done

| Aspek | Kriteria |
|---|---|
| Kelengkapan | 23 frame: 15 inti + 8 interaktif (`08`); 2 opsional (`ST4`, `M6`) |
| Konsistensi | 100% warna dan teks memakai variable/style |
| Reusability | 12 komponen dengan variant |
| State interaktif | Semua tombol punya `pressed`; input punya `focus`/`error`; tidak ada tombol tanpa respons visual |
| Prototype | 4 flow utama, 15 koneksi dasar (`07` §4.6) + 23 koneksi interaktif (`08` §4) |
| Aksesibilitas | Kontras AA, target sentuh 48dp, teks tidak overflow pada 1.3× |
| Kesetiaan | Mockup sesuai aplikasi Flutter yang berjalan |
| Dokumentasi | Anotasi wireframe, flow diagram, hasil usability test |

---

## 7. Jebakan yang Harus Dihindari

1. **Membuat layar Achievements terpisah.** Aplikasi tidak punya rute itu; cukup grid di `S5` dan detail `M3`.
2. **Menghabiskan Hari 2 di Stitch.** Batas 2 revisi per layar.
3. **Mengerjakan semuanya di halaman import.** Auto-layout di layer Stitch akan terus berantakan.
4. **Membuat komponen di akhir.** Buat saat frame ketiga, bukan setelah semua selesai.
5. **Prototype tanpa jalan kembali.** Setiap frame butuh minimal satu aksi keluar.
6. **Mockup berbeda dari aplikasi.** Aplikasi Flutter adalah sumber kebenaran.
7. **Lupa state.** Layar kosong dan error justru yang paling sering ditanya penguji.
