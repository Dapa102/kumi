# Kumi — Sprint Log

Catatan perubahan per sprint setelah audit dan redesign UI.
Rencana ada di [`11-sprint-plan.md`](11-sprint-plan.md), arah desain di
[`10-ui-redesign.md`](10-ui-redesign.md).

**Periode:** 7–12 Desember 2026
**Status:** Sprint 1–5 selesai (verifikasi lokal lulus)

Status terkini dan urutan tahap lanjutan ada di
[`16-status-dan-rencana-lanjutan.md`](16-status-dan-rencana-lanjutan.md).

Dokumentasi pendukung untuk tim/operasional:
[`13-api-reference.md`](13-api-reference.md) (semua endpoint REST + GraphQL) dan
[`14-manual-steps.md`](14-manual-steps.md) (checklist langkah manual & rilis).

---

## Sprint 1 — Design System, Maskot & Layar

### Design system
- `lib/core/theme/app_theme.dart`
  - Palet baru: clay `#C4754F`, warm ink `#33302B`, paper `#F6F2EC`, sage
    `#6E9A82`, plus turunan `claySoft`, `sageSoft`, `fox*`.
  - Radius: card 24, button/input 16, sheet 28, pill 999.
  - Theme Material 3 untuk card, filled/outlined/text button, input, chip,
    navigation bar, FAB, dialog, bottom sheet, snackbar, divider, progress.
  - Nama token lama (`AppColors.primary`, `secondary`, `surface`, dst.)
    dipertahankan agar perubahan tidak memutus widget lain.

### Maskot
- `lib/shared/widgets/kumi_mascot.dart`
  - Rubah 2D digambar penuh dengan `CustomPainter` (tanpa aset eksternal).
  - Anatomi: ekor besar dengan ujung krem, badan membulat, dada krem, kepala,
    dua telinga, moncong krem, hidung, pipi merona.
  - Mood `idle`, `happy`, `sleepy` dengan mata/mulut berbeda.
  - Animasi napas halus dan efek tekan; menghormati `disableAnimations`.
  - `Semantics` + `semanticLabel` dan mode `interactive`.

### Widget bersama
- Baru: `user_avatar.dart` (fallback inisial), `achievement_sheet.dart`.
- Dirombak: `kumi_speech_bubble.dart` (ekor bubble + `KumiMascotCard`),
  `task_card.dart` (tombol centang bulat, meta tenggat, menu),
  `daily_progress_bar.dart` (kartu + caption persentase),
  `achievement_tile.dart`, `stat_card.dart`, `empty_state.dart`,
  `error_retry.dart`.

### Layar
- `splash_screen.dart`: splash bergradien dengan maskot baru; `AppShell`
  memakai `NavigationBar` Material 3.
- `login_screen.dart`: maskot, kartu form, banner error inline; painter rubah
  duplikat dihapus.
- `home_screen.dart`: sapaan + avatar, kartu maskot hero, progres, daftar tugas
  berikutnya.
- `tasks_screen.dart`: pemilih tanggal, filter chip, FAB diperluas, section
  header, pull-to-refresh selalu aktif.
- `task_form_sheet.dart`: tampilan baru, banner error, error per field, catatan
  tenggat lewat.
- `profile_screen.dart`: kartu identitas, statistik, grid achievement, dialog
  detail badge, tombol keluar.

---

## Sprint 2 — P0: Data & Kesiapan Rilis

### Migrasi database
- Tambah `alembic==1.14.0` di `backend/requirements.txt`.
- File baru: `backend/alembic.ini`, `backend/alembic/env.py`,
  `backend/alembic/script.py.mako`,
  `backend/alembic/versions/0001_initial_schema.py`.
- `backend/app/migrations.py` menjalankan `alembic upgrade head` secara
  programatik dari konfigurasi aplikasi.
- Migrasi awal:
  - Database baru: membuat seluruh skema dari metadata model.
  - Database lama: menambah `users.password_hash` dan membuat
    `users.google_id` nullable lewat `batch_alter_table` (aman untuk SQLite),
    lalu memastikan tabel lain ada.
- `backend/app/main.py`: `Base.metadata.create_all` tidak lagi dipakai untuk
  upgrade. Saat `AUTO_MIGRATE=true` (default) migrasi berjalan di lifespan;
  test memakai `AUTO_MIGRATE=false` dan mengelola skemanya sendiri.

### Hardening API
- `backend/app/config.py`: `auto_migrate`, `rate_limit_per_minute`,
  `auth_rate_limit_per_minute`.
- `backend/app/middleware.py` (baru):
  - `RequestContextMiddleware`: `X-Request-ID`, log metode/path/status/durasi,
    log exception.
  - `RateLimitMiddleware`: 10 req/menit untuk `/api/v1/auth/*`, 120 req/menit
    untuk endpoint lain, balasan `429 RATE_LIMITED` + `Retry-After`.
  - `reset_rate_limits()` untuk test.
- `backend/app/main.py`: registrasi middleware, logging, `X-Request-ID` di
  header CORS.
- `backend/app/graphql/schema.py`:
  - Validasi `limit` 1–100 dan `offset >= 0` pada `query tasks`.
  - `DisableIntrospection` otomatis saat `DEBUG=false`.
- `backend/app/services/tasks.py`: tugas overdue hanya ditolak bila **tenggat
  berubah**; memperbaiki judul/deskripsi tanpa mengganti tenggat kini
  diperbolehkan.

### Deployment & rilis
- `backend/Dockerfile`: menyalin `alembic.ini` dan folder `alembic`.
- `deploy/docker-compose.yml` dan `docker-compose.dev.yml`: `AUTO_MIGRATE=true`
  serta variabel rate limit.
- `deploy/Caddyfile`: header keamanan HSTS, `X-Content-Type-Options`,
  `X-Frame-Options`, `Referrer-Policy`, `Permissions-Policy`,
  `X-Permitted-Cross-Domain-Policies`, dan menyembunyikan `Server`.
- `backend/.env.example`, `deploy/.env.example`: dokumentasi variabel baru.
- Android:
  - `applicationId` dan `namespace` menjadi `com.kumi.app`.
  - `MainActivity.kt` dipindah ke
    `android/app/src/main/kotlin/com/kumi/app/`.
  - Signing rilis membaca `android/key.properties` bila ada; tanpa file itu
    build release memakai debug key agar tetap bisa dijalankan lokal.
  - `android/key.properties.example` ditambahkan.
- iOS: komentar di `Info.plist` untuk langkah manual URL scheme Google.

---

## Sprint 3 — P1: Keandalan Klien

- `auth_repository.dart`: `GoogleSignIn.initialize()` dijalankan sekali dan
  di-cache; `signOut()` tidak memanggil plugin bila belum diinisialisasi.
- `auth_controller.dart`: `clearError()`, `bootstrap()` tahan gagal (storage
  rusak tidak membuat splash menggantung).
- `home_controller.dart`: dialog `task_done` dipicu setelah tugas selesai,
  statistik profil ikut diperbarui, guard `dispose()`.
- `tasks_controller.dart`: `saveTask` melempar ulang `ApiException` agar form
  menampilkan error field dari server.
- `main.dart`: bootstrap dan inisialisasi notifikasi dibungkus try/catch;
  splash tetap lanjut walau notifikasi gagal.
- `user_avatar.dart`: gambar profil gagal dimuat jatuh ke inisial.
- Semua daftar refresh memakai `AlwaysScrollableScrollPhysics`.

---

## Sprint 4 — Verifikasi & Test

### Test baru
- `tests/test_tasks.py`: edit tugas overdue dengan tenggat tidak berubah
  diperbolehkan.
- `tests/test_graphql.py`: paginasi tidak valid ditolak, batas valid diterima,
  introspeksi nonaktif saat `DEBUG=false`.
- `tests/test_auth_user.py`: endpoint login mengembalikan `429` setelah batas
  auth tercapai.
- `tests/conftest.py`: `AUTO_MIGRATE=false` dan reset rate limit otomatis per
  test.

### Hasil verifikasi
| Pemeriksaan | Hasil |
|---|---|
| `pytest -q` (backend) | 58 passed |
| `ruff check --no-cache .` | bersih |
| `ruff format --check --no-cache .` | bersih |
| `flutter test` | 8 passed |
| `flutter analyze --no-fatal-infos` | 0 error/warning; 21 info deprecation import Material lama |
| Migrasi DB lama | berhasil; `users.password_hash` bertambah, `google_id` nullable |
| Migrasi DB baru | berhasil; seluruh tabel + `alembic_version` dibuat |

Catatan: `ruff` dijalankan dengan `--no-cache` karena cache lama di lingkungan
pengembangan dimiliki user lain.

## Sprint 5 — Web Laravel & Konsol Admin

**Tujuan:** menyediakan landing page resmi dan konsol operasional tanpa
mengekspos JWT admin ke browser.

### Backend (FastAPI)
- `users.role`, `users.is_active`, `users.last_login_at`; migrasi Alembic
  `0002_admin_fields`.
- Dependency `get_current_admin`; setiap request membaca ulang role/status.
- Endpoint `/api/v1/admin/**`: overview, pengguna, tugas, badge, dialog.
- Aturan pengamanan: admin tidak dapat menurunkan/menonaktifkan diri sendiri;
  admin aktif terakhir tidak dapat hilang; akun nonaktif langsung ditolak.
- Provisioning admin dari `ADMIN_EMAIL`, `ADMIN_PASSWORD` (min. 12 karakter),
  `ADMIN_NAME` saat startup.
- Test baru `tests/test_admin.py`; total backend **67 passed**.

### Web (Laravel 13)
- Aplikasi baru di `webapp/` dengan Blade + CSS khusus admin.
- Landing page dikonversi dari `landing/index.html`.
- Tautan Admin dihapus dari navigasi dan footer; konsol hanya dapat dibuka
  langsung melalui `/admin/login` dan di-`Disallow` pada `robots.txt`.
- `KumiApi` client server-to-server; `KumiApiException` dipetakan ke pesan form.
- Middleware `EnsureAdmin`; sesi server-side; route admin lengkap.
- Halaman: login, ringkasan, pengguna (daftar/detail/ubah), tugas, badge, dan
  dialog.
- `webapp/Dockerfile` multi-stage + entrypoint cache; health check.
- Feature test dengan `Http::fake`; total **17 passed**; Pint bersih.

### Deployment
- Service `web` ditambahkan ke Compose produksi dan development.
- Caddy memisahkan `WEB_DOMAIN` (Laravel) dan `API_DOMAIN` (FastAPI).
- Variabel baru: `APP_KEY`, `WEB_DOMAIN`, `ADMIN_EMAIL`, `ADMIN_PASSWORD`,
  `ADMIN_NAME`, `KUMI_API_URL`.
- Workflow GitHub Pages dihapus; `landing/` ditandai sebagai arsip desain.

### Hasil verifikasi
| Pemeriksaan | Hasil |
|---|---|
| `pytest -q` (backend) | 67 passed |
| `ruff check` + `ruff format --check` | bersih |
| Migrasi SQLite `0001 → 0002` | berhasil; kolom role/is_active/last_login_at + index |
| `php artisan test` (Laravel) | 17 passed |
| `./vendor/bin/pint --test` | bersih |

---

## Langkah manual yang masih diperlukan

Checklist langkah demi langkah yang bisa Anda ikuti ada di
[`14-manual-steps.md`](14-manual-steps.md). Ringkasannya:

1. **Keystore rilis Android**: buat keystore, salin
   `android/key.properties.example` menjadi `android/key.properties`, isi path
   dan password. File ini sudah di-ignore git.
2. **Google Sign-In**:
   - Isi `GOOGLE_CLIENT_ID` di environment backend dan
     `--dart-define=GOOGLE_CLIENT_ID=...` saat build Flutter.
   - Android: tambahkan `google-services.json` bila memakai Firebase, atau
     daftarkan SHA-1 rilis di Google Cloud Console.
   - iOS: tambahkan `CFBundleURLSchemes` berisi reversed client ID di
     `ios/Runner/Info.plist`.
3. **Produksi**: isi `deploy/.env` dengan secret asli, pastikan
   `DEBUG=false`, `AUTO_MIGRATE=true`, dan `CORS_ORIGINS` hanya berisi origin
   web yang dipakai.
4. **Skala horizontal**: rate limiter saat ini per proses. Bila API dijalankan
   lebih dari satu instance, pindahkan pembatasan ke reverse proxy/edge atau
   store bersama (mis. Redis).
5. **iOS bundle identifier**: masih `com.example.kumi`; ganti di Xcode sebelum
   rilis App Store.
