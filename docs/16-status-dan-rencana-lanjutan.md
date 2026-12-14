# Kumi — Status Progres & Rencana Lanjutan

| Atribut | Keterangan |
|---|---|
| **Versi** | 1.1 |
| **Tanggal** | 14 Desember 2026 |
| **Audit terakhir** | 14 Desember 2026 |
| **Status proyek** | MVP selesai secara kode; admin lokal terverifikasi; deploy produksi dan rilis APK belum |
| **Dokumen terkait** | [`BRD.md`](BRD.md), [`PRD.md`](PRD.md), [`02-architecture-deployment.md`](02-architecture-deployment.md), [`12-sprint-log.md`](12-sprint-log.md), [`14-manual-steps.md`](14-manual-steps.md) |

Dokumen ini menjadi acuan tunggal untuk menjawab: **sudah sampai mana proyek ini,
apa yang masih kurang, dan apa langkah berikutnya secara berurutan.**

---

## 1. Ringkasan status

Kumi sudah berada pada tahap **kode MVP lengkap + web admin**, dengan automated
test lulus dan panel admin terverifikasi di lingkungan lokal. Yang belum selesai
adalah tahap **rilis**: deploy produksi, login Google di perangkat nyata, UAT
perangkat, dan publikasi APK.

| Area | Status | Bukti audit 14 Desember 2026 |
|---|---|---|
| Aplikasi Flutter | ✅ Selesai kode | 19 test lulus; `flutter analyze` tanpa error/warning (22 info deprecation) |
| API FastAPI | ✅ Selesai kode | 72 pytest lulus; ruff bersih; migrasi `0001 → 0002` |
| Web Laravel (landing + admin) | ✅ Selesai kode, admin lokal terverifikasi | 17 feature test lulus; Pint bersih; login admin dan 5 halaman admin mengembalikan `200` |
| Docker Compose dev/produksi | ✅ Siap | Compose v2.39.2; stack dev berjalan (`db`, `api`, `web`); web di `:8080` |
| Dokumentasi | ✅ Diperbarui | BRD/PRD v1.1, arsitektur v2.1, API reference v1.3, dokumen ini v1.1 |
| Google Sign-In | 🟡 Terkonfigurasi, belum diuji perangkat | Web client ID ada di `deploy/.env`, `backend/.env`, dan container API; endpoint menolak token invalid dengan `401 INVALID_GOOGLE_TOKEN` |
| Deploy produksi | ⬜ Belum | `dbluesc.site` masih GitHub Pages; `/admin/login` 404; `api.dbluesc.site` belum ada di DNS |
| Rilis APK | ⬜ Belum | 0 tag, 0 GitHub Release; signing secrets/variables sudah disiapkan |
| UAT browser & perangkat | 🟡 Sebagian | Login admin, dashboard, pengguna, tugas, badge, dialog sudah dicek lokal; UAT perangkat belum |
| CI GitHub Actions | 🟡 Perlu verifikasi ulang | Run terakhir gagal karena fixture test memakai `admin@kumi.local`; sudah diperbaiki lokal (72 lulus) |

**Kesimpulan satu baris:** proyek siap dipakai di lokal dan panel admin sudah
berfungsi, tetapi belum siap diumumkan sebagai rilis publik karena produksi,
Google Sign-In perangkat, dan APK belum diverifikasi.

---

## 2. Yang sudah selesai

### 2.1 Aplikasi mobile (Flutter)

- Login email + kata sandi (daftar dan masuk) serta Google Sign-In opsional.
- Home: sapaan, progres harian, tugas berikutnya, dialog maskot.
- CRUD tugas, filter tanggal/status, paginasi, tandai selesai.
- Streak harian, badge pencapaian, profil dan edit nama.
- Notifikasi lokal sebelum tenggat.
- Pengaturan alamat server dari layar masuk + tes koneksi.
- GraphQL sebagai transport utama, REST sebagai fallback (`USE_GRAPHQL`).
- Tampilan memakai warna solid; gradasi latar login/splash/dialog sudah dihapus.

### 2.2 API (FastAPI)

- GraphQL `/graphql` + REST `/api/v1/**` dengan service layer yang sama.
- Auth: register, login email, Google ID token, JWT HS256.
- Peran `user`/`admin`, status `is_active`, `last_login_at`.
- Endpoint admin `/api/v1/admin/**`: overview, pengguna, tugas, badge, dialog.
- Pengamanan: admin tidak bisa menonaktifkan diri sendiri; admin aktif terakhir
  tidak bisa dihapus; akun nonaktif langsung ditolak (`403 ACCOUNT_DISABLED`).
- Migrasi Alembic, seed idempoten, provisioning admin dari environment.
- Rate limit auth dan endpoint umum, error contract konsisten.
- Validasi `ADMIN_EMAIL` memakai `EmailStr`, sehingga domain khusus seperti
  `.local`/`.test` ditolak sejak startup.
- Password admin boleh 8 karakter saat `DEBUG=true`; produksi tetap minimal 12.

### 2.3 Web (Laravel)

- Landing page resmi di `/` (tanpa tautan admin).
- Login admin di `/admin/login`; JWT disimpan di sesi server (tidak ke browser).
- Halaman: ringkasan, pengguna (daftar/detail/ubah), tugas, badge, dialog.
- `robots.txt` memblokir `/admin`; halaman admin `noindex, nofollow`.
- Layout responsif desktop/mobile.

Hasil verifikasi lokal 14 Desember 2026:

| Uji | Hasil |
|---|---|
| Landing `GET /` | `200`, tidak ada tautan `/admin/login` |
| Login admin `admin@kumi.dev` | Berhasil, redirect ke `/admin` |
| Dashboard `/admin` | `200`, statistik tampil |
| `/admin/users` | `200` |
| `/admin/tasks` | `200` |
| `/admin/achievements` | `200` |
| `/admin/dialogs` | `200` |
| Password salah | Pesan **“Email atau password salah.”** |
| API overview/users/tasks | `200` setelah baris admin tidak valid dihapus |

### 2.4 Deployment dan kualitas

- `deploy/docker-compose.yml` (prod: db + api + web + caddy).
- `deploy/docker-compose.dev.yml` (dev: db + api + web; API :8000, web :8080).
- Caddy memisahkan `WEB_DOMAIN` dan `API_DOMAIN` dengan HTTPS otomatis.
- CI GitHub Actions: backend, web, flutter, dan validasi compose/build image.
- Workflow rilis APK dipicu tag `v*` (atau manual).
- `landing/` dipertahankan sebagai arsip desain; workflow GitHub Pages sudah
  dihapus dari repo.
- Image web memakai `.dockerignore` dan membersihkan `bootstrap/cache/*.php`
  agar build `--no-dev` tidak gagal karena provider `laravel/boost`.

### 2.5 Temuan dan perbaikan audit 14 Desember 2026

1. **Panel admin error 500.** Database masih memiliki user lama
   `admin@kumi.local`. Email `.local` tidak valid menurut `EmailStr`, sehingga
   serialisasi daftar pengguna gagal dan dashboard ikut error.
   **Perbaikan:** baris tersebut dihapus; overview dan daftar pengguna kembali `200`.
2. **Test config memakai domain `.local`.** Empat test gagal setelah validasi
   email admin ditambahkan.
   **Perbaikan:** fixture test memakai `admin@kumi.dev` dan ditambah test khusus
   yang memastikan `.local` ditolak.
3. **Docker network error `enable_ipv4/enable_ipv6 changed`.** Penyebabnya
   `docker-compose` 1.29 dengan Docker daemon baru.
   **Perbaikan:** Compose v2.39.2 sudah tersedia dan dipakai; stack dev berjalan
   normal, termasuk port web `8080`.
4. **Container web belum berjalan.** Saat audit hanya `api` dan `db` yang aktif.
   **Perbaikan:** `web` dijalankan ulang dan port `8080` sekarang terpublikasi.
5. **Google OAuth sudah dikonfigurasi.** Web client ID tersedia di
   `deploy/.env`, `backend/.env`, dan environment container API. Endpoint
   `/api/v1/auth/google` menolak token invalid dengan `401`, bukan error
   konfigurasi kosong. Uji login Google di perangkat masih pending.
6. **GitHub Actions.** Run terakhir (`19b9f13`) gagal di job backend karena
   fixture test di atas. Perbaikan sudah ada di working tree; commit berikutnya
   perlu memastikan CI hijau.

---

## 3. Yang belum selesai (gap)

| # | Gap | Status | Dampak | Dokumen acuan |
|---|---|---|---|---|
| G-01 | Deploy produksi belum dilakukan | ⬜ | Situs/API belum publik | `02-architecture-deployment.md` §7 |
| G-02 | Google Sign-In belum diuji dengan akun/perangkat nyata | 🟡 | Client ID sudah ada, tetapi tombol Google belum terbukti | `14-manual-steps.md` §2 |
| G-03 | APK belum dirilis | ⬜ | Tombol unduh belum berfungsi | `14-manual-steps.md` §3 |
| G-04 | UAT browser/operator belum lengkap | 🟡 | Halaman utama sudah dicek; CRUD dan logout belum | `PRD.md` §14.2 |
| G-05 | UAT perangkat & notifikasi belum | ⬜ | Notifikasi belum terbukti di HP nyata | `PRD.md` §14.3 |
| G-06 | Release signing belum dibuktikan lewat rilis | 🟡 | Secrets/variables sudah diisi; workflow belum dijalankan | `14-manual-steps.md` §3 |
| G-07 | Pemulihan kata sandi mandiri belum ada | ⬜ | Di luar MVP | `BRD.md` §4.2 |
| G-08 | Integration/E2E MariaDB + browser belum | ⬜ | Regresi integrasi belum tertangkap | `PRD.md` §14.1 |
| G-09 | GitHub Pages masih melayani `dbluesc.site` | ⬜ | Landing statis menutupi Laravel; `/admin/login` 404 | Bagian 5 Tahap C |

---

## 4. Peta environment

| Keperluan | File | Dibaca oleh |
|---|---|---|
| Docker dev & produksi | `deploy/.env` | `docker compose` |
| API lokal tanpa Docker | `backend/.env` | `uvicorn` |
| Web lokal tanpa Docker | `webapp/.env` | `php artisan serve` |
| Template | `deploy/.env.example`, `backend/.env.example`, `webapp/.env.example` | disalin menjadi `.env` |

Aturan:

- Saat memakai Docker, **hanya `deploy/.env`** yang berlaku.
- Jangan commit `.env`, `vendor/`, `storage/`, `database/*.sqlite`, atau keystore.
- Variabel wajib Docker: `MARIADB_*`, `JWT_SECRET`, `APP_KEY`, `WEB_DOMAIN`,
  `API_DOMAIN`. Untuk admin: `ADMIN_EMAIL`, `ADMIN_PASSWORD` (≥ 12 karakter;
  ≥ 8 saat `DEBUG=true`), `ADMIN_NAME`.
- Untuk Google: `GOOGLE_CLIENT_ID` diisi **Web client ID**, bukan Android
  client ID. Nilai yang sama dipakai backend dan `--dart-define` Flutter.
- Kredensial admin pengembangan diisi langsung di `deploy/.env` (tidak
  di-commit). Kata sandi pendek hanya berlaku saat `DEBUG=true`.
- Pakai domain email valid (mis. `admin@kumi.dev`); `.local`/`.test` ditolak
  validasi `EmailStr` sehingga login berakhir `422 Data tidak valid`.
- Mobile memakai `API_BASE_URL`, bukan `KUMI_API_URL`. Untuk emulator Android:
  `http://10.0.2.2:8000`; untuk produksi: `https://api.<domain>`.

---

## 5. Rencana lanjutan (berurutan)

### Tahap A — Verifikasi lokal dengan Docker — ✅ selesai

**Tujuan:** memastikan seluruh stack berjalan sebelum menyentuh server.

```bash
cd /home/dafarafi/pemob/project/kumi
docker compose -f deploy/docker-compose.dev.yml up -d --build
# atau
make dev-up
```

Compose v2 (2.39.2) sudah tersedia. Tidak perlu lagi
`COMPOSE=docker-compose`.

**Kriteria selesai — terverifikasi 14 Desember 2026:**

- [x] `http://localhost:8000/health` → `{"status":"ok"}`.
- [x] `http://localhost:8080/` tampil dan **tidak** ada tautan admin.
- [x] `http://localhost:8080/admin/login` bisa dibuka dan login berhasil.
- [x] Halaman ringkasan/pengguna/tugas/badge/dialog mengembalikan `200`.
- [x] Password salah menampilkan pesan aman.
- [ ] Login dengan akun non-admin ditolak — belum diuji manual.
- [x] Hentikan dengan `make dev-down` / `docker compose ... down`.

### Tahap B — QA panel admin (browser) — 🟡 sebagian

**Tujuan:** memverifikasi perilaku panel di browser nyata, bukan hanya test.

Checklist:

- [x] Landing page tampil; tautan admin tidak ada.
- [x] Login: halaman terbuka; password salah menampilkan pesan aman.
- [x] Ringkasan: dashboard tampil dan statistik masuk akal.
- [x] Daftar pengguna, tugas, badge, dan dialog terbuka.
- [ ] Pengguna: cari, filter peran/status, paginasi, buka detail.
- [ ] Pengguna: ubah peran/status; percobaan pada akun sendiri ditolak.
- [ ] Nonaktifkan pengguna: login dan token lama ditolak.
- [ ] Tugas: cari/filter status, hapus tugas.
- [ ] Badge: tambah/ubah/hapus; kode duplikat ditolak `409`.
- [ ] Dialog: tambah/ubah/hapus, aktif/nonaktif.
- [ ] Logout menghapus sesi dan kembali ke halaman login.
- [ ] Tidak ada JWT di localStorage/HTML/cookie yang bisa dibaca JavaScript.

**Bukti:** hasil audit lokal dicatat di §2.3; item yang belum dicentang masih
perlu diuji manual.

### Tahap C — Deploy produksi ke VPS — ⬜ berikutnya

**Tujuan:** situs dan API dapat diakses publik melalui HTTPS.

**Kondisi saat audit:**

- `https://dbluesc.site/` masih dilayani **GitHub Pages** (`server: GitHub.com`).
- `https://dbluesc.site/admin/login` → `404`.
- `api.dbluesc.site` belum ada di DNS; `/health` tidak terjangkau.
- Artinya Laravel/FastAPI produksi belum menggantikan landing statis.

Prasyarat:

- VPS Ubuntu 22.04/24.04, Docker + Compose v2, port 80/443 terbuka.
- DNS `A` untuk domain web dan `api.<domain>` mengarah ke IP VPS.
- GitHub Pages untuk domain tersebut dinonaktifkan/dilepas.

Langkah ringkas:

```bash
sudo mkdir -p /opt/kumi && sudo chown "$USER":"$USER" /opt/kumi
git clone <repo-url> /opt/kumi
cd /opt/kumi/deploy
cp .env.example .env
nano .env      # isi semua nilai, termasuk APP_KEY dan ADMIN_*
chmod 600 .env
docker compose up -d --build
docker compose ps
```

**Kriteria selesai:**

- `https://api.<domain>/health` → `ok`.
- `https://<domain>/` → landing Laravel tampil, aset CSS/SVG dimuat.
- `https://<domain>/admin/login` → login admin berhasil.
- Sertifikat HTTPS valid; port 8000/3306 tidak terbuka.
- `ADMIN_PASSWORD` bukan nilai contoh dan `DEBUG=false`.

### Tahap D — Google Sign-In nyata — 🟡 terkonfigurasi

**Tujuan:** tombol Google terbukti bekerja di perangkat.

Sudah dilakukan:

- OAuth Web client ID dibuat dan diisi ke `deploy/.env`, `backend/.env`, dan
  environment container API.
- OAuth Android client didaftarkan dengan package `com.kumi.app` + SHA-1 debug.
- Endpoint `/api/v1/auth/google` menolak token invalid dengan
  `401 INVALID_GOOGLE_TOKEN`, menandakan konfigurasi tidak kosong.
- GitHub repository variables disiapkan: `GOOGLE_CLIENT_ID`, `API_BASE_URL`.
- GitHub repository secrets signing disiapkan.

Belum dilakukan:

- [ ] Uji login Google end-to-end di emulator/HP dengan Google Play Services.
- [ ] Pastikan SHA-1 rilis juga terdaftar.
- [ ] Pastikan consent screen dan test user benar.

**Kriteria selesai:** login Google berhasil end-to-end di perangkat fisik; email
belum terverifikasi ditolak `401 EMAIL_NOT_VERIFIED`.

### Tahap E — Rilis APK — ⬜ menunggu C dan D

**Tujuan:** tombol unduh di landing berfungsi.

Prasyarat signing (GitHub Secrets):

| Secret | Isi |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | keystore `.jks` yang di-base64 |
| `ANDROID_STORE_PASSWORD` | password keystore |
| `ANDROID_KEY_ALIAS` | alias key, mis. `kumi` |
| `ANDROID_KEY_PASSWORD` | password key |

Prasyarat konfigurasi:

- Variable `API_BASE_URL` mengarah ke API HTTPS yang sudah live.
- Variable `GOOGLE_CLIENT_ID` berisi Web client ID.
- APK rilis memakai HTTPS; manifest rilis tidak mengizinkan HTTP cleartext.

Rilis:

```bash
git tag v1.0.0
git push origin v1.0.0
```

**Kriteria selesai:**

- Workflow `Release APK` hijau.
- GitHub Release memuat `kumi.apk` dan `kumi.apk.sha256`.
- Tombol unduh di landing mengunduh APK rilis terbaru.
- APK terpasang dan bisa login ke API produksi.

### Tahap F — UAT perangkat

**Tujuan:** memvalidasi pengalaman nyata sebelum demo.

- Pasang APK di Android 13+.
- Uji register/login email, Google, pemulihan sesi, logout.
- Uji CRUD tugas, filter, tandai selesai, streak, badge, dialog.
- Uji notifikasi lokal muncul sebelum tenggat.
- Uji kondisi jaringan buruk/API mati (pesan error ramah).

**Kriteria selesai:** seluruh skenario PRD §14.2/§14.3 lulus atau gap tercatat
dengan keputusan.

### Tahap G — Pasca-MVP (opsional)

- Pemulihan kata sandi mandiri.
- Push notification.
- Dark mode.
- Integrasi kalender.
- Multi-bahasa.
- Integration/E2E test dengan MariaDB dan browser.

---

## 6. Urutan eksekusi yang disarankan

1. **Selesaikan perbaikan audit** — commit test config, pastikan CI hijau.
2. **B** — lengkapi QA panel admin (CRUD, logout, non-admin).
3. **C** — deploy produksi: DNS, matikan GitHub Pages, jalankan Laravel + API.
4. **D** — uji Google Sign-In di perangkat dengan API produksi.
5. **E** — rilis APK dari tag `v1.0.0`.
6. **F** — UAT perangkat.
7. **G** — backlog pasca-MVP.

Jangan menunggu semua sempurna untuk demo lokal: A dan sebagian B sudah cukup.
Tetapi **jangan merilis APK sebelum C selesai**, karena `API_BASE_URL` rilis
harus menunjuk API HTTPS yang benar-benar hidup.

---

## 7. Definisi selesai rilis MVP

Rilis dianggap selesai bila seluruh poin berikut terpenuhi:

- [ ] Landing dan admin dapat diakses publik via HTTPS.
- [ ] Login admin berfungsi dengan kredensial kuat non-contoh.
- [ ] Login email dan Google berfungsi di perangkat fisik.
- [ ] CRUD tugas, streak, badge, dan dialog terverifikasi.
- [ ] Notifikasi lokal muncul di perangkat uji.
- [ ] APK bertanda tangan tersedia di GitHub Release dan dapat diunduh dari
      landing.
- [x] `pytest`, `php artisan test`, `pint`, `flutter analyze`, dan
      `flutter test` lulus di lingkungan lokal.
- [x] Tidak ada secret pada repositori.
- [ ] README dan dokumen status ini diperbarui pada commit rilis.

---

## 8. Risiko dan catatan

| Risiko | Mitigasi |
|---|---|
| Kredensial admin lemah/tertinggal | Produksi wajib ≥ 12 karakter; kata sandi pendek hanya saat `DEBUG=true`; rotasi sebelum demo; jangan commit `.env` |
| User lama dengan email tidak valid merusak admin | Sudah dibersihkan; `ADMIN_EMAIL` sekarang divalidasi `EmailStr`; pertahankan test regresinya |
| API produksi belum live saat APK dirilis | Deploy C lebih dulu; isi `API_BASE_URL` dengan domain HTTPS nyata |
| GitHub Pages masih menutupi domain web | Nonaktifkan custom domain Pages sebelum mengarahkan DNS ke VPS |
| APK debug-signed / HTTP cleartext | Isi 4 secrets signing; gunakan HTTPS untuk rilis |
| Sesi admin bocor | JWT hanya di sesi server; cookie `HttpOnly`/`Secure`; CSRF aktif |
| Perbedaan SQLite vs MariaDB | Jalankan compose dev/prod dan uji alur utama |
| Compose v1 tidak kompatibel dengan Docker baru | Gunakan Compose v2 (`docker compose` / `make dev-up`) |

---

## 9. Referensi

| Dokumen | Isi |
|---|---|
| [`README.md`](../README.md) | Cara menjalankan seluruh komponen |
| [`BRD.md`](BRD.md) | Kebutuhan bisnis dan aturan |
| [`PRD.md`](PRD.md) | Functional requirements, UAT, status implementasi |
| [`02-architecture-deployment.md`](02-architecture-deployment.md) | Arsitektur dan langkah deploy |
| [`03-database-erd.md`](03-database-erd.md) | Skema dan migrasi |
| [`04-api-contract.md`](04-api-contract.md) | Kontrak REST |
| [`09-graphql.md`](09-graphql.md) | Kontrak GraphQL |
| [`12-sprint-log.md`](12-sprint-log.md) | Riwayat pekerjaan per sprint |
| [`13-api-reference.md`](13-api-reference.md) | Referensi REST + GraphQL + admin |
| [`14-manual-steps.md`](14-manual-steps.md) | Langkah manual rilis |
| [`webapp/README.md`](../webapp/README.md) | Setup web Laravel |

**Akhir Dokumen — Status Progres v1.1**
