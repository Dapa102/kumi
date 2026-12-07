# Kumi — Sprint Plan (Post-Audit)

Dokumen ini menjadi acuan eksekusi hasil audit dan redesign UI.
Setiap sprint punya tujuan, cakupan, dan status. Catatan perubahan per sprint
dicatat di [`12-sprint-log.md`](12-sprint-log.md), sedangkan keputusan desain
ada di [`10-ui-redesign.md`](10-ui-redesign.md).

**Mulai:** 7 Desember 2026
**Status keseluruhan:** Selesai — rincian perubahan dan hasil verifikasi ada di
[`12-sprint-log.md`](12-sprint-log.md).

---

## Prinsip

1. **Tenang dan ramah** — UI modern, hangat, tidak mencolok. Warna clay lembut +
   sage, banyak ruang kosong, sudut membulat, bayangan minimal.
2. **Satu sumber kebenaran** — token desain di `lib/core/theme/app_theme.dart`.
3. **Tidak memutus fitur** — semua perubahan dijaga oleh test yang ada.
4. **Setiap perubahan terdokumentasi** — minimal satu entri di sprint log.

---

## Sprint 1 — Design System, Maskot & Layar

**Tujuan:** Tampilan modern, santai, konsisten; maskot rubah 2D baru.

| # | Pekerjaan | Status |
|---|---|---|
| 1.1 | Token warna, tipografi, radius, elevation baru | Selesai |
| 1.2 | Theme Material 3 (card, button, input, chip, nav, dialog) | Selesai |
| 1.3 | Maskot rubah 2D baru (idle/happy/sleepy + animasi) | Selesai |
| 1.4 | Splash + AppShell (NavigationBar) | Selesai |
| 1.5 | Login screen | Selesai |
| 1.6 | Home screen + kartu maskot + progress | Selesai |
| 1.7 | Tasks screen + form | Selesai |
| 1.8 | Profile screen | Selesai |
| 1.9 | Widget bersama (TaskCard, EmptyState, ErrorRetry, dll.) | Selesai |

**Kriteria selesai:** `flutter analyze` bersih dari error, `flutter test` lulus,
dan tidak ada regresi perilaku.

---

## Sprint 2 — P0: Data & Kesiapan Rilis

**Tujuan:** Menghilangkan blocker rilis paling berbahaya.

| # | Pekerjaan | Status |
|---|---|---|
| 2.1 | Alembic + migrasi awal (perbaiki skema `users` lama) | Selesai |
| 2.2 | Hentikan ketergantungan pada `create_all` untuk upgrade | Selesai |
| 2.3 | Perbaiki edit tugas overdue (hanya tolak due time baru yang lampau) | Selesai |
| 2.4 | Validasi argumen paginasi GraphQL | Selesai |
| 2.5 | Matikan introspection saat `DEBUG=false` | Selesai |
| 2.6 | Application ID + konfigurasi signing rilis Android | Selesai |
| 2.7 | Security headers di Caddy | Selesai |
| 2.8 | Request ID + structured logging | Selesai |
| 2.9 | Rate limiting endpoint auth | Selesai |

---

## Sprint 3 — P1: Keandalan Klien

| # | Pekerjaan | Status |
|---|---|---|
| 3.1 | `GoogleSignIn.initialize()` cukup sekali | Selesai |
| 3.2 | Dialog `task_done` muncul setelah menyelesaikan tugas | Selesai |
| 3.3 | Pesan sesi berakhir tampil di layar login | Selesai |
| 3.4 | Error field server diteruskan ke form tugas | Selesai |
| 3.5 | Fallback avatar saat gambar gagal dimuat | Selesai |
| 3.6 | `AlwaysScrollableScrollPhysics` pada pull-to-refresh | Selesai |
| 3.7 | Bootstrap tahan gagal (splash tidak menggantung) | Selesai |
| 3.8 | Statistik profil ikut ter-update setelah toggle | Selesai |

---

## Sprint 4 — Verifikasi, Test & Dokumentasi

| # | Pekerjaan | Status |
|---|---|---|
| 4.1 | Test backend baru (overdue edit, paginasi GraphQL, introspection) | Selesai |
| 4.2 | Test rate limiter | Selesai |
| 4.3 | Jalankan seluruh test & lint | Selesai |
| 4.4 | Perbarui dokumentasi GrafQL & README | Selesai |
| 4.5 | Catatan rilis & langkah manual (OAuth, keystore) | Selesai |

---

## Di luar cakupan sprint ini (backlog)

- Refresh token / revokasi sesi.
- Verifikasi email & reset password.
- Test integration/E2E penuh.
- Konfigurasi OAuth Google nyata (butuh kredensial proyek).
- Migrasi CI/CD ke pipeline rilis otomatis.
