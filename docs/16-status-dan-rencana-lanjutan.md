# Kumi — Status Progres & Rencana Lanjutan

| Atribut | Keterangan |
|---|---|
| **Versi** | 1.0 |
| **Tanggal** | 12 Desember 2026 |
| **Status proyek** | MVP selesai secara kode; tahap pra-rilis, verifikasi, dan deploy |
| **Dokumen terkait** | [`BRD.md`](BRD.md), [`PRD.md`](PRD.md), [`02-architecture-deployment.md`](02-architecture-deployment.md), [`12-sprint-log.md`](12-sprint-log.md), [`14-manual-steps.md`](14-manual-steps.md) |

Dokumen ini menjadi acuan tunggal untuk menjawab: **sudah sampai mana proyek ini,
apa yang masih kurang, dan apa langkah berikutnya secara berurutan.**

---

## 1. Ringkasan status

Kumi sudah berada pada tahap **kode MVP lengkap + web admin**, dengan automated
test lulus. Yang belum selesai adalah tahap **rilis**: deploy produksi, login
Google nyata, UAT perangkat, dan publikasi APK.

| Area | Status | Bukti |
|---|---|---|
| Aplikasi Flutter | ✅ Selesai kode | `flutter analyze` tanpa error/warning; 19 test lulus |
| API FastAPI | ✅ Selesai kode | 67 pytest lulus; ruff bersih; migrasi `0001 → 0002` |
| Web Laravel (landing + admin) | ✅ Selesai kode | 17 feature test lulus; Pint bersih |
| Docker Compose dev/produksi | ✅ Siap | `docker-compose config` valid untuk kedua file |
| Dokumentasi | ✅ Diperbarui | BRD/PRD v1.1, arsitektur v2.1, API reference v1.3 |
| Deploy produksi | ⬜ Belum | Butuh VPS + DNS + `.env` produksi |
| Google Sign-In nyata | ⬜ Belum diverifikasi | Butuh OAuth client + SHA-1 perangkat |
| Rilis APK | ⬜ Belum | 0 tag, 0 GitHub Release (dicek 12 Des 2026) |
| UAT browser & perangkat | ⬜ Belum | Checklist ada di `PRD.md` §14.2 dan §14.3 |

**Kesimpulan satu baris:** proyek siap dijalankan lokal dengan Docker dan siap
masuk tahap deploy, tetapi belum siap diumumkan sebagai rilis publik karena APK
dan produksi belum dipublikasikan.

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

### 2.3 Web (Laravel)

- Landing page resmi di `/` (tanpa tautan admin).
- Login admin di `/admin/login`; JWT disimpan di sesi server (tidak ke browser).
- Halaman: ringkasan, pengguna (daftar/detail/ubah), tugas, badge, dialog.
- `robots.txt` memblokir `/admin`; halaman admin `noindex, nofollow`.
- Layout responsif desktop/mobile.

### 2.4 Deployment dan kualitas

- `deploy/docker-compose.yml` (prod: db + api + web + caddy).
- `deploy/docker-compose.dev.yml` (dev: db + api + web; API :8000, web :8080).
- Caddy memisahkan `WEB_DOMAIN` dan `API_DOMAIN` dengan HTTPS otomatis.
- CI GitHub Actions: backend, web, flutter, dan validasi compose/build image.
- Workflow rilis APK dipicu tag `v*` (atau manual).
- `landing/` dipertahankan sebagai arsip desain; GitHub Pages tidak dipakai lagi.

---

## 3. Yang belum selesai (gap)

| # | Gap | Dampak | Dokumen acuan |
|---|---|---|---|
| G-01 | Deploy produksi belum dilakukan | Situs/API belum publik | `02-architecture-deployment.md` §7 |
| G-02 | Google Sign-In belum diuji dengan kredensial nyata | Tombol Google belum terbukti | `14-manual-steps.md` §2 |
| G-03 | APK belum dirilis | Tombol unduh belum berfungsi | `14-manual-steps.md` §3 |
| G-04 | UAT browser/operator belum | Panel admin belum diverifikasi manual | `PRD.md` §14.2 |
| G-05 | UAT perangkat & notifikasi belum | Notifikasi belum terbukti di HP nyata | `PRD.md` §14.3 |
| G-06 | Release signing Android belum diatur | APK bisa debug-signed | `14-manual-steps.md` §3 |
| G-07 | Pemulihan kata sandi mandiri belum ada | Di luar MVP | `BRD.md` §4.2 |
| G-08 | Integration/E2E dengan MariaDB + browser belum | Regresi integrasi belum tertangkap | `PRD.md` §14.1 |

---

## 4. Peta environment

| Keperluan | File | Dibaca oleh |
|---|---|---|
| Docker dev & produksi | `deploy/.env` | `docker-compose` (otomatis dari folder `deploy/`) |
| API lokal tanpa Docker | `backend/.env` | `uvicorn` |
| Web lokal tanpa Docker | `webapp/.env` | `php artisan serve` |
| Template | `deploy/.env.example`, `backend/.env.example`, `webapp/.env.example` | disalin menjadi `.env` |

Aturan:

- Saat memakai Docker, **hanya `deploy/.env`** yang berlaku.
- Jangan commit `.env`, `vendor/`, `storage/`, `database/*.sqlite`, atau keystore.
- Variabel wajib Docker: `MARIADB_*`, `JWT_SECRET`, `APP_KEY`, `WEB_DOMAIN`,
  `API_DOMAIN`. Untuk admin: `ADMIN_EMAIL`, `ADMIN_PASSWORD` (≥ 12 karakter;
  ≥ 8 saat `DEBUG=true`), `ADMIN_NAME`.
- Kredensial admin pengembangan diisi langsung di `deploy/.env` (tidak
  di-commit). Kata sandi pendek hanya berlaku saat `DEBUG=true`.
- Pakai domain email valid (mis. `admin@kumi.dev`); `.local`/`.test` ditolak
  validasi `EmailStr` sehingga login berakhir `422 Data tidak valid`.

---

## 5. Rencana lanjutan (berurutan)

### Tahap A — Verifikasi lokal dengan Docker

**Tujuan:** memastikan seluruh stack berjalan sebelum menyentuh server.

```bash
cd /home/dafarafi/pemob/project/kumi
cp deploy/.env.example deploy/.env
# isi seluruh nilai; ADMIN_PASSWORD minimal 12 karakter (8 saat DEBUG=true)
COMPOSE=docker-compose make dev-up
```

Catatan mesin pengembangan saat ini: plugin `docker compose` belum terpasang,
hanya `docker-compose` 1.29.2, sehingga `COMPOSE=docker-compose` dipakai.

**Kriteria selesai:**

- `http://localhost:8000/health` → `{"status":"ok"}`.
- `http://localhost:8080/` tampil dan **tidak** ada tautan admin.
- `http://localhost:8080/admin/login` bisa dibuka; login admin dari
  `ADMIN_EMAIL`/`ADMIN_PASSWORD` berhasil.
- Halaman ringkasan/pengguna/tugas/badge/dialog menampilkan data.
- Login dengan akun non-admin ditolak.
- Hentikan dengan `COMPOSE=docker-compose make dev-down`.

### Tahap B — QA panel admin (browser)

**Tujuan:** memverifikasi perilaku panel di browser nyata, bukan hanya test.

Checklist:

- [ ] Landing page: tombol unduh APK, tautan GitHub, FAQ berfungsi.
- [ ] Login: password salah menampilkan pesan aman; akun non-admin ditolak.
- [ ] Ringkasan: angka pengguna/tugas/badge/dialog masuk akal.
- [ ] Pengguna: cari, filter peran/status, paginasi, buka detail.
- [ ] Pengguna: ubah peran/status pengguna lain; percobaan pada akun sendiri
      ditolak.
- [ ] Nonaktifkan pengguna: akun tidak bisa login dan token lama ditolak.
- [ ] Tugas: cari/filter status, hapus tugas.
- [ ] Badge: tambah/ubah/hapus; kode duplikat ditolak `409`.
- [ ] Dialog: tambah/ubah/hapus, aktif/nonaktif.
- [ ] Logout menghapus sesi dan kembali ke halaman login.
- [ ] Tidak ada JWT di localStorage/HTML/cookie yang bisa dibaca JavaScript.

**Bukti:** catat hasil di PRD §14.2 atau unggah tangkapan layar ke laporan.

### Tahap C — Deploy produksi ke VPS

**Tujuan:** situs dan API dapat diakses publik melalui HTTPS.

Prasyarat:

- VPS Ubuntu 22.04/24.04, Docker + Compose, port 80/443 terbuka.
- DNS `A` untuk domain web dan `api.<domain>` mengarah ke IP VPS.

Langkah ringkas:

```bash
sudo mkdir -p /opt/kumi && sudo chown "$USER":"$USER" /opt/kumi
git clone <repo-url> /opt/kumi
cd /opt/kumi/deploy
cp .env.example .env
nano .env      # isi semua nilai, termasuk APP_KEY dan ADMIN_*
chmod 600 .env
docker compose up -d --build     # atau docker-compose
docker compose ps
```

**Kriteria selesai:**

- `https://api.<domain>/health` → `ok`.
- `https://<domain>/` → landing tampil, aset CSS/SVG dimuat.
- `https://<domain>/admin/login` → login admin berhasil.
- Sertifikat HTTPS valid; port 8000/3306 tidak terbuka.
- `ADMIN_PASSWORD` bukan nilai contoh.

### Tahap D — Google Sign-In nyata

**Tujuan:** tombol Google terbukti bekerja di perangkat.

- Buat OAuth client di Google Cloud Console (Android + Web bila perlu).
- Isi `GOOGLE_CLIENT_ID` di environment API dan `--dart-define` saat build.
- Daftarkan SHA-1 debug dan rilis.
- Uji login Google, lalu pastikan profil dan JWT tersimpan.

**Kriteria selesai:** login Google berhasil end-to-end di perangkat fisik; email
belum terverifikasi ditolak `401 EMAIL_NOT_VERIFIED`.

### Tahap E — Rilis APK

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
- Variable `GOOGLE_CLIENT_ID` bila tombol Google dipakai.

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

1. **A** — verifikasi Docker lokal.
2. **B** — QA panel admin.
3. **D** — siapkan Google OAuth (bisa paralel dengan C).
4. **C** — deploy produksi.
5. **E** — rilis APK.
6. **F** — UAT perangkat.
7. **G** — backlog pasca-MVP.

Jangan menunggu semua sempurna untuk deploy: A dan B cukup untuk demo lokal,
C diperlukan agar APK bisa menunjuk API nyata, dan E menghasilkan artefak unduh.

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
- [ ] `pytest`, `php artisan test`, `pint --test`, `flutter analyze`, dan
      `flutter test` lulus di commit rilis.
- [ ] Tidak ada secret pada repositori.
- [ ] README dan dokumen status ini diperbarui pada commit rilis.

---

## 8. Risiko dan catatan

| Risiko | Mitigasi |
|---|---|
| Kredensial admin lemah/tertinggal | Produksi wajib ≥ 12 karakter; kata sandi pendek hanya saat `DEBUG=true`; rotasi sebelum demo; jangan commit `.env` |
| API produksi belum live saat APK dirilis | Deploy C lebih dulu, isi `API_BASE_URL` dengan domain nyata |
| APK debug-signed | Isi 4 secrets signing sebelum tag |
| Sesi admin bocor | JWT hanya di sesi server; cookie `HttpOnly`/`Secure`; CSRF aktif |
| Landing statis lama menimpa situs | Workflow Pages sudah dihapus; `landing/` hanya arsip |
| Perbedaan SQLite vs MariaDB | Jalankan compose dev/prod dan uji alur utama |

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

**Akhir Dokumen — Status Progres v1.0**
