# Kumi — Prompt Interaktif untuk Stitch

**Versi:** 1.0
**Fungsi:** melengkapi [`07-stitch-figma-workflow.md`](./07-stitch-figma-workflow.md)
**Isi:** prompt untuk **semua elemen yang bisa ditekan** — tombol, chip, input, menu, dialog, bottom sheet, dan state.

> **Kenapa file terpisah?** Prompt overlay dan state lebih baik di-generate **satu per satu**. Menggabungkan 5 overlay dalam satu prompt (seperti P8 di `07`) membuat Stitch mengecilkan semuanya atau menghilangkan sebagian. File ini memecahnya menjadi prompt mandiri.

---

## 1. Cara pakai

1. Selesaikan **P0–P7** di `07` lebih dulu: style sheet, Splash, Login, Home, Tasks, Form, Profile, dan 4 state dasar.
2. Masih di **project Stitch yang sama**.
3. Jalankan **I0** (state board). Ini referensi visual semua state komponen.
4. Jalankan **I1–I13** satu per satu. Tunggu tiap frame selesai sebelum lanjut.
5. Import ke Figma dan beri nama sesuai kode di §2.
6. Pasang interaksi memakai peta di §4 dan `07` §4.6.

Setiap prompt sudah mandiri: berisi gaya, layout, dan copy. Tidak perlu menambahkan apa pun.

---

## 2. Inventaris frame interaktif

| Kode | Nama | Jenis | Prompt | Wajib |
|---|---|---|---|---|
| `SB1` | State board | Referensi komponen | I0 | Ya |
| `M4` | Menu tugas | Popup menu | I1 | Ya |
| `D1` | Hapus tugas | Dialog | I2 | Ya |
| `M2` | Edit nama | Dialog | I3 | Ya |
| `D2` | Logout | Dialog | I4 | Ya |
| `M3` | Detail badge | Bottom sheet | I5 | Ya |
| `M5` | Badge baru | Bottom sheet | I6 | Ya |
| `ST5` | Home celebration | State | I7 | Ya |
| `ST6` | Home empty | State | I8 | Ya |
| `ST3` | Home error | State | I9 | Ya |
| `ST4` | Home offline | State | I10 | Tidak |
| `ST7` | Form error | State | I11 | Ya |
| `ST8` | Tasks filter Selesai | State | I12 | Ya |
| `ST9` | Tasks setelah tugas dibuat | State | I14 | Ya |
| `M6` | Date picker | Dialog | I13 | Tidak |

Total: **15 baris; 7 sudah ada di `07` (`M2`–`M4`, `D1`, `D2`, `ST3`, `ST4`) dan 8 baru (`SB1`, `M5`, `M6`, `ST5`–`ST9`).**

Frame layar dasar (`S1`–`S5`, `M1`, `ST1`, `ST2`) tetap memakai prompt P1–P7 di `07`.

---

## 3. Prompt

### 3.1 I0 — State Board (`SB1`)

Bukan layar HP. Ini papan referensi untuk melihat semua state berdampingan.

```
Design a UI component states sheet for the mobile app "Kumi". This is not a phone screen: use a wide board 1200x1600 with background #FFF8F2, and label every section in English.

Style: Material 3, light theme, calm and warm. Primary #E07A3F, primary-dark #B85E2A, text #2F4858, card #FFFFFF, danger #C7524A, muted #8A8F94, fox cream #FFF3E6. Cards radius 16, buttons 14, chips pill. Font Plus Jakarta Sans. All UI copy in Bahasa Indonesia.

Show these rows, each item labeled with its state name:
1. Primary button "Simpan": default, pressed (#B85E2A), disabled (40% opacity), loading (small white spinner).
2. Secondary button "Batal": default (white, 1dp border #2F4858), pressed (cream fill #FFF3E6).
3. Danger button "Hapus": default (#C7524A), pressed (90% opacity).
4. Text button "Edit nama": default, pressed (#B85E2A).
5. Input "Judul": default, focus (2dp #E07A3F border), error (2dp #C7524A border with helper text "Judul wajib diisi").
6. Chip "Semua": unselected (white, thin border), selected (#E07A3F fill, white text), pressed (primary border and text).
7. Checkbox: unchecked, checked (#E07A3F fill, white check).
8. Task card: default, pressed (cream fill), done (strikethrough, muted), overdue (meta "Terlambat" in #C7524A).
9. Bottom navigation item: inactive, active (primary), pressed (primary-dark).
10. Floating action button: default, pressed (primary-dark, 96% scale).
11. Achievement tile: earned (cream background, primary medal icon), locked (white background, muted lock icon), pressed (cream background).
12. Icon button: default, pressed (8% dark circular background).

Use simple flat icons. No photos, no 3D.
```

---

### 3.2 I1 — Menu Tugas (`M4`)

```
Design a small popup menu overlay for the app "Kumi", anchored to the three-dot icon on a task card, over a dimmed Tasks screen.

Style: mobile 390x844, Material 3, light theme, calm and warm. Primary #E07A3F, text #2F4858, background #FFF8F2, card #FFFFFF, danger #C7524A, muted #8A8F94. Popup radius 12. Font Plus Jakarta Sans. All copy in Bahasa Indonesia.

Popup card: white, width 160, radius 12, subtle shadow, padding 8 vertical.
Two rows, each 48dp tall:
- "Edit" 14 regular, text color #2F4858.
- "Hapus" 14 regular, color #C7524A.
Behind the popup, show a dimmed task card with the title "Revisi Bab 3" and a three-dot icon on the right.
No other menu items.
```

---

### 3.3 I2 — Hapus Tugas (`D1`)

```
Design a confirmation dialog for deleting a task, for the app "Kumi", over a dimmed Tasks screen.

Style: mobile 390x844, Material 3, light theme, calm and warm. Primary #E07A3F, text #2F4858, background #FFF8F2, card #FFFFFF, danger #C7524A, muted #8A8F94. Dialog radius 24, padding 24. Font Plus Jakarta Sans. All copy in Bahasa Indonesia.

Dialog card: white, width 320, radius 24, centered.
- Title "Hapus tugas ini?" 22 bold, color #2F4858.
- Body "\"Revisi Bab 3\" akan dihapus permanen." 14 regular, muted.
- Buttons aligned right: "Batal" as text button in #2F4858, "Hapus" as text button in #C7524A.
Background scrim: black 40%.
```

---

### 3.4 I3 — Edit Nama (`M2`)

```
Design an edit name dialog for the app "Kumi", over a dimmed Profile screen.

Style: mobile 390x844, Material 3, light theme, calm and warm. Primary #E07A3F, text #2F4858, background #FFF8F2, card #FFFFFF, muted #8A8F94. Dialog radius 24, padding 24. Input radius 12. Font Plus Jakarta Sans. All copy in Bahasa Indonesia.

Dialog card: white, width 320, radius 24, centered.
- Title "Edit nama" 22 bold.
- Filled input with label "Nama" containing "Rani Putri", focused state with 2dp #E07A3F border.
- Buttons aligned right: "Batal" as text button in #2F4858, "Simpan" as text button in #E07A3F.
Background scrim: black 40%.
```

---

### 3.5 I4 — Logout (`D2`)

```
Design a logout confirmation dialog for the app "Kumi", over a dimmed Profile screen.

Style: mobile 390x844, Material 3, light theme, calm and warm. Primary #E07A3F, text #2F4858, background #FFF8F2, card #FFFFFF, danger #C7524A, muted #8A8F94. Dialog radius 24, padding 24. Font Plus Jakarta Sans. All copy in Bahasa Indonesia.

Dialog card: white, width 320, radius 24, centered.
- Title "Keluar dari Kumi?" 22 bold.
- Body "Kamu perlu masuk kembali untuk melihat tugasmu." 14 regular, muted.
- Buttons aligned right: "Batal" as text button in #2F4858, "Keluar" as text button in #C7524A.
Background scrim: black 40%.
```

---

### 3.6 I5 — Detail Badge (`M3`)

```
Design an achievement detail bottom sheet for the app "Kumi", over a dimmed Profile screen.

Style: mobile 390x844, Material 3, light theme, calm and warm. Primary #E07A3F, text #2F4858, background #FFF8F2, card #FFFFFF, accent #5FA88A, muted #8A8F94, fox cream #FFF3E6. Sheet radius 24 on top corners, padding 24. Font Plus Jakarta Sans. All copy in Bahasa Indonesia.

Bottom sheet, centered content:
- Drag handle at the top.
- Large primary medal icon, 56dp.
- Title "Langkah Pertama" 22 bold.
- Description "Selesaikan tugas pertamamu" 14 regular, muted, centered.
- Line "Diraih 12 Okt 2026" 12 semibold, color #5FA88A.
No button. Background scrim black 40%.
```

---

### 3.7 I6 — Badge Baru (`M5`)

```
Design a "new badge unlocked" bottom sheet for the app "Kumi", over a dimmed Home screen.

Style: mobile 390x844, Material 3, light theme, calm and warm. Primary #E07A3F, text #2F4858, background #FFF8F2, card #FFFFFF, muted #8A8F94, fox cream #FFF3E6. Sheet radius 24 on top corners, padding 24. Font Plus Jakarta Sans. All copy in Bahasa Indonesia.

Bottom sheet, centered content:
- Drag handle at the top.
- Large primary medal icon, 56dp, with 6 small sparkle particles around it in #E07A3F and #D9A441.
- Title "Badge baru: Tiga Hari" 18 bold.
- Description "Streak 3 hari berturut-turut" 14 regular, muted, centered.
No button. Background scrim black 40%.
```

---

### 3.8 I7 — Home Celebration (`ST5`)

```
Design the Home screen of "Kumi" in a task-completed celebration state.

Style: mobile 390x844, Material 3, light theme, calm and warm. Primary #E07A3F, text #2F4858, background #FFF8F2, card #FFFFFF, accent #5FA88A, warning #D9A441, muted #8A8F94, fox cream #FFF3E6. Cards radius 16, padding 20. Font Plus Jakarta Sans. All copy in Bahasa Indonesia.

Layout, same as the normal Home screen, with these changes:
- Header: greeting "Hai, Rani" 22 bold and date "Senin, 19 Oktober" 12 muted, avatar "R" on the right.
- Mascot card, full width, cream background, containing a 140x140 placeholder labeled "MASCOT HAPPY" (do not draw an animal), 8 small sparkle particles around it in #E07A3F and #D9A441, and a speech bubble "Yeay! Satu tugas selesai. Aku bangga sama kamu!" 15 medium.
- Progress row: "Hari ini" and "3 / 5", progress bar 60% filled in #E07A3F.
- Section "Jadwal berikutnya" with "Lihat semua" on the right.
- Task list: "09.00 Kuis Mobile" unchecked, "15.00 Revisi Bab 3" now checked and strikethrough muted, "08.40 Baca jurnal" checked.
- Bottom navigation with "Home" active.
```

---

### 3.9 I8 — Home Empty (`ST6`)

```
Design the Home screen of "Kumi" with no tasks today.

Style: mobile 390x844, Material 3, light theme, calm and warm. Primary #E07A3F, text #2F4858, background #FFF8F2, card #FFFFFF, muted #8A8F94, fox cream #FFF3E6. Cards radius 16, padding 20. Font Plus Jakarta Sans. All copy in Bahasa Indonesia.

Layout, top to bottom:
- Header: greeting "Hai, Rani" 22 bold, date "Senin, 19 Oktober" 12 muted, avatar "R" on the right.
- Mascot card with a 140x140 placeholder labeled "MASCOT SLEEPY" (do not draw an animal) and a speech bubble "Belum ada tugas hari ini. Mau tambah satu?" 15 medium.
- Progress row: "Hari ini" and "0 / 0", an empty progress bar.
- Section "Jadwal berikutnya" with "Lihat semua" on the right.
- Empty state area: headline "Belum ada tugas hari ini" 18 bold and body "Tambahkan satu tugas untuk memulai." 14 muted. No button in this area.
- Bottom navigation with "Home" active.
```

---

### 3.10 I9 — Home Error (`ST3`)

```
Design the Home screen of "Kumi" in a network error state.

Style: mobile 390x844, Material 3, light theme, calm and warm. Primary #E07A3F, text #2F4858, background #FFF8F2, card #FFFFFF, danger #C7524A, muted #8A8F94, fox cream #FFF3E6. Cards radius 16, padding 20. Font Plus Jakarta Sans. All copy in Bahasa Indonesia.

Layout, top to bottom:
- Header: greeting "Hai, Rani" 22 bold, date "Senin, 19 Oktober" 12 muted, avatar "R" on the right.
- Inline error card, full width, radius 16, white with 1dp #C7524A at 30% opacity border: a small warning icon, text "Gagal memuat. Coba lagi." 14, and a text button "Coba lagi" in primary color.
- The rest of the Home content stays visible but dimmed: mascot card with a 140x140 placeholder labeled "MASCOT", and an empty task list area.
- Bottom navigation with "Home" active.
```

---

### 3.11 I10 — Home Offline (`ST4`, opsional)

```
Design the Home screen of "Kumi" in offline mode.

Style: mobile 390x844, Material 3, light theme, calm and warm. Primary #E07A3F, text #2F4858, background #FFF8F2, card #FFFFFF, muted #8A8F94, fox cream #FFF3E6. Cards radius 16, padding 20. Font Plus Jakarta Sans. All copy in Bahasa Indonesia.

Layout: the normal Home screen (greeting, mascot placeholder 140x140 labeled "MASCOT", progress 2/5, task list, bottom navigation), plus a thin full-width banner at the top of the content area: background #EDE4DC, text "Mode offline" 12 regular in muted color, with a small cloud-off icon.
```

---

### 3.12 I11 — Form Error (`ST7`)

```
Design the task form bottom sheet of "Kumi" in a validation error state, over a dimmed Tasks screen.

Style: mobile 390x844, Material 3, light theme, calm and warm. Primary #E07A3F, text #2F4858, background #FFF8F2, card #FFFFFF, warning #D9A441, danger #C7524A, muted #8A8F94. Inputs radius 12, button radius 14, padding 20. Font Plus Jakarta Sans. All copy in Bahasa Indonesia.

Sheet content, top to bottom:
- Drag handle and title "Tugas baru" 24 bold.
- Label "Judul *", then an empty input with 2dp #C7524A border and helper text "Judul wajib diisi" 12 in #C7524A.
- Label "Deskripsi", then an empty multiline input.
- Label "Tenggat *", then an input showing "18 Okt 2026, 10.00" with a calendar icon, plus a warning line "Tenggat sudah lewat" 12 in #D9A441.
- Label "Pengingat" with chips "Tidak" selected, "15 mnt", "30 mnt".
- Full-width primary button "Simpan", still active, height 52.
Background scrim black 40%.
```

---

### 3.13 I12 — Tasks Filter Selesai (`ST8`)

```
Design the Tasks screen of "Kumi" with the "Selesai" filter active.

Style: mobile 390x844, Material 3, light theme, calm and warm. Primary #E07A3F, text #2F4858, background #FFF8F2, card #FFFFFF, accent #5FA88A, muted #8A8F94. Cards radius 16, chips pill, padding 20. Font Plus Jakarta Sans. All copy in Bahasa Indonesia.

Layout, top to bottom:
- Screen title "Tugas" 24 bold.
- Date selector card: left chevron, "19 Okt 2026", right chevron.
- Filter chips: "Semua" unselected, "Belum" unselected, "Selesai" selected (primary fill, white text).
- Group header "SELESAI (2)" 12 semibold uppercase, muted.
- Two completed task cards: filled check circle, title with strikethrough and muted color, meta time. "Baca jurnal" at 08.40 and "Kuis Mobile" at 09.00.
- No pending group and no empty state.
- Floating action button, primary, plus icon.
- Bottom navigation with "Tugas" active.
```

---

### 3.14 I13 — Date Picker (`M6`, opsional)

```
Design a Material 3 date picker dialog for the app "Kumi", over a dimmed task form.

Style: mobile 390x844, Material 3, light theme, calm and warm. Primary #E07A3F, text #2F4858, background #FFF8F2, card #FFFFFF, muted #8A8F94. Dialog radius 24, padding 24. Font Plus Jakarta Sans. All copy in Bahasa Indonesia.

Dialog card: white, width 328, radius 24, centered.
- Title "Pilih tanggal" 22 bold.
- Month row: left chevron, "Oktober 2026" 14 semibold, right chevron.
- Weekday header row: S S R K J S M, 12 muted.
- Calendar grid 7 columns, 5 rows. Date "19" selected with a primary filled circle and white text. Today "25" outlined.
- Buttons at the bottom right: "Batal" text button and "OK" text button in primary.
Background scrim black 40%.
```

---

### 3.15 I14 — Tasks Setelah Tugas Dibuat (`ST9`)

Frame ini adalah tujuan setelah "Simpan" berhasil di `M1`. Isinya sama dengan `S4`, hanya bertambah satu kartu.

```
Design the Tasks screen of "Kumi" right after a new task has been saved.

Style: mobile 390x844, Material 3, light theme, calm and warm. Primary #E07A3F, text #2F4858, background #FFF8F2, card #FFFFFF, accent #5FA88A, warning #D9A441, danger #C7524A, muted #8A8F94. Cards radius 16, buttons 14, chips pill, padding 20. Font Plus Jakarta Sans. All copy in Bahasa Indonesia.

Layout, top to bottom:
- Screen title "Tugas" 24 bold.
- Date selector card, radius 16, white: left chevron, centered text "19 Okt 2026" 14 semibold, right chevron.
- Filter chips row: "Semua" selected (primary filled, white text), "Belum" and "Selesai" unselected (white with 1dp border #2F4858 at 15% opacity).
- Group header "BELUM SELESAI (4)" 12 semibold uppercase, muted.
- Four task cards, radius 16, white, 1dp light border, in this order:
  1. empty circle + "Revisi Bab 3" 16 semibold + meta "15.00 · 2 jam lagi" in #D9A441 + vertical three-dot menu on the right.
  2. empty circle + "Kuis Mobile" 16 semibold + meta "09.00 · Terlambat" in #C7524A.
  3. empty circle + "Laporan Praktikum" 16 semibold + meta "20.00" in muted.
  4. empty circle + "Belajar Statistik" 16 semibold + meta "21.00" in muted + vertical three-dot menu on the right.
- Group header "SELESAI (1)" 12 semibold uppercase, muted.
- One completed card: filled check circle + "Baca jurnal" 16 semibold with strikethrough and muted color + meta "08.40".
- Floating action button, circular, 56dp, primary color, white plus icon, bottom right above the navigation bar.
- Bottom navigation bar with "Tugas" active.

Do not add a success message, snackbar, banner, or highlight on the new card. The only difference from the previous screen is the new fourth task and the count "4".
```

> **Kenapa tidak ada SnackBar?** Aplikasi tidak menampilkan SnackBar sukses saat menyimpan. Umpan baliknya hanya kartu baru di daftar. Jangan menambahkan elemen yang tidak ada di aplikasi.

---

## 4. Peta koneksi tambahan

Lengkapi peta di `07` §4.6 dengan baris berikut.

| No | Elemen | Trigger | Aksi | Tujuan / Perubahan | Animasi |
|---|---|---|---|---|---|
| A1 | `S4` menu `⋮` | On click | Open overlay | `M4` Menu tugas | Fade 150 ms |
| A2 | `M4` "Edit" | On click | Close overlay + Open overlay | `M1` Form (mode edit) | Fade 150 ms |
| A3 | `M4` "Hapus" | On click | Close overlay + Open overlay | `D1` | Fade 150 ms |
| A4 | `D1` "Hapus" | On click | Close overlay + Change to | `S4` variant terhapus | Smart Animate 250 ms |
| A5 | `D1` "Batal" | On click | Close overlay | `S4` | Fade 150 ms |
| A6 | `S5` "Edit nama" | On click | Open overlay | `M2` | Fade 150 ms |
| A7 | `M2` "Simpan" | On click | Close overlay + Change to | `S5` variant nama baru | Fade 150 ms |
| A8 | `M2` "Batal" | On click | Close overlay | `S5` | Fade 150 ms |
| A9 | `S5` "Keluar" | On click | Open overlay | `D2` | Fade 150 ms |
| A10 | `D2` "Keluar" | On click | Navigate | `S2` Login | Instant |
| A11 | `D2` "Batal" | On click | Close overlay | `S5` | Fade 150 ms |
| A12 | `S5` badge tile | On click | Open overlay | `M3` Detail badge | Move in 250 ms |
| A13 | `S3` / `S4` centang tugas | On click | Open overlay | `M5` Badge baru (jika badge baru) | Move in 250 ms |
| A14 | `M5` tap di luar | On click | Close overlay | `S3` | Fade 150 ms |
| A15 | `M1` field Tenggat | On click | Open overlay | `M6` Date picker | Fade 150 ms |
| A16 | `M6` "OK" | On click | Close overlay | `M1` dengan tanggal terisi | Fade 150 ms |
| A17 | `M6` "Batal" | On click | Close overlay | `M1` | Fade 150 ms |
| A18 | `S4` chip "Selesai" | On click | Change to | `ST8` Tasks filter Selesai | Smart Animate 200 ms |
| A19 | `S4` chip "Semua"/"Belum" | On click | Change to | `S4` default | Smart Animate 200 ms |
| A20 | `M1` "Simpan" dengan judul kosong | On click | Change to | `ST7` Form error | Instant |
| A21 | `M1` "Simpan" valid | On click | Close overlay + Change to | `ST9` Tasks setelah tugas dibuat | Smart Animate 250 ms |
| A22 | `ST9` FAB | On click | Open overlay | `M1` Form (mode buat) | Move in 250 ms |
| A23 | `ST2` "Tambah tugas" | On click | Open overlay | `M1` Form (mode buat) | Move in 250 ms |

Catatan: satu elemen boleh punya lebih dari satu interaksi. Contohnya `M4` "Edit" memakai dua interaksi `On click`: tutup overlay lalu buka overlay baru.

---

## 5. Catatan Figma

### 5.1 Pengaturan overlay

Berlaku untuk `M1`–`M6`, `D1`, `D2`:

- Position: **Manual**.
- Sheet: bottom center. Dialog: center.
- Background: scrim hitam 40%.
- **Close when clicking outside**: aktif.
- Setiap overlay harus punya jalan keluar (tombol Batal, drag handle, atau tap di luar).

### 5.2 State pressed

- Buat variant `state = default / pressed / loading / disabled` pada komponen.
- Pasang trigger **While pressing** → `Change to` variant pressed.
- Nilai visual mengikuti `07` §4.5.
- Jangan membuat frame layar baru untuk pressed state.

### 5.3 Perubahan teks

Figma tidak bisa mengubah teks instance lewat prototype. Untuk perubahan seperti nama setelah "Simpan" atau tanggal setelah "OK", buat **dua variant** frame (sebelum/sesudah), bukan mencoba mengedit teks.

Hal yang sama berlaku untuk form: `M1` sudah berisi teks contoh "Belajar Statistik" supaya alur bisa diklik. Ini **jalan pintas demo**, bukan artinya form terbuka dengan isian. Kalau Anda ingin lebih akurat, buat dua variant `M1`: satu kosong dan satu terisi.

### 5.4 Penamaan frame

Gunakan kode dari §2: `M4-Menu`, `D1-Hapus`, `M2-EditNama`, `D2-Logout`, `M3-DetailBadge`, `M5-BadgeBaru`, `ST5-Celebration`, `ST6-HomeEmpty`, `ST3-HomeError`, `ST4-HomeOffline`, `ST7-FormError`, `ST8-FilterSelesai`, `ST9-TasksBaru`, `M6-DatePicker`, `SB1-StateBoard`.
