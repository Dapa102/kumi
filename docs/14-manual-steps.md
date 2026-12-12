# Kumi — Langkah Manual & Checklist Rilis

Dokumen ini berisi hal-hal yang **harus Anda lakukan sendiri** karena
membutuhkan akun, kredensial, atau keputusan produk. Semua yang bisa
di-otomatisasi sudah ditangani kode, migrasi, seed, dan Makefile.

Gunakan sebagai checklist. Centang satu per satu.

---

## 0. Ringkasan: otomatis vs manual

| Sudah otomatis | Masih manual |
|---|---|
| Migrasi database saat startup (`AUTO_MIGRATE=true`) | Mengisi secret di `.env` |
| Seed 6 badge + 13 dialog | Membuat OAuth client Google |
| Rate limit, request ID, security headers | Membuat keystore Android |
| Test backend, Laravel, & Flutter (lokal/CI) | Mendaftarkan SHA-1 Android |
| Provisioning admin dari environment | Mengisi `ADMIN_EMAIL`/`ADMIN_PASSWORD` yang kuat (boleh `password` saat `DEBUG=true`) |
| Build & cache Laravel di Docker | Menyiapkan DNS domain web + API |
| Backup database (`make backup`) | DNS domain + sertifikat (Caddy otomatis setelah DNS) |
| Build image Docker | Upload ke Play Store / App Store |
| Fallback REST/GraphQL | Mengganti bundle ID iOS |

---

## 1. Menjalankan secara lokal

### 1.1 Backend

- [ ] Masuk ke folder backend dan buat virtualenv:

```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt -r requirements-dev.txt
```

- [ ] Salin environment:

```bash
cp .env.example .env
```

- [ ] Isi `.env`:

```dotenv
# Wajib: minimal 32 karakter
JWT_SECRET=<hasil openssl rand -hex 32>

# Pilih salah satu:
# Opsi cepat tanpa MariaDB:
DATABASE_URL=sqlite:///./kumi.db
# Opsi MySQL/MariaDB:
# DATABASE_URL=mysql+pymysql://kumi_app:password@127.0.0.1:3306/kumi

DEBUG=true
AUTO_MIGRATE=true
AUTO_SEED=true
DEFAULT_TZ_OFFSET_MINUTES=420
CORS_ORIGINS=http://localhost:8080

# Akun admin awal (opsional untuk lokal, wajib untuk demo)
ADMIN_EMAIL=admin@example.com
ADMIN_PASSWORD=<minimal 12 karakter; saat DEBUG=true cukup 8, mis. password>
ADMIN_NAME=Admin Kumi
```

- [ ] Jalankan migrasi (atau biarkan startup yang menjalankannya):

```bash
alembic upgrade head
```

- [ ] Jalankan API:

```bash
uvicorn app.main:app --reload
```

- [ ] Verifikasi:

```bash
curl -fsS http://127.0.0.1:8000/health
curl -fsS http://127.0.0.1:8000/graphql \
  -H 'Content-Type: application/json' \
  -d '{"query":"{ __typename }"}'
```

Buka `http://127.0.0.1:8000/docs` (OpenAPI) atau
`http://127.0.0.1:8000/graphql` (GraphiQL) selama `DEBUG=true`.

### 1.2 Flutter

- [ ] Install dependency:

```bash
flutter pub get
```

- [ ] Jalankan di emulator Android:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

- [ ] Jalankan di web (API diasumsikan di host yang sama, port 8000):

```bash
flutter run -d chrome
```

- [ ] Jalankan di perangkat fisik (ganti dengan IP LAN komputer Anda):

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000
```

Catatan:

- `USE_GRAPHQL=true` adalah default. Untuk memaksa REST:
  `--dart-define=USE_GRAPHQL=false`.
- Tombol Google hanya muncul bila `GOOGLE_CLIENT_ID` diisi saat build.
- Login email/password tetap bisa dipakai tanpa Google.


### 1.3 Web Laravel (landing + admin)

- [ ] Install dependency dan siapkan environment:

```bash
cd webapp
composer install
cp .env.example .env
php artisan key:generate
```

- [ ] Pastikan API dapat dijangkau:

```dotenv
KUMI_API_URL=http://127.0.0.1:8000
KUMI_TZ_OFFSET=420
APP_URL=http://localhost:8080
```

- [ ] Jalankan:

```bash
php artisan serve --host=127.0.0.1 --port=8080
```

- [ ] Verifikasi:

```bash
curl -fsSI http://localhost:8080/
curl -fsSI http://localhost:8080/admin/login
```

- [ ] Masuk dengan `ADMIN_EMAIL`/`ADMIN_PASSWORD` yang diberikan ke API.
  Akun non-admin harus ditolak dengan pesan “bukan admin”.
- [ ] Jalankan test web:

```bash
php artisan test
./vendor/bin/pint --test
```

---

## 2. Google Sign-In (opsional, tapi diperlukan bila ingin tombol Google)

Lewati bagian ini bila aplikasi hanya memakai email/password.

- [ ] Buat project di [Google Cloud Console](https://console.cloud.google.com/).
- [ ] Aktifkan **OAuth consent screen** dan isi nama aplikasi, email
      pendukung, serta scope `email` dan `profile`.
- [ ] Buat **OAuth Client ID tipe Web application**. Simpan client ID-nya.
      Nilai ini dipakai backend dan Flutter sebagai `serverClientId`.
- [ ] Buat **OAuth Client ID tipe Android**:
      - Package name: `com.kumi.app`
      - SHA-1 debug:
        ```bash
        keytool -list -v \
          -keystore ~/.android/debug.keystore \
          -alias androiddebugkey \
          -storepass android -keypass android
        ```
      - SHA-1 rilis: dari keystore rilis (bagian 3).
- [ ] (Hanya iOS) Buat **OAuth Client ID tipe iOS** dengan bundle ID iOS.
- [ ] Isi backend `GOOGLE_CLIENT_ID` dengan **Web client ID**.
- [ ] Build Flutter dengan client ID yang sama:

```bash
flutter run \
  --dart-define=API_BASE_URL=http://10.0.2.2:8000 \
  --dart-define=GOOGLE_CLIENT_ID=<web-client-id>.apps.googleusercontent.com
```

- [ ] (Hanya iOS) Tambahkan URL scheme di `ios/Runner/Info.plist`:

```xml
<key>CFBundleURLTypes</key>
<array>
  <dict>
    <key>CFBundleTypeRole</key>
    <string>Editor</string>
    <key>CFBundleURLSchemes</key>
    <array>
      <string>com.googleusercontent.apps.<reversed-client-id></string>
    </array>
  </dict>
</array>
```

`google-services.json` hanya diperlukan bila Anda memakai Firebase. Untuk
`google_sign_in` murni, daftarkan package + SHA-1 di Google Cloud Console.

**Tanpa langkah ini:** tombol Google disembunyikan di aplikasi, dan endpoint
`/api/v1/auth/google` membalas `INVALID_GOOGLE_TOKEN` karena
`GOOGLE_CLIENT_ID` kosong.

---

## 3. Keystore & rilis Android

- [ ] Buat keystore rilis (simpan file dan password di tempat aman):

```bash
keytool -genkeypair -v \
  -keystore ~/kumi-release.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias kumi
```

- [ ] Salin contoh konfigurasi:

```bash
cp android/key.properties.example android/key.properties
```

- [ ] Isi `android/key.properties` (gunakan path absolut):

```properties
storePassword=<password-keystore>
keyPassword=<password-key>
keyAlias=kumi
storeFile=/home/anda/kumi-release.jks
```

- [ ] Pastikan file ini tidak ikut ter-commit. `.gitignore` sudah mengabaikan
      `key.properties`, `*.keystore`, dan `*.jks`.

- [ ] Daftarkan SHA-1 keystore rilis di Google Cloud Console (bila memakai
      Google Sign-In):

```bash
keytool -list -v -keystore ~/kumi-release.jks -alias kumi
```

- [ ] Build App Bundle:

```bash
flutter build appbundle --release \
  --dart-define=API_BASE_URL=https://api.example.com \
  --dart-define=GOOGLE_CLIENT_ID=<web-client-id>.apps.googleusercontent.com
```

Hasil: `build/app/outputs/bundle/release/app-release.aab`.

- [ ] Buat aplikasi di Google Play Console, lengkapi listing, privacy policy,
      data safety, lalu upload AAB dan ikuti review.

**Catatan:** tanpa `android/key.properties`, build release tetap bisa berjalan
memakai debug key. Itu hanya untuk uji lokal dan **tidak boleh** diunggah ke
Play Store.

---

## 4. iOS (bila menargetkan App Store)

- [ ] Buka `ios/Runner.xcworkspace` di Xcode.
- [ ] Ganti bundle identifier dari `com.example.kumi` menjadi ID milik Anda
      (mis. `com.kumi.app`) di target Runner dan RunnerTests.
- [ ] Pilih Team signing dan atur provisioning.
- [ ] Tambahkan URL scheme Google seperti pada bagian 2 bila memakai Google.
- [ ] Build:

```bash
flutter build ipa --release \
  --dart-define=API_BASE_URL=https://api.example.com \
  --dart-define=GOOGLE_CLIENT_ID=<web-client-id>.apps.googleusercontent.com
```

- [ ] Upload ke App Store Connect dan lengkapi metadata.

---

## 5. Deployment produksi

### 5.1 Server & DNS

- [ ] Siapkan VPS dengan Docker + Docker Compose.
- [ ] Buka port 80/443 dan SSH di firewall.
- [ ] Arahkan record DNS `api.example.com` (tipe A/AAAA) ke IP server.
      Caddy akan mengambil sertifikat HTTPS otomatis setelah DNS aktif.

### 5.2 Environment produksi

- [ ] Salin:

```bash
cp deploy/.env.example deploy/.env
```

- [ ] Isi semua nilai berikut:

```dotenv
# Database
MARIADB_ROOT_PASSWORD=<openssl rand -hex 24>
MARIADB_DATABASE=kumi
MARIADB_USER=kumi_app
MARIADB_PASSWORD=<openssl rand -hex 24>

# Auth
JWT_SECRET=<openssl rand -hex 32>
JWT_EXPIRE_DAYS=7

# Google (kosongkan bila tidak dipakai)
GOOGLE_CLIENT_ID=<web-client-id>.apps.googleusercontent.com

# Domain & CORS
API_DOMAIN=api.example.com
CORS_ORIGINS=

# Operasional
DEBUG=false
AUTO_MIGRATE=true
RATE_LIMIT_PER_MINUTE=120
AUTH_RATE_LIMIT_PER_MINUTE=10
TZ=Asia/Jakarta
```

Catatan:

- Gunakan password database dengan karakter URL-safe (hex disarankan) karena
  nilainya dirangkai ke `DATABASE_URL`.
- `CORS_ORIGINS` hanya perlu diisi bila ada klien web. Aplikasi mobile tidak
  mengirim `Origin`. Jangan memakai `*` di produksi.
- `DEBUG=false` mematikan OpenAPI, GraphiQL, dan introspeksi GraphQL.

### 5.3 Jalankan

- [ ] Build dan jalankan:

```bash
docker compose -f deploy/docker-compose.yml up -d --build
docker compose -f deploy/docker-compose.yml ps
```

- [ ] Cek migrasi berjalan:

```bash
docker compose -f deploy/docker-compose.yml logs api | grep -i alembic
docker compose -f deploy/docker-compose.yml exec api alembic current
```

- [ ] Verifikasi publik:

```bash
curl -fsS https://api.example.com/health
curl -fsS https://api.example.com/graphql \
  -H 'Content-Type: application/json' \
  -d '{"query":"{ __typename }"}'
curl -sI https://api.example.com/health | grep -iE 'strict-transport|x-content-type|x-frame|referrer'
```

Jangan memakai query `__schema` di produksi karena introspeksi nonaktif.

### 5.4 Update & rollback

- [ ] Sebelum update, backup:

```bash
make backup
```

- [ ] Update kode dan jalankan ulang:

```bash
git pull
docker compose -f deploy/docker-compose.yml up -d --build
```

- [ ] Migrasi berjalan otomatis saat container API start. Jika ingin manual:

```bash
docker compose -f deploy/docker-compose.yml exec api alembic upgrade head
```

- [ ] Rollback aplikasi: checkout commit sebelumnya lalu `up -d --build`.
      Rollback skema database tidak otomatis; restore dari backup bila perlu:

```bash
docker compose -f deploy/docker-compose.yml exec -T db \
  sh -c 'mariadb -u root -p"$MARIADB_ROOT_PASSWORD" "$MARIADB_DATABASE"' \
  < deploy/backup.sql
```

### 5.5 Rotasi secret

- [ ] Ganti `JWT_SECRET` lalu restart API. Semua token lama langsung tidak
      valid; pengguna harus login ulang.
- [ ] Ganti password database secara berkala dan update `deploy/.env`.

---

## 6. Checklist keamanan produksi

- [ ] `DEBUG=false`.
- [ ] `JWT_SECRET` acak, minimal 32 karakter, tidak pernah di-commit.
- [ ] Password database kuat dan berbeda dari contoh.
- [ ] `CORS_ORIGINS` berisi origin web yang benar saja (atau kosong).
- [ ] HTTPS aktif dan header keamanan terpasang (Caddy).
- [ ] Hanya port 80/443 yang terbuka; API/DB tidak diekspos ke host.
- [ ] Backup database terjadwal (cron `make backup`).
- [ ] Rate limit dipantau. Bila API diskalakan lebih dari satu instance,
      pindahkan rate limit ke edge/shared store karena implementasi saat ini
      per proses.
- [ ] Log tidak memuat token/password.
- [ ] Akses server memakai SSH key, bukan password.

---

## 7. Checklist verifikasi sebelum rilis

### Otomatis

- [ ] `cd backend && .venv/bin/python -m pytest -q` → semua lulus.
- [ ] `cd backend && .venv/bin/ruff check --no-cache .`
- [ ] `cd backend && .venv/bin/ruff format --check --no-cache .`
- [ ] `dart format --output=none --set-exit-if-changed .`
- [ ] `flutter analyze --no-fatal-infos` → tidak ada error/warning.
- [ ] `flutter test` → semua lulus.

### Manual end-to-end

- [ ] Register akun baru → dapat token.
- [ ] Login ulang dengan akun yang sama → berhasil.
- [ ] Ambil profil → statistik tampil.
- [ ] Buat tugas dengan tenggat besok → berhasil.
- [ ] Buat tugas dengan tenggat lampau → ditolak `422`.
- [ ] Edit tugas overdue tanpa mengubah tenggat → berhasil.
- [ ] Tandai tugas selesai → `is_completed=true`, streak/badge muncul.
- [ ] Buka profil → statistik dan badge ikut berubah.
- [ ] Hapus tugas → hilang dari daftar.
- [ ] Matikan API → aplikasi menampilkan pesan error dan tombol coba lagi.
- [ ] Login dengan token kedaluwarsa/diubah → diarahkan ke login.

---

## 8. Troubleshooting cepat

| Gejala | Penyebab umum | Solusi |
|---|---|---|
| API gagal start: `JWT_SECRET wajib diisi` | Secret kosong/<32 karakter | Isi `JWT_SECRET` dengan `openssl rand -hex 32` |
| Login 500 pada database lama | Migrasi belum jalan | Set `AUTO_MIGRATE=true`, restart, cek `alembic current` |
| `INVALID_GOOGLE_TOKEN` | `GOOGLE_CLIENT_ID` kosong/salah, SHA-1 belum terdaftar | Samakan Web client ID backend & Flutter, daftarkan SHA-1 |
| `EMAIL_ALREADY_REGISTERED` saat login Google | Email sudah punya akun password | Login dengan email/password |
| `TOKEN_EXPIRED` | JWT lewat masa berlaku / secret diganti | Login ulang |
| Flutter tidak bisa connect | URL API salah | Emulator `10.0.2.2`, perangkat fisik pakai IP LAN, produksi HTTPS |
| `429 RATE_LIMITED` | Terlalu banyak request | Tunggu 60 detik atau naikkan batas |
| CORS error di web | `CORS_ORIGINS` kosong/salah | Isi origin web persis (skema + host + port) |
| Introspeksi gagal di produksi | Normal saat `DEBUG=false` | Gunakan query biasa, bukan `__schema` |
| Build release memakai debug key | `android/key.properties` tidak ada | Buat file dan isi path keystore rilis |
| Migrasi gagal di MariaDB | Koneksi/izin database | Cek `DATABASE_URL`, user, password, dan status container `db` |

---

## 9. Referensi

- [`13-api-reference.md`](13-api-reference.md) — semua endpoint REST & GraphQL.
- [`09-graphql.md`](09-graphql.md) — detail GraphQL.
- [`04-api-contract.md`](04-api-contract.md) — kontrak REST.
- [`12-sprint-log.md`](12-sprint-log.md) — catatan perubahan dan keputusan.
- [`02-architecture-deployment.md`](02-architecture-deployment.md) — arsitektur deployment.
