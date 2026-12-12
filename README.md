# Kumi

Kumi adalah *daily companion* untuk mahasiswa dan pekerja muda: kelola tugas,
pantau progres harian, jaga streak, dan dapatkan dialog hangat dari maskot rubah
Kumi.

Repositori ini berisi empat bagian utama:

| Bagian | Teknologi | Lokasi |
|---|---|---|
| Aplikasi mobile | Flutter / Dart | `lib/`, `test/` |
| API | FastAPI, SQLAlchemy, GraphQL + REST | `backend/` |
| Web publik + konsol admin | Laravel 13, Blade | `webapp/` |
| Deployment | Docker Compose, Caddy, MariaDB | `deploy/` |

Backend memakai arsitektur **hybrid GraphQL + REST**: GraphQL di `/graphql`
adalah API utama mobile, REST di `/api/v1/**` menjadi fallback/integrasi, dan
keduanya memakai service layer yang sama. Web Laravel memakai REST admin dari
sisi server sehingga JWT admin tidak pernah dikirim ke browser.

Dokumen kontrak:

- [`docs/09-graphql.md`](docs/09-graphql.md) — GraphQL
- [`docs/13-api-reference.md`](docs/13-api-reference.md) — seluruh REST + GraphQL
- [`docs/02-architecture-deployment.md`](docs/02-architecture-deployment.md) — arsitektur & deployment

---

## Daftar isi

1. [Fitur](#fitur)
2. [Arsitektur](#arsitektur)
3. [Struktur repositori](#struktur-repositori)
4. [Prasyarat](#prasyarat)
5. [Menjalankan backend](#menjalankan-backend)
6. [Menjalankan aplikasi Flutter](#menjalankan-aplikasi-flutter)
7. [Menjalankan web Laravel](#menjalankan-web-laravel)
8. [Akun admin](#akun-admin)
9. [Testing dan kualitas kode](#testing-dan-kualitas-kode)
10. [Menjalankan stack Docker](#menjalankan-stack-docker)
11. [Deployment produksi](#deployment-produksi)
12. [Konfigurasi penting](#konfigurasi-penting)
13. [Keamanan](#keamanan)
14. [Dokumentasi](#dokumentasi)
15. [Roadmap dan batasan](#roadmap-dan-batasan)

---

## Fitur

### Aplikasi mobile

- Daftar dan masuk dengan **email + kata sandi**, serta login **Google** sebagai
  opsi tambahan.
- Home dengan sapaan, progres hari ini, tugas berikutnya, dan maskot Kumi.
- CRUD tugas dengan tenggat, filter tanggal/status, dan paginasi.
- Notifikasi lokal sebelum tenggat.
- Streak harian dan badge pencapaian.
- Profil, edit nama, statistik, dan grid badge.
- Dialog maskot berbasis konteks (`morning`, `afternoon`, `night`,
  `task_done`, `idle`) dengan fallback lokal.
- Pengaturan alamat server langsung dari layar masuk.

### Web Laravel

- Landing page resmi dengan tombol unduh APK.
- Konsol admin tidak ditautkan di landing page; diakses langsung lewat
  `/admin/login` agar tidak terekspos ke pengunjung umum.
- Login admin dengan sesi server-side; JWT tidak diekspos ke browser.
- Ringkasan statistik platform.
- Pencarian/filter pengguna, detail pengguna, serta pengaturan peran/status.
- Pencarian/filter dan penghapusan tugas.
- CRUD badge dan dialog.
- Halaman responsif untuk desktop dan mobile.

### API dan operasional

- GraphQL + REST dengan kode error dan aturan timezone yang konsisten.
- Peran `admin`/`user`, status aktif, dan `last_login_at`.
- Proteksi agar admin tidak menonaktifkan diri sendiri atau menghilangkan admin
  aktif terakhir.
- Migrasi Alembic, seed idempoten, provisioning admin dari environment.
- Docker Compose untuk development dan produksi, Caddy dengan HTTPS otomatis.
- Test backend, feature test Laravel, dan widget test Flutter.

---

## Arsitektur

```
┌─────────────────┐        ┌─────────────────┐
│ Flutter mobile  │        │ Browser         │
│ GraphQL / REST  │        │ Laravel (Blade) │
└────────┬────────┘        └────────┬────────┘
         │ HTTPS + JWT              │ cookie sesi
         ▼                          ▼
┌─────────────────────────────────────────────┐
│ Caddy :443                                  │
│  API_DOMAIN  → api:8000                     │
│  WEB_DOMAIN  → web:80                       │
└───────┬──────────────────────────┬──────────┘
        ▼                          ▼
┌─────────────────┐        ┌─────────────────┐
│ FastAPI         │◄───────│ Laravel         │
│ GraphQL + REST  │  JWT   │ server-to-server│
└────────┬────────┘        └─────────────────┘
         ▼
┌─────────────────┐
│ MariaDB         │
└─────────────────┘
```

Prinsip utama:

- Flutter dan Laravel hanya berbicara dengan API; tidak ada akses langsung ke
  database dari klien.
- JWT mobile disimpan di secure storage. JWT admin disimpan di sesi server
  Laravel.
- Setiap request API membaca ulang role dan status akun, sehingga penonaktifan
  akun berlaku segera.
- Hanya Caddy yang membuka port publik.

---

## Struktur repositori

```
kumi/
├── lib/                     # aplikasi Flutter
│   ├── core/                # config, API client, storage, theme, notifications
│   ├── features/            # auth, home, tasks, profile
│   └── main.dart
├── test/                    # widget/unit test Flutter
├── backend/
│   ├── app/
│   │   ├── main.py          # REST + GraphQL + error handler
│   │   ├── config.py
│   │   ├── deps.py          # get_current_user, get_current_admin
│   │   ├── graphql/
│   │   ├── models/
│   │   ├── schemas/
│   │   ├── routers/         # auth, user, tasks, kumi, achievements, admin
│   │   └── services/        # logika bisnis bersama
│   ├── alembic/             # migrasi skema
│   ├── tests/               # pytest
│   ├── Dockerfile
│   └── .env.example
├── webapp/                  # Laravel: landing + konsol admin
│   ├── app/Http/Controllers/Admin/
│   ├── app/Services/KumiApi.php
│   ├── resources/views/
│   ├── public/css/
│   ├── tests/Feature/
│   ├── Dockerfile
│   └── .env.example
├── landing/                 # arsip desain landing statis (tidak dideploy)
├── deploy/
│   ├── docker-compose.yml       # produksi: db + api + web + caddy
│   ├── docker-compose.dev.yml   # development: db + api + web
│   ├── Caddyfile
│   └── .env.example
├── .github/workflows/       # ci.yml, release.yml
├── docs/
├── Makefile
└── README.md
```

---

## Prasyarat

| Kebutuhan | Versi yang dipakai |
|---|---|
| Flutter / Dart | Flutter 3.50+ / Dart 3.14+ |
| Python | 3.12+ |
| PHP | 8.3+ dengan `intl`, `mbstring`, `curl`, `xml`, `zip` |
| Composer | 2.x |
| Docker & Docker Compose | Untuk stack lokal/produksi |
| MariaDB | 11.4 (via Docker) |

Untuk pengembangan tanpa Docker, siapkan MariaDB/MySQL dan isi `DATABASE_URL`.
SQLite dapat dipakai untuk test dan eksperimen lokal.

---

## Menjalankan backend

```bash
cd backend
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt -r requirements-dev.txt
cp .env.example .env
# isi JWT_SECRET (minimal 32 karakter) dan DATABASE_URL
uvicorn app.main:app --reload
```

`JWT_SECRET` wajib diisi. API menolak start bila kosong. Saat
`AUTO_MIGRATE=true` (default), API menjalankan `alembic upgrade head` dan seed
idempoten saat startup.

Migrasi manual:

```bash
cd backend
.venv/bin/alembic upgrade head
.venv/bin/alembic current
```

Endpoint lokal:

| Endpoint | Keterangan |
|---|---|
| `http://127.0.0.1:8000/graphql` | GraphQL + GraphiQL saat `DEBUG=true` |
| `http://127.0.0.1:8000/api/v1/**` | REST |
| `http://127.0.0.1:8000/api/v1/admin/**` | REST admin (butuh role admin) |
| `http://127.0.0.1:8000/health` | Health check API + database |
| `http://127.0.0.1:8000/docs` | OpenAPI (nonaktif di produksi) |

Rate limit default: 10 permintaan/menit untuk `/api/v1/auth/*` dan 120
permintaan/menit untuk endpoint lain per alamat IP. Ubah lewat
`AUTH_RATE_LIMIT_PER_MINUTE` dan `RATE_LIMIT_PER_MINUTE`.

---

## Menjalankan aplikasi Flutter

```bash
flutter pub get
flutter run \
  --dart-define=API_BASE_URL=http://10.0.2.2:8000 \
  --dart-define=GOOGLE_CLIENT_ID=xxx.apps.googleusercontent.com
```

`API_BASE_URL` default menyesuaikan platform:

| Platform | Default |
|---|---|
| Emulator Android | `http://10.0.2.2:8000` |
| Web (`flutter run -d chrome`) | `http://<host-halaman>:8000` |
| Desktop / iOS simulator | `http://127.0.0.1:8000` |

Alamat server juga dapat diubah dari aplikasi: ikon server di pojok kanan atas
layar masuk, lalu **Tes koneksi** dan **Simpan**.

Email + kata sandi aktif secara default. Login Google hanya muncul bila
`GOOGLE_CLIENT_ID` diisi. GraphQL aktif secara default; untuk memaksa REST:

```bash
flutter run \
  --dart-define=API_BASE_URL=http://10.0.2.2:8000 \
  --dart-define=USE_GRAPHQL=false
```

### Troubleshooting koneksi

1. Pastikan API berjalan (`make dev-up` atau `uvicorn`) dan sehat:
   `curl http://127.0.0.1:8000/health`.
2. Gunakan alamat yang sesuai platform (tabel di atas).
3. Emulator Android memakai `10.0.2.2`; perangkat fisik memakai IP LAN komputer
   dan port 8000 harus terbuka.
4. Build release Android mewajibkan HTTPS.

---

## Menjalankan web Laravel

```bash
cd webapp
composer install
cp .env.example .env
php artisan key:generate
# sesuaikan KUMI_API_URL bila API tidak di 127.0.0.1:8000
php artisan serve --host=127.0.0.1 --port=8080
```

Buka `http://localhost:8080/` untuk landing page dan
`http://localhost:8080/admin/login` untuk konsol admin.

Laravel memanggil API dari sisi server. `KUMI_API_URL` harus dapat dijangkau
oleh proses PHP (di Docker: `http://api:8000`).

---

## Akun admin

Akun admin awal diprovision oleh API dari environment, bukan dari UI:

```dotenv
ADMIN_EMAIL=admin@example.com
ADMIN_PASSWORD=minimal-12-karakter
ADMIN_NAME=Admin Kumi
```

Aturannya:

- Provisioning berjalan setiap startup bila `ADMIN_EMAIL` dan `ADMIN_PASSWORD`
  diisi; akun yang sudah ada dipromosikan menjadi `admin` dan diaktifkan.
- `ADMIN_PASSWORD` minimal 12 karakter untuk produksi. Saat `DEBUG=true`
  (pengembangan lokal) minimal 8 karakter, sehingga `password` dapat dipakai.
- Gunakan domain email yang valid, misalnya `admin@kumi.dev`. Domain khusus
  seperti `.local` atau `.test` ditolak validasi `EmailStr` API.
- Admin tidak dapat menurunkan peran atau menonaktifkan akun sendiri.
- Sistem menolak perubahan yang menghilangkan admin aktif terakhir.
- Akun nonaktif tidak dapat login; token lama langsung ditolak.

Ganti kata sandi contoh sebelum demo. Jangan commit `.env` atau kredensial asli.

---

## Testing dan kualitas kode

```bash
# Backend
cd backend
.venv/bin/python -m pytest -q
.venv/bin/ruff check --no-cache .
.venv/bin/ruff format --check --no-cache .

# Laravel
cd webapp
php artisan test
./vendor/bin/pint --test

# Flutter
dart format --set-exit-if-changed .
flutter analyze
flutter test
```

Atau dari root:

```bash
make test          # backend + Laravel + Flutter
make test-backend
make test-web
```

Status verifikasi terakhir:

| Pemeriksaan | Hasil |
|---|---|
| `pytest` | 67 passed |
| `ruff check` + format | bersih |
| `php artisan test` | 17 passed |
| `pint --test` | bersih |
| `flutter test` | lulus |

---

## Menjalankan stack Docker

### Development

```bash
cp deploy/.env.example deploy/.env
# isi JWT_SECRET, APP_KEY, password MariaDB, ADMIN_EMAIL/ADMIN_PASSWORD
make dev-up
```

Atau:

```bash
docker compose -f deploy/docker-compose.dev.yml up -d --build
```

- API: `http://127.0.0.1:8000` (hot reload)
- Web: `http://127.0.0.1:8080`
- Hentikan: `make dev-down`

> `docker compose up` di folder `deploy` menjalankan stack **produksi**; API
> hanya dapat diakses melalui Caddy. Gunakan `make dev-up` untuk pengembangan.

Jika hanya tersedia binary lama:

```bash
COMPOSE=docker-compose make dev-up
```

### Produksi

```bash
make prod-up
make prod-logs
```

Topologi:

```
Internet ──HTTPS──> Caddy ──> web (Laravel)  :80
                          └─> api (FastAPI)  :8000 ──> MariaDB
```

Hanya Caddy yang membuka port 80/443. Web, API, dan database berada di jaringan
Docker internal.

---

## Deployment produksi

### 1. Siapkan server

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y docker.io docker-compose-v2 git ufw
sudo ufw allow OpenSSH
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw enable
```

Arahkan record DNS `A` untuk domain web (mis. `example.com`) dan
`api.<domain>` ke IP VPS.

### 2. Siapkan environment

```bash
sudo mkdir -p /opt/kumi && sudo chown "$USER":"$USER" /opt/kumi
git clone <repo-url> /opt/kumi
cd /opt/kumi/deploy
cp .env.example .env
# isi seluruh nilai
chmod 600 .env
```

Nilai penting:

```dotenv
MARIADB_ROOT_PASSWORD=<password-kuat>
MARIADB_DATABASE=kumi
MARIADB_USER=kumi_app
MARIADB_PASSWORD=<password-kuat>
JWT_SECRET=<openssl rand -hex 32>
GOOGLE_CLIENT_ID=<web-client-id>.apps.googleusercontent.com

WEB_DOMAIN=example.com
API_DOMAIN=api.example.com
APP_KEY=base64:<hasil php artisan key:generate --show>
APP_NAME=Kumi

ADMIN_EMAIL=admin@example.com
ADMIN_PASSWORD=<minimal-12-karakter>
ADMIN_NAME=Admin Kumi

CORS_ORIGINS=
DEBUG=false
AUTO_MIGRATE=true
```

### 3. Jalankan stack

```bash
cd /opt/kumi/deploy
docker compose up -d --build
docker compose ps
docker compose logs -f api web caddy
```

Saat API start, admin dari environment dibuat/dipromosikan. Login di
`https://<WEB_DOMAIN>/admin/login`.

### 4. Verifikasi publik

```bash
curl -fsS https://api.example.com/health
curl -fsS https://api.example.com/graphql \
  -H 'Content-Type: application/json' \
  -d '{"query":"{ __typename }"}'
curl -fsSI https://example.com/
curl -fsSI https://example.com/admin/login
```

Introspeksi GraphQL nonaktif di produksi (`DEBUG=false`); gunakan
`{ __typename }` atau query bisnis dengan token.

### 5. Operasional

```bash
make seed       # seed manual (biasanya otomatis)
make backup     # dump MariaDB ke deploy/backup.sql
make prod-logs
make prod-up    # update setelah git pull
make prod-down
```

Jangan commit `deploy/.env` atau secret apa pun. Mengganti `JWT_SECRET`
membatalkan semua token lama (termasuk sesi admin di Laravel setelah login
ulang).

---

## Konfigurasi penting

### Backend (`backend/.env`)

| Variabel | Wajib | Keterangan |
|---|---|---|
| `DATABASE_URL` | Ya | `mysql+pymysql://...` atau SQLite untuk test |
| `JWT_SECRET` | Ya | Minimal 32 karakter |
| `JWT_EXPIRE_DAYS` | Tidak | Default 7 |
| `GOOGLE_CLIENT_ID` | Untuk Google | Audience ID token |
| `AUTO_MIGRATE` | Tidak | Default `true` |
| `AUTO_SEED` | Tidak | Default `true`; badge + dialog |
| `ADMIN_EMAIL` | Untuk admin | Akun admin awal |
| `ADMIN_PASSWORD` | Untuk admin | Minimal 12 karakter (8 saat `DEBUG=true`) |
| `ADMIN_NAME` | Tidak | Nama tampilan admin |
| `CORS_ORIGINS` | Tidak | Kosongkan untuk mobile-only |
| `DEFAULT_TZ_OFFSET_MINUTES` | Tidak | Default `420` |

### Web (`webapp/.env` / container)

| Variabel | Wajib | Keterangan |
|---|---|---|
| `APP_KEY` | Ya | `php artisan key:generate --show` |
| `APP_URL` | Ya | URL publik web |
| `SESSION_DRIVER` | Tidak | `file` (default) atau `database` |
| `SESSION_SECURE_COOKIE` | Produksi | `true` di HTTPS |
| `KUMI_API_URL` | Ya | `http://127.0.0.1:8000` atau `http://api:8000` |
| `KUMI_TZ_OFFSET` | Tidak | Default `420` (WIB) |

### Deployment (`deploy/.env`)

Lihat contoh lengkap di [`deploy/.env.example`](deploy/.env.example). Variabel
baru untuk web: `WEB_DOMAIN`, `APP_KEY`, `APP_NAME`, `KUMI_API_TIMEOUT`. Variabel
admin: `ADMIN_EMAIL`, `ADMIN_PASSWORD`, `ADMIN_NAME`.

---

## Keamanan

- Jangan commit `.env`, kredensial, keystore, atau token.
- JWT mobile disimpan di `flutter_secure_storage`; JWT admin hanya di sesi
  server Laravel.
- Cookie sesi produksi memakai `Secure`, `SameSite=Lax`, dan `HttpOnly`.
- CSRF aktif pada seluruh form admin.
- Endpoint admin membaca ulang `role` dan `is_active` dari database pada setiap
  request.
- Caddy menambahkan HSTS, `X-Content-Type-Options`, `X-Frame-Options`,
  `Referrer-Policy`, dan `Permissions-Policy`.
- Rate limit auth tersedia di API; pertimbangkan rate limit edge untuk produksi
  publik.
- `/docs`, `/redoc`, dan introspeksi GraphQL nonaktif saat `DEBUG=false`.

---

## Dokumentasi

| Dokumen | Isi |
|---|---|
| [`docs/BRD.md`](docs/BRD.md) | Business Requirements Document v1.1 |
| [`docs/PRD.md`](docs/PRD.md) | Product Requirements Document v1.1 |
| [`docs/02-architecture-deployment.md`](docs/02-architecture-deployment.md) | Arsitektur, Docker, deployment |
| [`docs/03-database-erd.md`](docs/03-database-erd.md) | Skema & ERD |
| [`docs/04-api-contract.md`](docs/04-api-contract.md) | Kontrak REST |
| [`docs/05-ui-ux-wireframe.md`](docs/05-ui-ux-wireframe.md) | Wireframe & flow |
| [`docs/06-repo-guidelines.md`](docs/06-repo-guidelines.md) | Aturan repositori |
| [`docs/09-graphql.md`](docs/09-graphql.md) | GraphQL hybrid API |
| [`docs/16-status-dan-rencana-lanjutan.md`](docs/16-status-dan-rencana-lanjutan.md) | Status proyek & tahapan lanjutan |
| [`docs/12-sprint-log.md`](docs/12-sprint-log.md) | Catatan perubahan per sprint |
| [`docs/13-api-reference.md`](docs/13-api-reference.md) | Referensi REST + GraphQL + admin |
| [`docs/14-manual-steps.md`](docs/14-manual-steps.md) | Checklist rilis & langkah manual |
| [`webapp/README.md`](webapp/README.md) | Setup dan struktur web Laravel |

---

## Roadmap dan batasan

Sudah tersedia di kode:

- Mobile: auth email/Google, tugas, home, profil, streak, badge, dialog,
  notifikasi lokal, pengaturan server.
- Backend: GraphQL + REST, migrasi, seed, admin API, test.
- Web: landing page, login admin, dashboard, pengguna, tugas, badge, dialog.
- Deployment: Docker Compose + Caddy untuk web dan API.

Belum diverifikasi/dikerjakan:

- Login Google dengan kredensial nyata dan perangkat fisik.
- UAT browser/operator untuk seluruh halaman admin.
- Integration/E2E test terhadap MariaDB dan browser.
- Release signing Android dengan app ID final.
- Fitur pasca-MVP: pemulihan kata sandi mandiri, push notification, dark mode,
  integrasi kalender, dan multi-bahasa.

Rincian backlog dan status per fitur ada di [`docs/PRD.md`](docs/PRD.md)
Lampiran B.

---

## Kontribusi

Ikuti [`docs/06-repo-guidelines.md`](docs/06-repo-guidelines.md): branch
`feature/*`/`fix/*` dari `development`, Conventional Commits, dan PR dengan CI
hijau.
