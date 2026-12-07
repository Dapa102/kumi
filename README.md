# Kumi

Aplikasi *daily companion* untuk manajemen tugas mahasiswa dan pekerja muda.
Aplikasi Flutter Android (`lib/`) dengan backend FastAPI (`backend/`), database
MySQL/MariaDB, dan deployment Docker Compose + Caddy (`deploy/`).

Backend memakai arsitektur **hybrid GraphQL + REST**:

- GraphQL di `/graphql` menjadi API utama aplikasi.
- REST di `/api/v1/**` tetap tersedia sebagai fallback dan untuk integrasi.
- Health check di `/health` untuk Docker, Caddy, dan monitoring.
- Keduanya memakai service layer yang sama di `backend/app/services/`.

Detail kontrak GraphQL ada di [`docs/09-graphql.md`](docs/09-graphql.md); kontrak
REST ada di [`docs/04-api-contract.md`](docs/04-api-contract.md).

## Prasyarat

- Flutter 3.50+ / Dart 3.14+
- Python 3.12+
- Docker & Docker Compose (untuk backend + database)
- Domain publik bila ingin HTTPS otomatis via Caddy

## Menjalankan aplikasi Flutter

```bash
flutter pub get
flutter run \
  --dart-define=API_BASE_URL=http://10.0.2.2:8000 \
  --dart-define=GOOGLE_CLIENT_ID=xxx.apps.googleusercontent.com
```

`API_BASE_URL` default `http://10.0.2.2:8000` (emulator Android).

Aplikasi mendukung **daftar/masuk dengan email + password** (default) dan login
Google sebagai opsi tambahan. `GOOGLE_CLIENT_ID` hanya perlu diisi bila ingin
mengaktifkan tombol Google; tanpa nilai itu tombolnya disembunyikan. Jangan
menyimpan nilai sensitif di dalam `lib/`.

GraphQL aktif secara default. Untuk memaksa fallback REST:

```bash
flutter run \
  --dart-define=API_BASE_URL=http://10.0.2.2:8000 \
  --dart-define=USE_GRAPHQL=false
```

Perintah kualitas kode:

```bash
dart format .
flutter analyze
flutter test
```

## Menjalankan backend secara lokal

```bash
cd backend
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt -r requirements-dev.txt
cp .env.example .env   # wajib; isi JWT_SECRET hasil `openssl rand -hex 32`
uvicorn app.main:app --reload
```

`JWT_SECRET` wajib diisi minimal 32 karakter — API menolak start jika kosong.
Achievement dan dialog awal di-seed otomatis saat startup (`AUTO_SEED=true`, idempotent).

Skema database dikelola dengan **Alembic**. Saat `AUTO_MIGRATE=true` (default),
API menjalankan `alembic upgrade head` otomatis saat startup, termasuk
meng-upgrade database lama yang belum punya kolom `users.password_hash`.
Migrasi manual:

```bash
cd backend
.venv/bin/alembic upgrade head      # memakai DATABASE_URL dari .env
.venv/bin/alembic current
```

Matikan `AUTO_MIGRATE` hanya untuk test atau bila migrasi dijalankan terpisah
oleh pipeline rilis.

Rate limit default: 10 permintaan/menit untuk `/api/v1/auth/*` dan 120
permintaan/menit untuk endpoint lain per alamat IP. Ubah lewat
`AUTH_RATE_LIMIT_PER_MINUTE` dan `RATE_LIMIT_PER_MINUTE`.

Endpoint lokal:

| Endpoint | Keterangan |
|---|---|
| `http://127.0.0.1:8000/graphql` | GraphQL + GraphiQL saat `DEBUG=true` |
| `http://127.0.0.1:8000/api/v1/**` | REST fallback |
| `http://127.0.0.1:8000/health` | Health check API + database |
| `http://127.0.0.1:8000/docs` | OpenAPI REST (nonaktif di produksi) |

Tes dan lint backend:

```bash
cd backend
.venv/bin/python -m pytest -q
.venv/bin/ruff check --no-cache .
.venv/bin/ruff format --check --no-cache .
```

## Menjalankan stack development (Docker)

```bash
cp deploy/.env.example deploy/.env
# isi JWT_SECRET, password MariaDB, dan GOOGLE_CLIENT_ID
make dev-up
```

Atau tanpa Makefile:

```bash
docker compose -f deploy/docker-compose.dev.yml up -d --build
```

API tersedia di `http://127.0.0.1:8000` dengan hot reload. Hentikan dengan
`make dev-down`.

Jika mesin hanya memiliki binary lama, gunakan:

```bash
COMPOSE=docker-compose make dev-up
```

## Deployment produksi (Docker Compose + Caddy)

Topologi produksi:

```
Internet ──HTTPS──> Caddy (80/443) ──internal──> FastAPI (api:8000) ──> MariaDB
```

Hanya Caddy yang membuka port ke publik. API dan database berada di jaringan
Docker internal; API tidak dipublikasikan ke host.

### 1. Siapkan server

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y docker.io docker-compose-v2 git ufw
sudo ufw allow OpenSSH
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw enable
```

Arahkan record DNS `A` untuk `api.<domain>` ke IP VPS. Caddy akan menerbitkan
sertifikat HTTPS otomatis setelah domain mengarah ke server.

### 2. Siapkan environment

```bash
sudo mkdir -p /opt/kumi && sudo chown "$USER":"$USER" /opt/kumi
git clone <repo-url> /opt/kumi
cd /opt/kumi/deploy
cp .env.example .env
nano .env   # isi seluruh nilai; JWT_SECRET hasil `openssl rand -hex 32`
chmod 600 .env
```

Nilai penting di `deploy/.env`:

```dotenv
MARIADB_ROOT_PASSWORD=<password-kuat>
MARIADB_DATABASE=kumi
MARIADB_USER=kumi_app
MARIADB_PASSWORD=<password-kuat>
JWT_SECRET=<openssl rand -hex 32>
GOOGLE_CLIENT_ID=<web-client-id>.apps.googleusercontent.com
API_DOMAIN=api.example.com
CORS_ORIGINS=
DEBUG=false
```

### 3. Jalankan stack

```bash
cd /opt/kumi/deploy
docker compose up -d --build
docker compose ps
docker compose logs -f api caddy
```

Atau dari root repositori:

```bash
make prod-up
make prod-logs
```

### 4. Verifikasi publik

```bash
curl -fsS https://api.example.com/health
curl -fsS https://api.example.com/graphql \
  -H 'Content-Type: application/json' \
  -d '{"query":"{ __typename }"}'
```

Introspeksi sengaja nonaktif di produksi (`DEBUG=false`), jadi jangan memakai
query `__schema` untuk verifikasi. Gunakan `{ __typename }` atau query bisnis
yang membutuhkan token.

Caddy menyimpan sertifikat di volume `caddy_data`, sehingga tetap valid setelah
container dibuat ulang. Perpanjangan sertifikat ditangani otomatis oleh Caddy.

### 5. Operasional

```bash
# Seed manual (biasanya otomatis saat startup)
make seed

# Backup database
make backup

# Lihat log
make prod-logs

# Update kode
git pull
make prod-up

# Hentikan stack
make prod-down
```

Jangan pernah meng-commit `deploy/.env` atau nilai secret apa pun. Ganti
`JWT_SECRET` untuk membatalkan semua token lama.

## CI

`.github/workflows/ci.yml` menjalankan:

1. Backend: install dependencies, `ruff check`, `ruff format --check`, `pytest`.
2. Flutter: `dart format --set-exit-if-changed`, `flutter analyze`, `flutter test`.
3. Docker: build image API.

`flutter analyze` dijalankan dengan `--no-fatal-infos` karena Flutter 3.50 masih
memunculkan info deprecation untuk import `package:flutter/material.dart` lama.

## Dokumentasi

| Dokumen | Isi |
|---|---|
| [`docs/BRD.md`](docs/BRD.md) | Business Requirements Document (BRD) |
| [`docs/PRD.md`](docs/PRD.md) | Product Requirements Document (PRD) |
| [`docs/02-architecture-deployment.md`](docs/02-architecture-deployment.md) | Arsitektur & deployment |
| [`docs/03-database-erd.md`](docs/03-database-erd.md) | Skema & ERD |
| [`docs/04-api-contract.md`](docs/04-api-contract.md) | Kontrak REST |
| [`docs/05-ui-ux-wireframe.md`](docs/05-ui-ux-wireframe.md) | Wireframe & flow |
| [`docs/06-repo-guidelines.md`](docs/06-repo-guidelines.md) | Aturan repositori |
| [`docs/07-stitch-figma-workflow.md`](docs/07-stitch-figma-workflow.md) | Alur desain Stitch/Figma |
| [`docs/08-stitch-interaction-prompts.md`](docs/08-stitch-interaction-prompts.md) | Prompt interaksi Stitch |
| [`docs/09-graphql.md`](docs/09-graphql.md) | GraphQL hybrid API |
| [`docs/10-ui-redesign.md`](docs/10-ui-redesign.md) | Arah redesign & design system |
| [`docs/11-sprint-plan.md`](docs/11-sprint-plan.md) | Rencana sprint pasca-audit |
| [`docs/12-sprint-log.md`](docs/12-sprint-log.md) | Catatan perubahan per sprint |
| [`docs/13-api-reference.md`](docs/13-api-reference.md) | Referensi lengkap REST + GraphQL |
| [`docs/14-manual-steps.md`](docs/14-manual-steps.md) | Checklist langkah manual & rilis |

## Kontribusi

Ikuti [`docs/06-repo-guidelines.md`](docs/06-repo-guidelines.md): branch
`feature/*`/`fix/*` dari `development`, Conventional Commits, dan PR dengan CI hijau.
