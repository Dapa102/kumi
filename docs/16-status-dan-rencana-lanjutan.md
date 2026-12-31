# Kumi — Status Progres & Rencana Lanjutan

| Atribut | Keterangan |
|---|---|
| **Versi** | 1.3 |
| **Tanggal** | 31 Desember 2026 |
| **Audit terakhir** | 31 Desember 2026 (publik & test lokal) |
| **Status proyek** | MVP selesai secara kode dan 135 test lulus; panel admin lulus QA browser 14 Des; deploy produksi, rilis APK, dan UAT perangkat belum |
| **Dokumen terkait** | [`BRD.md`](BRD.md), [`PRD.md`](PRD.md), [`02-architecture-deployment.md`](02-architecture-deployment.md), [`12-sprint-log.md`](12-sprint-log.md), [`14-manual-steps.md`](14-manual-steps.md), [`17-hasil-audit-31-desember-2026.md`](17-hasil-audit-31-desember-2026.md) |

Dokumen ini menjadi acuan tunggal untuk menjawab: **sudah sampai mana proyek ini,
apa yang masih kurang, dan apa langkah berikutnya secara berurutan.**

---

## 1. Ringkasan status

Kumi sudah berada pada tahap **kode MVP lengkap + web admin**, dengan 135
automated test lulus, panel admin LOLOS QA browser end-to-end (14 Desember),
dan CI hijau. Audit publik 31 Desember 2026 memastikan tahap **rilis** belum
dimulai: `dbluesc.site` masih GitHub Pages, `/admin/login` 404,
`api.dbluesc.site` belum ada di DNS, dan belum ada tag/Release sehingga tombol
APK belum bisa mengunduh apa pun.

| Area | Status | Bukti audit 31 Desember 2026 |
|---|---|---|
| Aplikasi Flutter | ✅ Selesai kode | 37 test lulus (dijalankan ulang 31 Des; repository REST, auth, widget); `flutter analyze` tanpa error/warning (22 info deprecation) |
| API FastAPI | ✅ Selesai kode | 72 pytest lulus (31 Des); ruff check dan format bersih; migrasi `0001 → 0002` |
| Web Laravel (landing + admin) | ✅ Selesai kode + QA browser | 26 feature test lulus (31 Des); Pint bersih; QA browser 14 Des (19 pemeriksaan) belum diulang 31 Des karena Docker daemon tidak tersedia |
| Docker Compose dev/produksi | ✅ Siap | Compose v2.39.2; stack dev terakhir berjalan 14 Des (`db`, `api`, `web`); daemon Docker tidak tersedia saat audit 31 Des |
| Dokumentasi | ✅ Diperbarui | BRD/PRD v1.1, arsitektur v2.1, API reference v1.3, dokumen ini v1.3 |
| Google Sign-In | 🟡 Terkonfigurasi, belum diuji perangkat | Web client ID ada di `deploy/.env`, `backend/.env`, dan container API; endpoint menolak token invalid dengan `401 INVALID_GOOGLE_TOKEN` |
| Deploy produksi | ⬜ Belum | `dbluesc.site` masih GitHub Pages (`server: GitHub.com`); `/admin/login` 404; `api.dbluesc.site` belum ada di DNS |
| Rilis APK | ⬜ Belum | 0 tag, 0 GitHub Release; `releases/latest` `302` ke daftar rilis kosong; tombol "Unduh APK" belum mengunduh APK |
| UAT browser & perangkat | 🟡 Browser ✅, perangkat ⬜ | Semua checklist admin lulus lokal 14 Des; UAT perangkat belum |
| CI GitHub Actions | ✅ Hijau | Run `7b8c7fd` sukses (backend, web, flutter, docker); tidak ada perubahan kode setelahnya |

**Kesimpulan satu baris:** kode dan test sudah siap, tetapi situs publik belum
menyajikan Laravel/admin, API publik belum hidup, dan belum ada APK yang bisa
diunduh — proyek berada di batas antara **selesai kode** dan **mulai rilis**.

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
- 37 test: widget (TaskCard, progress bar, badge), repository REST, GraphQL,
  auth (simpan/hapus token), dan pengaturan server.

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
- 26 feature test: auth admin, landing, filter/paginasi, detail/ubah pengguna,
  hapus tugas, CRUD badge/dialog, konflik `409`, error `403`/`500`, token
  kedaluwarsa, dan `noindex`.

Hasil verifikasi lokal 14 Desember 2026:

| Uji | Hasil |
|---|---|
| Landing `GET /` | `200`, tidak ada tautan `/admin/login` |
| Login admin `admin@kumi.dev` | `302` + dashboard tampil |
| Dashboard `/admin` | `200`, statistik tampil |
| `/admin/users` | `200` |
| `/admin/tasks` | `200` |
| `/admin/achievements` | `200` |
| `/admin/dialogs` | `200` |
| Password salah | Pesan **“Email atau password salah.”** |
| Login akun non-admin | Ditolak: **“Akun ini bukan admin…”** |
| Filter pengguna `q` + `role` + `active` | `200`, baris `admin@kumi.dev` muncul |
| Detail pengguna `/admin/users/7` | `200` |
| Ubah peran akun sendiri | Ditolak API `403`; peran tetap `admin`; sesi panel tetap hidup |
| Filter tugas `q` + `status` | `200` |
| Hapus tugas | `302`, baris tugas hilang dari database |
| Badge tambah/ubah/hapus | `302`; data tersimpan, berubah, lalu terhapus |
| Badge kode duplikat | Ditolak; jumlah baris tetap 1 |
| Dialog tambah/ubah/hapus | `302`; konteks berubah `morning → night`, lalu terhapus |
| Logout | Sesi dihapus; `/admin` kembali `302` ke login |
| Token JWT di HTML | Tidak ada; sesi disimpan pada cookie `kumi-session` ber-`HttpOnly` |
| Akun dinonaktifkan | Login dan token lama sama-sama ditolak `403 ACCOUNT_DISABLED` |
| API overview/users/tasks | `200` setelah baris admin tidak valid dihapus |

Seluruh baris di atas dijalankan otomatis lewat skrip QA curl sementara
(session cookie jar + CSRF token) dan diperkuat pemeriksaan langsung ke
database lewat container API.

### 2.4 Deployment dan kualitas

- `deploy/docker-compose.yml` (prod: db + api + web + caddy).
- `deploy/docker-compose.dev.yml` (dev: db + api + web; API :8000, web :8080).
- Caddy memisahkan `WEB_DOMAIN` dan `API_DOMAIN` dengan HTTPS otomatis.
- CI GitHub Actions: backend, web, flutter, dan validasi compose/build image.
  Run terakhir `7b8c7fd` (14 Desember 2026, run `49230941528`) sukses di
  keempat job; tidak ada perubahan kode setelahnya.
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
6. **GitHub Actions gagal pada `19b9f13`.** Job backend merah karena fixture
   test domain `.local` di atas.
   **Perbaikan:** commit `8cb1831` + `958ebdb`; run CI `958ebdb` **sukses**
   di keempat job (backend, web, flutter, docker).
7. **Kesalahan 403 melempar admin keluar dari sesi.** Handler panel
   membersihkan sesi untuk semua `401` **dan** `403`. Akibatnya percobaan sah
   seperti menurunkan peran akun sendiri (ditolak `403 FORBIDDEN`) membuat
   operator ter-logout tanpa penjelasan.
   **Perbaikan:** sesi hanya dibersihkan pada `401` atau `403
   ACCOUNT_DISABLED`; `403` aturan bisnis kini ditampilkan sebagai error dan
   sesi tetap hidup. Ditambah test regresi
   `test_forbidden_business_rule_keeps_admin_session`.
8. **QA panel admin lengkap.** Alur yang sebelumnya belum diuji kini
   terverifikasi: filter/detail/ubah pengguna, penolakan akun non-admin,
   penonaktifan akun (login dan token lama ditolak), filter/hapus tugas,
   CRUD badge termasuk duplikat, CRUD dialog, logout, serta pengecekan tidak
   ada JWT di HTML dan cookie sesi ber-`HttpOnly`.
9. **Cakupan test diperluas agar hasilnya valid dan regresi tertangkap.**
   Sebelumnya Flutter hanya punya 19 test (kebanyakan widget) dan Laravel 18
   feature test. Ditambahkan 18 test Flutter dan 8 test Laravel (rincian §2.6).

### 2.6 Cakupan pengujian per 31 Desember 2026

| Suite | Jumlah | Cakupan utama |
|---|---|---|
| Backend `pytest` | 72 | Auth, tugas, profil, streak, badge, dialog, GraphQL, admin, config |
| Laravel `php artisan test` | 26 | Login admin, landing, filter/paginasi, detail/ubah pengguna, hapus tugas, CRUD badge/dialog, konflik `409`, error `403`/`500`, token kedaluwarsa, `noindex` |
| Flutter `flutter test` | 37 | Widget TaskCard/progress/badge, repository GraphQL, repository REST (filter, CRUD, gamifikasi, error), auth (token tersimpan/terhapus), pengaturan server |
| Total | **135** | Semua lulus di lingkungan lokal, dijalankan ulang 31 Des 2026 |

Perintah verifikasi:

```bash
make test                 # backend + Laravel + Flutter
cd backend && .venv/bin/ruff check app tests
cd backend && .venv/bin/ruff format --check app tests
cd webapp && ./vendor/bin/pint --test
flutter analyze
```

QA browser tambahan dijalankan terhadap stack Docker lokal (bukan mock) pada
14 Desember 2026: login admin, filter/detail/ubah pengguna, tolak akun
non-admin, nonaktifkan akun, filter/hapus tugas, CRUD badge/dialog, logout, dan
pengecekan cookie sesi — 19 pemeriksaan lulus. Pada 31 Desember 2026 daemon
Docker tidak tersedia di environment audit, sehingga QA browser tidak diulang;
seluruh automated test tetap dijalankan dan lulus.

### 2.7 Desain panel admin

Panel admin memakai **Laravel Blade + controller + CSS custom**, bukan
Filament. Alasannya, data dan aturan bisnis berada di FastAPI; panel hanya BFF
yang memanggil `/api/v1/admin/**` dengan JWT sesi server. Filament terlalu
terikat pada Eloquent dan akan menduplikasi model/aturan yang sudah ada.

**Struktur halaman:**

- **Login** (`/admin/login`): layout terbelah — panel kiri `auth-hero` berisi
  identitas Kumi dan ringkasan fungsi admin, panel kanan `auth-card` berisi
  form email/kata sandi. Tidak ada tautan dari landing page.
- **Ringkasan** (`/admin`): 4 kartu statistik utama (total pengguna, pengguna
  baru 7 hari, total tugas, tingkat penyelesaian), statistik ringkas (selesai
  hari ini, akun admin, badge, dialog), serta daftar pengguna dan tugas terbaru.
- **Pengguna** (`/admin/users`): pencarian nama/email, filter peran dan status
  aktif, paginasi. Halaman detail (`/admin/users/{id}`) menampilkan profil,
  statistik, tugas terbaru, dan form ubah peran/status.
- **Tugas** (`/admin/tasks`): pencarian, filter status, daftar tugas beserta
  pemilik, dan aksi hapus.
- **Badge** (`/admin/achievements`): daftar, tambah, edit, hapus; field kode,
  nama, deskripsi, ikon, tipe/nilai kriteria. Kode duplikat ditolak `409`.
- **Dialog** (`/admin/dialogs`): daftar, tambah, edit, hapus; field konteks,
  teks, dan status aktif.

**Visual:** sidebar vertikal gelap (`#2c2925`), latar krem hangat
(`--admin-surface: #f6f2ec`), aksen tanah liat (`--admin-primary: #c4754f`),
kartu putih, dan warna solid tanpa gradasi. Navigasi sidebar: Ringkasan,
Pengguna, Tugas, Badge, Dialog, tautan "Lihat situs", dan tombol keluar.
Breakpoint responsif di 1080px (grid dua kolom), 860px (sidebar menjadi drawer
dengan tombol menu, login satu kolom), dan 560px (grid satu kolom, form dan
filter menumpuk).

**Keamanan:** JWT hanya disimpan di sesi server, cookie `kumi-session`
ber-`HttpOnly` (dan `Secure` di produksi), CSRF aktif, login di-throttle
10 percobaan/menit, halaman `noindex, nofollow` dan `robots.txt` memblokir
`/admin`. Akun non-admin dan akun nonaktif ditolak. Admin tidak dapat
menurunkan/menonaktifkan akun sendiri, dan admin aktif terakhir dilindungi.
Error aturan bisnis `403` ditampilkan tanpa menghapus sesi; hanya `401` atau
`403 ACCOUNT_DISABLED` yang mengakhiri sesi.

### 2.8 Audit publik 31 Desember 2026

| Pemeriksaan | Hasil |
|---|---|
| DNS `dbluesc.site` | `185.199.108–111.153` (GitHub Pages) |
| `https://dbluesc.site/` | `200`, `server: GitHub.com`; landing statis memuat tautan "Unduh APK" ke `github.com/Dapa102/kumi/releases/latest` |
| `https://dbluesc.site/admin/login` | `404` |
| `https://dbluesc.site/robots.txt` | `404` |
| DNS `api.dbluesc.site` | tidak resolve |
| `https://api.dbluesc.site/health` | tidak terjangkau (`000`) |
| GitHub Releases / tags | 0 rilis, 0 tag |
| `releases/latest` | `302` ke `https://github.com/Dapa102/kumi/releases` (daftar kosong), jadi tombol APK belum mengunduh berkas |
| GitHub Actions | CI `7b8c7fd` hijau; 135 test lokal lulus 31 Des |
| Docker lokal | daemon tidak tersedia (`/var/run/docker.sock` tidak ada); QA browser tidak diulang |

**Artinya:** tombol unduh di situs publik sudah tampil, tetapi belum ada APK
yang bisa diunduh, dan domain publik masih dilayani GitHub Pages alih-alih
Laravel produksi. Ini gap rilis, bukan gap fitur aplikasi.

---

## 3. Yang belum selesai (gap)

| # | Gap | Status | Dampak | Dokumen acuan |
|---|---|---|---|---|
| G-01 | Deploy produksi belum dilakukan | ⬜ | Situs/API belum publik | `02-architecture-deployment.md` §7 |
| G-02 | Google Sign-In belum diuji dengan akun/perangkat nyata | 🟡 | Client ID sudah ada, tetapi tombol Google belum terbukti | `14-manual-steps.md` §2 |
| G-03 | APK belum dirilis | ⬜ | 0 tag/Release; tombol unduh belum mengunduh APK | `14-manual-steps.md` §3 |
| G-04 | UAT browser/operator | ✅ | Seluruh checklist admin lulus 14 Des 2026 | `PRD.md` §14.2 |
| G-05 | UAT perangkat & notifikasi belum | ⬜ | Notifikasi belum terbukti di HP nyata | `PRD.md` §14.3 |
| G-06 | Release signing belum dibuktikan lewat rilis | 🟡 | Secrets/variables sudah diisi; menunggu tag `v1.0.0` setelah API produksi live | `14-manual-steps.md` §3 |
| G-07 | Pemulihan kata sandi mandiri belum ada | ⬜ | Di luar MVP | `BRD.md` §4.2 |
| G-08 | Integration/E2E MariaDB + browser belum | ⬜ | Regresi integrasi belum tertangkap | `PRD.md` §14.1 |
| G-09 | GitHub Pages masih melayani `dbluesc.site` | ⬜ | Landing statis menutupi Laravel; `/admin/login` 404 (terkonfirmasi 31 Des) | Bagian 5 Tahap C |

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
- [x] Login dengan akun non-admin ditolak — terverifikasi pada QA browser
      Tahap B (14 Desember 2026).
- [x] Hentikan dengan `make dev-down` / `docker compose ... down`.

### Tahap B — QA panel admin (browser) — ✅ selesai

**Tujuan:** memverifikasi perilaku panel di browser nyata, bukan hanya test.

Checklist (semua terverifikasi 14 Desember 2026):

- [x] Landing page tampil; tautan admin tidak ada.
- [x] Login: halaman terbuka; password salah menampilkan pesan aman.
- [x] Login akun non-admin ditolak dengan pesan aman.
- [x] Ringkasan: dashboard tampil dan statistik masuk akal.
- [x] Daftar pengguna, tugas, badge, dan dialog terbuka.
- [x] Pengguna: cari, filter peran/status, paginasi, buka detail.
- [x] Pengguna: ubah peran/status; percobaan pada akun sendiri ditolak.
- [x] Nonaktifkan pengguna: login dan token lama ditolak.
- [x] Tugas: cari/filter status, hapus tugas.
- [x] Badge: tambah/ubah/hapus; kode duplikat ditolak.
- [x] Dialog: tambah/ubah/hapus, aktif/nonaktif.
- [x] Logout menghapus sesi dan kembali ke halaman login.
- [x] Tidak ada JWT di localStorage/HTML; cookie sesi ber-`HttpOnly`.

**Bukti:** hasil audit lokal dicatat di §2.3. Satu bug ditemukan dan diperbaiki
selama QA: `403` aturan bisnis tidak lagi melempar admin keluar (§2.5 poin 7).

### Tahap C — Deploy produksi ke VPS — ⬜ berikutnya

**Tujuan:** situs dan API dapat diakses publik melalui HTTPS.

**Kondisi saat audit 31 Desember 2026:**

- `https://dbluesc.site/` masih dilayani **GitHub Pages**
  (`server: GitHub.com`, IP `185.199.108–111.153`).
- `https://dbluesc.site/admin/login` → `404`.
- `api.dbluesc.site` belum ada di DNS; `/health` tidak terjangkau.
- Belum ada tag/Release; tombol "Unduh APK" mengarah ke `releases/latest`
  yang `302` ke daftar rilis kosong.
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

1. **A + perbaikan audit** — ✅ selesai; commit `8cb1831`, `958ebdb`, CI hijau.
2. **B** — ✅ selesai; QA panel admin lengkap, bug `403` diperbaiki.
3. **Verifikasi test** — ✅ 135 test lulus 31 Des, ruff/Pint bersih, CI
   `7b8c7fd` hijau; QA browser belum diulang karena Docker daemon mati.
4. **C** — deploy produksi: DNS, matikan GitHub Pages, jalankan Laravel + API.
5. **D** — uji Google Sign-In di perangkat dengan API produksi.
6. **E** — rilis APK dari tag `v1.0.0`.
7. **F** — UAT perangkat.
8. **G** — backlog pasca-MVP.

Jangan menunggu semua sempurna untuk demo lokal: A dan B sudah selesai.
Tetapi **jangan merilis APK sebelum C selesai**, karena `API_BASE_URL` rilis
harus menunjuk API HTTPS yang benar-benar hidup.

---

## 7. Definisi selesai rilis MVP

Rilis dianggap selesai bila seluruh poin berikut terpenuhi:

- [ ] Landing dan admin dapat diakses publik via HTTPS.
- [ ] Login admin berfungsi dengan kredensial kuat non-contoh.
- [ ] Login email dan Google berfungsi di perangkat fisik.
- [x] Panel admin (filter, detail, ubah, hapus, CRUD badge/dialog, logout)
      terverifikasi di browser lokal.
- [ ] CRUD tugas, streak, badge, dan dialog terverifikasi di perangkat.
- [ ] Notifikasi lokal muncul di perangkat uji.
- [ ] APK bertanda tangan tersedia di GitHub Release dan dapat diunduh dari
      landing.
- [x] `pytest` (72), `php artisan test` (26), `pint`, `flutter analyze`, dan
      `flutter test` (37) lulus di lingkungan lokal.
- [x] CI GitHub Actions hijau pada commit `7b8c7fd` (run `49230941528`).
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
| [`17-hasil-audit-31-desember-2026.md`](17-hasil-audit-31-desember-2026.md) | Snapshot lengkap hasil audit 31 Desember 2026 (test, situs publik, desain admin) |
| [`webapp/README.md`](../webapp/README.md) | Setup web Laravel |

**Akhir Dokumen — Status Progres v1.3**
