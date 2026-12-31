# Kumi — Hasil Audit 31 Desember 2026

| Atribut | Keterangan |
|---|---|
| **Tanggal audit** | 31 Desember 2026 |
| **Commit kode** | `7b8c7fd` |
| **Status dokumen** | Snapshot audit; acuan status tunggal tetap [`16-status-dan-rencana-lanjutan.md`](16-status-dan-rencana-lanjutan.md) (v1.3) |

Dokumen ini merekam hasil audit menyeluruh terhadap kode, test, kondisi situs
publik, dan rancangan panel admin Kumi pada 31 Desember 2026.

---

## 1. Ringkasan

Kumi berada pada tahap **kode MVP + panel admin selesai dan lulus test lokal**,
tetapi **belum masuk tahap rilis publik**.

| Area | Status | Bukti |
|---|---|---|
| Backend FastAPI | ✅ Selesai kode | 72 pytest lulus; `ruff check` dan `ruff format --check` bersih |
| Web Laravel | ✅ Selesai kode + QA browser | 26 feature test lulus (110 assertion); Pint bersih; QA browser 19 pemeriksaan lulus 14 Des |
| Aplikasi Flutter | ✅ Selesai kode | 37 test lulus; `flutter analyze` tanpa error/warning (22 info deprecation) |
| Total automated test | ✅ Lulus | **135 test** lulus di lingkungan lokal |
| CI GitHub Actions | ✅ Hijau | Run `7b8c7fd` (`49230941528`) sukses untuk backend, web, flutter, docker |
| Docker lokal | ⚠️ Tidak tersedia saat audit | `/var/run/docker.sock` tidak ada; QA browser tidak diulang 31 Des |
| Deploy produksi | ⬜ Belum | `dbluesc.site` masih GitHub Pages; `/admin/login` 404; API publik belum ada |
| Rilis APK | ⬜ Belum | 0 tag, 0 GitHub Release; tombol unduh belum mengunduh APK |
| Google Sign-In | 🟡 Terkonfigurasi | Belum diuji end-to-end di perangkat dengan Play Services |
| UAT perangkat | ⬜ Belum | Notifikasi dan alur perangkat nyata belum diverifikasi |

**Kesimpulan:** kode dan test siap, tetapi tujuan akhir — `dbluesc.site`
menyajikan situs + APK yang bisa diunduh di HP dan seluruh fitur berjalan di
perangkat — belum tercapai. Gap yang tersisa adalah gap rilis, bukan gap fitur
utama aplikasi.

---

## 2. Hasil verifikasi test lokal

Dijalankan ulang pada 31 Desember 2026:

| Suite | Perintah | Hasil |
|---|---|---|
| Backend | `backend/.venv/bin/python -m pytest -q` | ✅ 72 passed, 1 warning |
| Backend lint | `ruff check app tests` | ✅ All checks passed |
| Backend format | `ruff format --check app tests` | ✅ 54 files already formatted |
| Laravel | `php artisan test` | ✅ 26 passed, 110 assertions |
| Laravel format | `./vendor/bin/pint --test` | ✅ passed |
| Flutter test | `flutter test` | ✅ 37 passed |
| Flutter analyze | `flutter analyze --no-fatal-infos` | ✅ 22 info deprecation, tanpa error/warning |

Cakupan utama:

- **Backend:** auth, tugas, profil, streak, badge, dialog, GraphQL, admin, config.
- **Laravel:** login admin, landing, filter/paginasi, detail/ubah pengguna,
  hapus tugas, CRUD badge/dialog, konflik `409`, error `403`/`500`, token
  kedaluwarsa, `noindex`.
- **Flutter:** widget TaskCard/progress/badge, repository GraphQL, repository
  REST (filter, CRUD, gamifikasi, error), auth (simpan/hapus token), pengaturan
  server.

QA browser terhadap stack Docker lokal (bukan mock) terakhir dijalankan
14 Desember 2026 dan lulus 19 pemeriksaan: login admin, CSRF, filter pengguna,
detail pengguna, penolakan self-demote, sesi tetap hidup setelah `403`, filter
tugas, hapus tugas, CRUD badge termasuk duplikat, CRUD dialog, logout, dan
pembersihan akun QA. Pemeriksaan ini **tidak diulang pada 31 Desember 2026**
karena daemon Docker tidak tersedia di environment audit.

---

## 3. Audit situs publik

| Pemeriksaan | Hasil 31 Desember 2026 |
|---|---|
| DNS `dbluesc.site` | `185.199.108.153`, `185.199.109.153`, `185.199.110.153`, `185.199.111.153` (GitHub Pages) |
| `https://dbluesc.site/` | `200`, `server: GitHub.com`, judul “Kumi — Daily companion untuk tugas dan jadwal” |
| Tombol unduh di landing | Ada teks “Unduh APK”; href ke `https://github.com/Dapa102/kumi/releases/latest` |
| `https://dbluesc.site/admin/login` | `404` |
| `https://dbluesc.site/robots.txt` | `404` |
| DNS `api.dbluesc.site` | Tidak resolve |
| `https://api.dbluesc.site/health` | Tidak terjangkau (`000`) |
| Tag Git | 0 tag |
| GitHub Releases | 0 rilis |
| `https://github.com/Dapa102/kumi/releases/latest` | `302` ke `https://github.com/Dapa102/kumi/releases` (daftar kosong) |

**Dampak:** tombol “Unduh APK” sudah tampil di situs publik, tetapi belum ada
berkas APK yang dapat diunduh. Domain publik masih dilayani landing statis
GitHub Pages, bukan Laravel produksi, sehingga halaman admin publik belum
tersedia.

---

## 4. Rancangan panel admin

Panel admin memakai **Laravel Blade + controller + CSS custom**, bukan Filament.
Alasannya: data dan aturan bisnis berada di FastAPI; panel hanya BFF yang
memanggil `/api/v1/admin/**` dengan JWT sesi server. Filament terlalu terikat
pada Eloquent dan berisiko menduplikasi model/aturan yang sudah ada.

### 4.1 Halaman

| Halaman | Rute | Fitur |
|---|---|---|
| Login | `/admin/login` | Layout terbelah: panel kiri `auth-hero`, panel kanan `auth-card`; tidak ada tautan dari landing |
| Ringkasan | `/admin` | 4 kartu statistik utama, statistik ringkas, daftar pengguna dan tugas terbaru |
| Pengguna | `/admin/users` | Pencarian, filter peran/status, paginasi |
| Detail pengguna | `/admin/users/{id}` | Profil, statistik, tugas terbaru, form ubah peran/status |
| Tugas | `/admin/tasks` | Pencarian, filter status, daftar dengan pemilik, hapus |
| Badge | `/admin/achievements` | Daftar, tambah, edit, hapus; kode duplikat ditolak `409` |
| Dialog | `/admin/dialogs` | Daftar, tambah, edit, hapus; konteks, teks, status aktif |

### 4.2 Visual dan responsif

- Sidebar vertikal gelap `#2c2925` dengan navigasi Ringkasan, Pengguna, Tugas,
  Badge, Dialog, tautan “Lihat situs”, dan tombol keluar.
- Palet krem hangat `--admin-surface: #f6f2ec`, aksen tanah liat
  `--admin-primary: #c4754f`, kartu putih.
- Warna solid; tidak ada gradasi latar.
- Breakpoint:
  - `1080px`: grid statistik menjadi dua kolom, panel detail satu kolom.
  - `860px`: sidebar menjadi drawer dengan tombol menu; login satu kolom.
  - `560px`: grid satu kolom, form dan filter menumpuk.

### 4.3 Keamanan

- JWT hanya disimpan di sesi server; cookie `kumi-session` ber-`HttpOnly`
  (dan `Secure` di produksi).
- CSRF aktif; login di-throttle 10 percobaan/menit.
- Halaman admin `noindex, nofollow`; `robots.txt` memblokir `/admin`.
- Akun non-admin dan akun nonaktif ditolak.
- Admin tidak dapat menurunkan/menonaktifkan akun sendiri; admin aktif terakhir
  dilindungi.
- Error aturan bisnis `403` ditampilkan tanpa menghapus sesi; hanya `401` atau
  `403 ACCOUNT_DISABLED` yang mengakhiri sesi.

---

## 5. Gap dan langkah berikutnya

| # | Gap | Dampak |
|---|---|---|
| 1 | Deploy produksi belum dilakukan | Situs/API belum publik |
| 2 | `dbluesc.site` masih GitHub Pages | Landing statis menutupi Laravel; `/admin/login` 404 |
| 3 | DNS `api.dbluesc.site` belum ada | Aplikasi belum bisa terhubung ke API publik |
| 4 | APK belum dirilis | Tombol unduh belum mengunduh berkas |
| 5 | Google Sign-In belum diuji perangkat | Tombol Google belum terbukti |
| 6 | UAT perangkat dan notifikasi belum | Perilaku di HP nyata belum terverifikasi |

Urutan yang disarankan setelah fokus test lokal selesai:

1. Deploy produksi: arahkan DNS, nonaktifkan GitHub Pages untuk domain tersebut,
   jalankan Laravel + FastAPI + MariaDB + Caddy, isi `.env` produksi dengan
   `DEBUG=false` dan kata sandi admin kuat.
2. Verifikasi HTTPS `/health`, landing, dan `/admin/login` publik.
3. Uji Google Sign-In di perangkat dengan API produksi.
4. Rilis APK bertanda tangan lewat tag `v1.0.0`, pastikan aset `kumi.apk` dan
   `kumi.apk.sha256` tersedia, lalu uji tombol unduh dari HP.
5. Jalankan UAT perangkat: login, CRUD tugas, filter, tandai selesai, streak,
   badge, dialog, notifikasi lokal, dan penanganan error jaringan.

---

## 6. Catatan

- Dokumen status utama tetap
  [`16-status-dan-rencana-lanjutan.md`](16-status-dan-rencana-lanjutan.md).
- Tidak ada secret, `.env`, vendor, storage, atau database yang di-commit.
- Build APK debug lokal pernah berhasil, tetapi memakai
  `API_BASE_URL=http://10.0.2.2:8000` untuk emulator dan bukan APK rilis publik.

**Akhir Dokumen — Hasil Audit 31 Desember 2026**
