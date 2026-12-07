# Kumi — UI Redesign & Design System

**Versi:** 1.0
**Tanggal:** 7 Desember 2026
**Arah:** *Calm companion* — modern, hangat, santai, tidak mencolok.

---

## 1. Prinsip Desain

1. **Tenang dulu, baru ceria.** Warna jenuh dipakai hanya untuk aksen kecil
   (tombol utama, indikator), bukan untuk memenuhi layar.
2. **Ruang bernapas.** Padding layar 20, jarak antar-blok 16–24, kartu tidak
   berdempetan.
3. **Lembut, bukan datar.** Sudut kartu 24, border tipis hangat, bayangan
   hampir tidak terlihat.
4. **Satu bahasa bentuk.** Semua kartu, input, dan tombol memakai keluarga
   radius yang sama.
5. **Maskot sebagai teman, bukan hiasan.** Rubah tampil sebagai ilustrasi 2D
   dengan ekspresi yang berubah sesuai konteks.

---

## 2. Palet Warna

| Token | Nilai | Pemakaian |
|---|---|---|
| `primary` | `#C4754F` | Tombol utama, aksen aktif |
| `primaryDark` | `#A85E3D` | Teks di atas permukaan clay muda |
| `secondary` | `#33302B` | Teks utama (warm ink) |
| `surface` | `#F6F2EC` | Latar aplikasi (paper) |
| `surfaceAlt` | `#FFFFFF` | Kartu, input, sheet |
| `accent` | `#6E9A82` | Status selesai, streak positif |
| `warning` | `#C79A4B` | Tenggat dekat |
| `danger` | `#C05B55` | Error, hapus |
| `muted` | `#8A8178` | Teks sekunder |
| `outline` | `#E7DED2` | Border halus |
| `fox` | `#D9835C` | Bulu rubah |
| `foxDark` | `#B9683F` | Bayangan bulu |
| `foxCream` | `#FBEFE4` | Dada, moncong, latar maskot |
| `claySoft` | `#F6E4DA` | Latar kartu hangat |
| `sageSoft` | `#E7EFE9` | Latar kartu netral |

Warna tidak pernah dipakai untuk teks panjang kecuali `secondary` dan `muted`.

---

## 3. Tipografi

- Font sistem (Roboto/SF). Tidak menambah dependensi font eksternal agar rilis
  tetap ringan dan offline-safe.
- Skala: `headlineMedium` 28 / `headlineSmall` 24 / `titleLarge` 20 /
  `titleMedium` 16 / `bodyLarge` 15 / `bodyMedium` 14 / `bodySmall` 12.5.
- Heading `w700` dengan `letter-spacing` negatif tipis; body `height: 1.5`.
- Tidak memakai huruf kapital penuh kecuali label seksi yang sangat pendek.

---

## 4. Bentuk & Elevasi

| Token | Nilai |
|---|---|
| `AppRadius.card` | 24 |
| `AppRadius.button` | 16 |
| `AppRadius.input` | 16 |
| `AppRadius.sheet` | 28 |
| `AppRadius.pill` | 999 |

- Kartu: `elevation: 0` + border `outline`.
- Bayangan hanya untuk elemen mengambang (FAB, bubble), dengan opasitas ≤ 0.08.

---

## 5. Maskot Kumi

Rubah 2D digambar dengan `CustomPainter` (tanpa aset eksternal) agar tajam di
segala ukuran dan ringan.

**Anatomi:** ekor besar dengan ujung krem, badan membulat, dada krem, kepala
besar, dua telinga dengan bagian dalam krem, moncong krem, hidung gelap, dan
pipi merona.

**Ekspresi:**

| Mood | Mata | Mulut | Konteks |
|---|---|---|---|
| `idle` | Bulat + kilau | Senyum kecil | Default |
| `happy` | Lengkung gembira | Senyum lebar | Setelah tugas selesai |
| `sleepy` | Setengah tertutup | Datar | Malam / diam |

**Animasi:** napas naik-turun halus (2.4 s) + efek tekan saat diketuk. Animasi
otomatis berhenti bila `MediaQuery.disableAnimations` aktif.

---

## 6. Perubahan Layar

- **Splash:** maskot baru di dalam lingkaran lembut, wordmark, indikator halus.
- **Login:** maskot + sapaan, form di dalam kartu putih, banner error inline
  (termasuk pesan sesi berakhir).
- **Home:** kartu maskot bergradien hangat, progres dalam kartu, daftar tugas
  berikutnya.
- **Tasks:** pemilih tanggal berbentuk pil, filter sebagai segmented chip,
  FAB diperluas.
- **Profile:** kartu identitas, statistik, grid achievement, tombol keluar.
- **Navigasi:** `NavigationBar` Material 3 dengan indikator clay lembut.

---

## 7. Aksesibilitas

- Semua ikon aksi punya `tooltip`/`Semantics`.
- Kontras teks utama terhadap `surface` ≥ 7:1; teks sekunder ≥ 4.5:1.
- Target sentuh minimal 48×48.
- Animasi menghormati preferensi *reduce motion*.
