# Kumi — Arsitektur Sistem & Panduan Deployment

**Versi:** 2.1
**Bergantung pada:** `docs/BRD.md`, `docs/PRD.md`
**Stack:** Flutter (Android) · FastAPI · GraphQL (Strawberry) · Laravel 13 (web + admin) · MariaDB · Docker Compose · Caddy

---

## 1. Prinsip Arsitektur

1. **Client-server dengan batas yang jelas.** Flutter dan web Laravel hanya berbicara
   dengan API. Tidak ada akses langsung ke basis data dari klien maupun web.
2. **Hybrid GraphQL + REST.** GraphQL di `/graphql` adalah API utama aplikasi.
   REST di `/api/v1/**` tetap tersedia sebagai fallback, integrasi, dan dokumentasi
   OpenAPI. Keduanya memakai *service layer* yang sama.
3. **Backend stateless.** State sesi disimpan di klien sebagai JWT. API dapat
   di-restart tanpa kehilangan sesi.
4. **Satu pintu masuk.** Hanya Caddy yang terbuka ke publik (port 80/443).
   Container API dan MariaDB berada di jaringan Docker internal.
5. **Konfigurasi lewat environment.** Tidak ada secret di dalam image atau repositori.
6. **MVP sesederhana mungkin.** Tidak ada message broker, cache layer, atau
   orkestrator cluster. Satu VPS, empat container (Caddy, web, API, DB).

---

## 2. High-Level Architecture

### 2.1 Diagram

```
┌──────────────────────────────┐      ┌──────────────────────────────┐
│      Perangkat Android       │      │        Browser publik        │
│  ┌────────────────────────┐  │      │  ┌────────────────────────┐  │
│  │  Flutter App           │  │      │  │ Landing page (Blade)   │  │
│  │  ├─ UI + state         │  │      │  │ Admin console (Blade)  │  │
│  │  ├─ ApiClient          │  │      │  │ Cookie sesi HttpOnly   │  │
│  │  └─ Secure storage JWT │  │      │  └────────────────────────┘  │
│  └────────────────────────┘  │      └──────────────┬───────────────┘
└──────────────┬───────────────┘                     │ HTTPS (443)
               │ HTTPS (443)                         │ cookie sesi
               │ GraphQL / REST · Bearer JWT          ▼
               │                        ┌──────────────────────────────┐
               │                        │  VPS: container web          │
               │                        │  Laravel + Apache            │
               │                        │  JWT admin disimpan server-  │
               │                        │  side, tidak ke browser      │
               │                        └──────────────┬───────────────┘
               │                                       │ HTTP internal
               ▼                                       ▼
┌──────────────────────────────────────────────────────────────┐
│                         VPS Publik                            │
│  ┌────────────────────────────────────────────────────────┐  │
│  │  Container: caddy                                      │  │
│  │  ├─ TLS otomatis (Let's Encrypt)                       │  │
│  │  ├─ WEB_DOMAIN  → web:80                               │  │
│  │  └─ API_DOMAIN  → api:8000                             │  │
│  └───────────────────────────┬────────────────────────────┘  │
│                              │ jaringan Docker internal      │
│                              ▼                               │
│  ┌────────────────────────────────────────────────────────┐  │
│  │  Container: api (FastAPI + Uvicorn)                    │  │
│  │  ├─ graphql/   schema · context · types                │  │
│  │  ├─ routers/   auth · user · tasks · kumi · achievements│ │
│  │  │             admin                                    │ │
│  │  ├─ services/  use-case yang dipakai REST, GraphQL,     │ │
│  │  │             dan admin                                │ │
│  │  ├─ models/    SQLAlchemy                              │  │
│  │  └─ schemas/   Pydantic                                │  │
│  └───────────────────────────┬────────────────────────────┘  │
│                              │ mysql:// (3306, internal)     │
│                              ▼                               │
│  ┌────────────────────────────────────────────────────────┐  │
│  │  Container: db (MariaDB 11)                            │  │
│  │  └─ volume: mariadb_data (persisten)                   │  │
│  └────────────────────────────────────────────────────────┘  │
│                                                              │
│  ┌────────────────────────────────────────────────────────┐  │
│  │  Layanan eksternal: Google Identity (verifikasi token) │  │
│  └────────────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────────────┘
```

### 2.2 Alur komunikasi

1. **Flutter → Caddy → API.** Aplikasi mengirim HTTPS ke `https://api.<domain>/graphql`
   atau `/api/v1/...`. Caddy mengakhiri TLS dan meneruskan ke `api:8000`.
2. **Browser → Caddy → Web.** Pengunjung membuka `https://<WEB_DOMAIN>`. Caddy
   meneruskan ke container `web:80` (Laravel + Apache).
3. **Laravel → FastAPI.** Halaman admin memanggil `http://api:8000/api/v1/admin/**`
   dengan JWT yang disimpan pada sesi server. Browser hanya menerima cookie sesi.
4. **FastAPI → MariaDB.** SQLAlchemy + PyMySQL ke `db:3306`. Kredensial berasal
   dari environment.
5. **FastAPI → Google.** Hanya pada login: ID Token diverifikasi memakai
   `google-auth` (signature, `aud`, `iss`, `exp`).
6. **Respons kembali** melalui jalur yang sama sebagai HTML (web) atau JSON
   GraphQL/REST (mobile).

### 2.3 Komponen & tanggung jawab

| Komponen | Tanggung jawab | Tidak bertanggung jawab atas |
|---|---|---|
| Flutter app | UI, state, penyimpanan JWT, penjadwalan notifikasi lokal | Otorisasi, perhitungan streak |
| Laravel web | Landing page, form login admin, rendering tabel/kartu, session server-side, validasi form | Logika bisnis domain, akses langsung MariaDB |
| Caddy | TLS otomatis, routing per domain, kompresi, HTTP→HTTPS | Logika bisnis |
| FastAPI | Autentikasi, otorisasi, validasi, GraphQL/REST, akses data | Rendering UI, penjadwalan notifikasi |
| Service layer | Aturan bisnis bersama untuk REST dan GraphQL | Detail transport HTTP |
| MariaDB | Persistensi relasional, constraint, indeks | Logika aplikasi |
| Google Identity | Penerbitan identitas | Otorisasi resource Kumi |

---

## 3. Strategi API Hybrid

### 3.1 Pembagian transport

| Transport | Path | Peran |
|---|---|---|
| GraphQL | `POST /graphql` | API utama Flutter |
| REST | `/api/v1/**` | Fallback, integrasi, dokumentasi OpenAPI |
| Health | `GET /health` | Docker healthcheck, Caddy, monitoring |

GraphQL menyediakan query `home` yang menggabungkan profil, tugas, achievement,
dan dialog dalam satu round-trip. REST tetap dipertahankan agar klien lama dan
pengujian end-to-end tidak rusak.

### 3.2 Satu service layer

```
GraphQL resolver ─┐
                  ├──> app/services/*.py ──> SQLAlchemy ──> MariaDB
REST router ──────┘
```

Contoh: `app/services/tasks.py` menangani validasi tenggat, kepemilikan tugas,
streak, dan achievement. Router `app/routers/tasks.py` dan resolver GraphQL hanya
menerjemahkan input/output.

### 3.3 Kontrak bersama

- JWT yang sama di header `Authorization: Bearer <token>`.
- `X-Timezone-Offset` yang sama untuk batas hari lokal dan streak.
- Kode error domain yang sama (`UNAUTHORIZED`, `TOKEN_EXPIRED`,
  `VALIDATION_ERROR`, `NOT_FOUND`, dst.).
- REST membungkus error dalam `{"detail": {...}}`; GraphQL memakai
  `errors[].extensions.code` dan `extensions.fields`.
- Timestamp selalu UTC dengan sufiks `Z`.

Detail operasi GraphQL ada di [`docs/09-graphql.md`](09-graphql.md).

### 3.4 Batasan GraphQL

- `QueryDepthLimiter(max_depth=12)` menolak query terlalu dalam.
- Semua field terproteksi memerlukan JWT; tidak ada akses lintas pengguna.
- GraphiQL/introspeksi hanya aktif saat `DEBUG=true`.
- GraphQL tidak menambah jalur data baru: resolver memakai service yang sama
  dengan REST dan tetap memfilter `user_id`.

---

## 4. Alur Autentikasi Google Sign-In

### 4.1 Alur ringkas

```
Flutter dapat ID Token → kirim ke FastAPI (GraphQL/REST)
→ FastAPI verifikasi ke Google → FastAPI kembalikan JWT lokal
```

### 4.2 Sequence diagram

```
Flutter                 Google Identity           FastAPI                  MariaDB
   │                          │                      │                       │
   │ 1. Sign in (native)      │                      │                       │
   ├─────────────────────────>│                      │                       │
   │ 2. ID Token (JWT)        │                      │                       │
   │<─────────────────────────┤                      │                       │
   │                          │                      │                       │
   │ 3. GraphQL loginWithGoogle(idToken)             │                       │
   ├────────────────────────────────────────────────>│                       │
   │                          │ 4. Verifikasi token  │                       │
   │                          │<─────────────────────┤                       │
   │                          │ 5. Payload (sub,email,name,picture)           │
   │                          ├─────────────────────>│                       │
   │                          │                      │ 6. UPSERT user by google_id
   │                          │                      ├──────────────────────>│
   │                          │                      │ 7. user record        │
   │                          │                      │<──────────────────────┤
   │                          │                      │ 8. Terbitkan JWT lokal │
   │ 9. AuthPayload {accessToken, user}              │                       │
   │<────────────────────────────────────────────────┤                       │
   │ 10. Simpan JWT di secure storage                │                       │
   │                                                  │                       │
   │ 11. GraphQL query me / tasks                     │                       │
   │     Authorization: Bearer …                      │                       │
   ├────────────────────────────────────────────────>│ 12. Validasi JWT      │
   │                                                  ├──────────────────────>│
   │ 13. data profil/tugas                            │                       │
   │<────────────────────────────────────────────────┤                       │
```

### 4.3 Aturan verifikasi

| Pemeriksaan | Aturan |
|---|---|
| Signature | Divalidasi terhadap sertifikat publik Google |
| `aud` | Harus sama dengan `GOOGLE_CLIENT_ID` backend |
| `iss` | `accounts.google.com` atau `https://accounts.google.com` |
| `exp` | Belum kedaluwarsa |
| `email_verified` | Harus `true` |

### 4.4 Token lokal

- Algoritma: HS256 dengan `JWT_SECRET`.
- Klaim: `sub` (user id), `iat`, `exp`.
- Umur: 7 hari (MVP). Tidak ada refresh token; sesi berakhir memaksa login ulang.
- Transport: header `Authorization: Bearer <token>`.

### 4.5 Konfigurasi Google Cloud Console

1. Buat project di Google Cloud Console.
2. Aktifkan **Google Identity** / OAuth consent screen (External, mode testing).
3. Buat **OAuth 2.0 Client ID** tipe **Android**: daftarkan package name
   (`com.example.kumi`) dan SHA-1 fingerprint debug/release.
4. Buat **Web application** client ID untuk `serverClientId` pada `google_sign_in`,
   agar ID Token berisi audience yang dapat diverifikasi backend.
5. Salin client ID Web ke `GOOGLE_CLIENT_ID` di environment backend dan
   `--dart-define=GOOGLE_CLIENT_ID=...` saat build Flutter.

---

## 5. Struktur Repositori

```
kumi/
├── lib/                     # aplikasi Flutter
│   ├── core/                # config, api client, storage, theme, notifications
│   ├── features/            # auth, home, tasks, profile
│   └── main.dart
├── test/                    # widget/unit test Flutter
├── backend/
│   ├── app/
│   │   ├── main.py          # REST + GraphQL router + error handler
│   │   ├── config.py
│   │   ├── database.py
│   │   ├── deps.py
│   │   ├── graphql/         # schema, context, types
│   │   ├── models/
│   │   ├── schemas/
│   │   ├── routers/
│   │   └── services/        # logika bisnis bersama
│   ├── tests/
│   ├── requirements.txt
│   ├── Dockerfile
│   └── .env.example
├── webapp/                  # Laravel: landing page + konsol admin
│   ├── app/Http/Controllers/Admin/
│   ├── app/Services/KumiApi.php # client server-to-server ke FastAPI
│   ├── resources/views/     # landing.blade.php + admin/*
│   ├── public/css/          # landing.css + admin.css
│   ├── tests/Feature/       # feature test dengan Http::fake
│   └── Dockerfile
├── landing/                 # arsip desain statis (tidak dideploy)
├── deploy/
│   ├── docker-compose.yml       # produksi: db + api + web + caddy
│   ├── docker-compose.dev.yml   # development: db + api + web
│   ├── Caddyfile
│   └── .env.example
├── .github/workflows/ci.yml
├── Makefile
├── docs/
└── README.md
```

---

## 6. Konfigurasi Docker

### 6.1 `backend/Dockerfile`

```dockerfile
FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

RUN apt-get update \
    && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app ./app

EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
    CMD curl -fsS http://localhost:8000/health || exit 1

CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000", "--proxy-headers"]
```

`--proxy-headers` diperlukan agar FastAPI membaca `X-Forwarded-Proto` dari Caddy.

### 6.1.1 `webapp/Dockerfile` (Laravel)

Multi-stage build:

1. `composer:2` meng-install dependency produksi (`--no-dev`) dan mengoptimalkan
   autoload.
2. `php:8.3-apache` menjadi runtime; ekstensi `intl`, `mbstring`, `curl`, `xml`,
   `zip`, dan `pdo_mysql` dipasang; `mod_rewrite` diaktifkan; document root
   diarahkan ke `public/`.
3. `docker/entrypoint.sh` memvalidasi `APP_KEY`, menyiapkan direktori
   `storage`/`bootstrap/cache`, lalu menjalankan `config:cache`, `route:cache`,
   dan `view:cache` sebelum Apache start.

Container berjalan di port 80 internal dan hanya diekspos melalui Caddy.

### 6.2 `deploy/docker-compose.yml` (produksi)

```yaml
services:
  db:
    image: mariadb:11.4
    restart: unless-stopped
    environment:
      MARIADB_ROOT_PASSWORD: ${MARIADB_ROOT_PASSWORD:?wajib}
      MARIADB_DATABASE: ${MARIADB_DATABASE:?wajib}
      MARIADB_USER: ${MARIADB_USER:?wajib}
      MARIADB_PASSWORD: ${MARIADB_PASSWORD:?wajib}
    volumes:
      - mariadb_data:/var/lib/mysql
    healthcheck:
      test: ["CMD", "healthcheck.sh", "--connect", "--innodb_initialized"]
      interval: 10s
      timeout: 5s
      retries: 10
    networks: [kumi-net]

  api:
    build:
      context: ../backend
    restart: unless-stopped
    depends_on:
      db:
        condition: service_healthy
    environment:
      DEBUG: ${DEBUG:-false}
      DATABASE_URL: mysql+pymysql://${MARIADB_USER}:${MARIADB_PASSWORD}@db:3306/${MARIADB_DATABASE}
      JWT_SECRET: ${JWT_SECRET:?wajib}
      JWT_EXPIRE_DAYS: ${JWT_EXPIRE_DAYS:-7}
      GOOGLE_CLIENT_ID: ${GOOGLE_CLIENT_ID:-}
      CORS_ORIGINS: ${CORS_ORIGINS:-}
      AUTO_SEED: ${AUTO_SEED:-true}
      DEFAULT_TZ_OFFSET_MINUTES: ${DEFAULT_TZ_OFFSET_MINUTES:-420}
      ADMIN_EMAIL: ${ADMIN_EMAIL:-}
      ADMIN_PASSWORD: ${ADMIN_PASSWORD:-}
      ADMIN_NAME: ${ADMIN_NAME:-Admin Kumi}
      TZ: ${TZ:-Asia/Jakarta}
    expose: ["8000"]
    networks: [kumi-net]

  web:
    build:
      context: ../webapp
    restart: unless-stopped
    depends_on:
      api:
        condition: service_healthy
    environment:
      APP_ENV: production
      APP_KEY: ${APP_KEY:?wajib}
      APP_URL: https://${WEB_DOMAIN}
      APP_TIMEZONE: ${TZ:-Asia/Jakarta}
      SESSION_DRIVER: file
      SESSION_SECURE_COOKIE: "true"
      KUMI_API_URL: http://api:8000
      KUMI_TZ_OFFSET: ${DEFAULT_TZ_OFFSET_MINUTES:-420}
    expose: ["80"]
    networks: [kumi-net]

  caddy:
    image: caddy:2-alpine
    restart: unless-stopped
    depends_on:
      api:
        condition: service_healthy
    environment:
      WEB_DOMAIN: ${WEB_DOMAIN:?wajib, mis. example.com}
      API_DOMAIN: ${API_DOMAIN:?wajib, mis. api.example.com}
    ports:
      - "80:80"
      - "443:443"
      - "443:443/udp"
    volumes:
      - ./Caddyfile:/etc/caddy/Caddyfile:ro
      - caddy_data:/data
      - caddy_config:/config
    networks: [kumi-net]

volumes:
  mariadb_data:
  caddy_data:
  caddy_config:

networks:
  kumi-net:
    driver: bridge
```

**Catatan penting:**

- Hanya Caddy yang mempublikasikan port ke host. API memakai `expose`, bukan `ports`.
- MariaDB tidak mempublikasikan port sama sekali.
- `depends_on` dengan `condition: service_healthy` mencegah API start sebelum DB siap,
  dan web start sebelum API sehat.
- Web tidak memakai database sendiri: sesi, cache, dan view memakai filesystem container.
- Volume `caddy_data` menyimpan sertifikat agar tidak diterbitkan ulang setiap rebuild.

### 6.3 `deploy/Caddyfile`

```caddyfile
{$WEB_DOMAIN} {
    encode gzip zstd
    reverse_proxy web:80
}

{$API_DOMAIN} {
    encode gzip zstd
    reverse_proxy api:8000
}
```

Caddy otomatis menerbitkan dan memperbarui sertifikat Let's Encrypt untuk domain
yang diarahkan ke server.

> `deploy/nginx/kumi.conf` dipertahankan sebagai konfigurasi alternatif manual
> (mis. bila host sudah memakai Nginx). Stack utama di `deploy/docker-compose.yml`
> memakai Caddy dan tidak membaca direktori tersebut.

### 6.4 Development stack

`deploy/docker-compose.dev.yml` menjalankan MariaDB + API + web dengan:

- port API `8000:8000` terbuka untuk emulator/perangkat lokal,
- port web `8080:80` untuk landing dan admin lokal,
- volume `../backend/app:/app/app` dan `uvicorn --reload` pada API,
- `DEBUG=true`, `AUTO_SEED=true`, `APP_DEBUG=true`.

```bash
docker compose -f deploy/docker-compose.dev.yml up -d --build
```

### 6.5 Environment variables

File `deploy/.env` (tidak di-commit):

| Variabel | Wajib | Contoh | Keterangan |
|---|---|---|---|
| `MARIADB_ROOT_PASSWORD` | Ya | `ubah-ini` | Administrasi container |
| `MARIADB_DATABASE` | Ya | `kumi` | Nama basis data |
| `MARIADB_USER` | Ya | `kumi_app` | User aplikasi (bukan root) |
| `MARIADB_PASSWORD` | Ya | `ubah-ini` | Kata sandi user aplikasi |
| `JWT_SECRET` | Ya | 64 karakter acak | `openssl rand -hex 32`; minimal 32 karakter |
| `AUTO_MIGRATE` | Tidak | `true` | Jalankan migrasi Alembic saat startup |
| `KUMI_API_TIMEOUT` | Tidak | `10` | Timeout HTTP Laravel → API (detik) |
| `JWT_EXPIRE_DAYS` | Tidak | `7` | Umur token |
| `GOOGLE_CLIENT_ID` | Ya | `123-abc.apps.googleusercontent.com` | Audience yang divalidasi |
| `WEB_DOMAIN` | Ya | `example.com` | Domain landing + admin (Caddy + HTTPS otomatis) |
| `API_DOMAIN` | Ya | `api.example.com` | Domain API (Caddy + HTTPS otomatis) |
| `APP_KEY` | Ya | `base64:...` | Key Laravel; `php artisan key:generate --show` |
| `APP_NAME` | Tidak | `Kumi` | Nama aplikasi web |
| `KUMI_API_URL` | Tidak | `http://api:8000` | URL API internal untuk Laravel |
| `ADMIN_EMAIL` | Ya* | `admin@example.com` | Akun admin awal; kosongkan untuk melewati provisioning |
| `ADMIN_PASSWORD` | Ya* | acak ≥ 12 karakter (≥ 8 saat `DEBUG=true`) | Kata sandi admin awal; wajib bila `ADMIN_EMAIL` diisi. Nilai pendek hanya untuk pengembangan |
| `ADMIN_NAME` | Tidak | `Admin Kumi` | Nama tampilan admin awal |
| `CORS_ORIGINS` | Tidak | kosong | Android tidak mengirim Origin; isi hanya bila butuh Flutter Web |
| `AUTO_SEED` | Tidak | `true` | Seed achievement/dialog saat startup |
| `DEFAULT_TZ_OFFSET_MINUTES` | Tidak | `420` | Fallback bila klien tidak mengirim `X-Timezone-Offset` |
| `TZ` | Tidak | `Asia/Jakarta` | Zona waktu log |

### 6.6 Perintah operasional

```bash
# build dan jalankan
cd deploy && docker compose up -d --build

# lihat log
docker compose logs -f api caddy

# cek status
docker compose ps

# seed manual (biasanya otomatis saat startup)
docker compose exec api python -m app.seed

# backup basis data (variabel dibaca di dalam container)
docker compose exec -T db \
  sh -c 'mariadb-dump -u root -p"$MARIADB_ROOT_PASSWORD" "$MARIADB_DATABASE"' > backup.sql
```

Dari root repositori, gunakan `make dev-up`, `make prod-up`, `make seed`,
`make backup`, dan `make prod-logs`. Jika hanya tersedia binary lama, jalankan
`COMPOSE=docker-compose make prod-up`.

---

## 7. Strategi Deployment VPS

### 7.1 Prasyarat

- VPS Ubuntu 22.04/24.04, minimal 1 vCPU / 1 GB RAM (2 GB disarankan).
- Domain dengan record `A` untuk domain web (mis. `example.com`) dan `api.<domain>`
  mengarah ke IP VPS.
- Akses SSH dengan user non-root bersudo.
- Port 80 dan 443 terbuka; port 8000/3306 tidak.

### 7.2 Langkah deployment

**Langkah 1 — Hardening dasar server.**

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y docker.io docker-compose-v2 git ufw
sudo ufw allow OpenSSH
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw enable
```

**Langkah 2 — Ambil kode dan siapkan environment.**

```bash
sudo mkdir -p /opt/kumi && sudo chown "$USER":"$USER" /opt/kumi
git clone <repo-url> /opt/kumi
cd /opt/kumi/deploy
cp .env.example .env
nano .env   # isi seluruh nilai; JWT_SECRET = `openssl rand -hex 32`
# APP_KEY: cd ../webapp && php artisan key:generate --show
chmod 600 .env
```

**Langkah 3 — Jalankan stack.**

```bash
docker compose up -d --build
docker compose ps
```

Saat API start, akun admin dari `ADMIN_EMAIL`/`ADMIN_PASSWORD` dibuat atau
dipromosikan otomatis. Ganti kata sandi contoh sebelum go-live.

**Langkah 4 — Verifikasi.**

```bash
curl -fsS https://api.example.com/health
curl -fsS https://api.example.com/graphql \
  -H 'Content-Type: application/json' \
  -d '{"query":"{ __schema { queryType { name } } }"}'
curl -fsSI https://example.com/          # landing 200
curl -fsSI https://example.com/admin/login # halaman login admin 200
```

Caddy menangani HTTP→HTTPS dan perpanjangan sertifikat. Tidak perlu Certbot
atau konfigurasi Nginx terpisah.

### 7.3 CORS

Flutter Android tidak menerapkan same-origin policy, sehingga CORS tidak
diperlukan untuk aplikasi mobile. CORS hanya relevan bila:

- aplikasi dijalankan sebagai Flutter Web, atau
- dokumentasi diakses dari browser pada origin berbeda.

Untuk produksi mobile-only, biarkan `CORS_ORIGINS` kosong. Bila Flutter Web
dipakai, isi daftar origin eksplisit (bukan `*` jika memakai cookie).

### 7.4 Hardening tambahan

- Nonaktifkan `/docs` dan `/redoc` di produksi (`DEBUG=false`).
- Container API sudah berjalan sebagai user non-root (`kumi`, UID 10001).
- Batasi SSH dengan key-only (`PasswordAuthentication no`).
- Pasang `fail2ban` untuk SSH.
- Backup harian `mariadb-dump` + rotasi 7 hari (cron).
- Pantau disk/memori dengan `docker stats`; gunakan logrotate untuk log container.
- Gunakan `restart: unless-stopped` agar container pulih setelah reboot.

### 7.5 Checklist go-live

- [ ] `GET https://api.<domain>/health` mengembalikan `{"status":"ok"}`
- [ ] Landing page `https://<WEB_DOMAIN>/` tampil dan aset CSS/SVG dimuat
- [ ] `/admin/login` dapat dibuka; login admin berhasil; non-admin ditolak
- [ ] Landing page tidak menampilkan tautan ke `/admin/login`
- [ ] `ADMIN_PASSWORD` bukan nilai contoh dan minimal 12 karakter
      (`DEBUG=false`; kata sandi pendek seperti `password` hanya untuk lokal)
- [ ] JWT admin tidak terlihat di localStorage/cookie yang dapat dibaca JS
- [ ] Sertifikat HTTPS valid dan otomatis diperbarui
- [ ] Port 8000 dan 3306 tidak terbuka ke publik (`sudo ss -tlnp`)
- [ ] `.env` berisi secret kuat dan permission `600`
- [ ] `JWT_SECRET` bukan nilai contoh
- [ ] Login Google berhasil dari perangkat Android fisik terhadap API produksi
- [ ] GraphQL `query me` berhasil dengan JWT produksi
- [ ] REST fallback (`USE_GRAPHQL=false`) masih berfungsi
- [ ] Backup basis data terjadwal dan pernah diuji restore
- [ ] Log tidak memuat token, ID Token, atau data pribadi

### 7.6 Rollback

```bash
cd /opt/kumi
git checkout <commit-sebelumnya>
cd deploy
docker compose up -d --build
```

Skema MVP dikelola dengan migrasi aditif, sehingga rollback kode umumnya tidak
memerlukan rollback basis data. Untuk migrasi destruktif, backup wajib dibuat
lebih dahulu.

---

## 8. Notifikasi & Zona Waktu

### 8.1 Notifikasi lokal

- Notifikasi dijadwalkan di perangkat 15 menit sebelum `due_time`.
- Tidak ada push server/FCM pada MVP.
- Saat aplikasi mulai atau pengguna login, klien mengambil tugas `pending` dan
  menjadwalkan ulang seluruh reminder (`cancelAllPendingNotifications()` lalu
  `scheduleTaskReminder()`).
- Saat tugas selesai/dihapus, reminder dibatalkan.
- Saat logout, seluruh reminder dibatalkan agar tidak bocor ke akun berikutnya.
- Izin notifikasi Android 13+ diminta saat layar Tugas pertama kali dibuka.

### 8.2 Zona waktu

- Timestamp disimpan sebagai naive UTC dan dikirim dengan sufiks `Z`.
- Klien mengirim `X-Timezone-Offset` (menit dari UTC, mis. `420` untuk WIB).
- Backend memakai offset tersebut untuk batas hari lokal, `completed_today`,
  filter tanggal, dan perhitungan streak.
- Tanpa header, backend memakai `DEFAULT_TZ_OFFSET_MINUTES`.

---

## 9. Alur Data Ringkas per Fitur

| Fitur | Alur |
|---|---|
| Login | Flutter → Google → ID Token → GraphQL `loginWithGoogle` → verifikasi → JWT |
| Lihat tugas | Flutter → GraphQL `tasks`/`home` → MariaDB → JSON |
| Tambah tugas | Flutter → GraphQL `createTask` → validasi → MariaDB → jadwalkan notifikasi |
| Selesai tugas | Flutter → GraphQL `toggleTaskComplete` → streak + badge → animasi maskot |
| Dialog maskot | Flutter → GraphQL `kumiDialog` → pilih dialog acak sesuai konteks |
| Fallback | Flutter (`USE_GRAPHQL=false`) → REST `/api/v1/**` → service layer yang sama |
| Notifikasi | Sepenuhnya di perangkat; dijadwalkan ulang saat start/login |

---

## 10. Keputusan Arsitektur (ADR Ringkas)

| # | Keputusan | Alternatif | Alasan |
|---|---|---|---|
| 1 | JWT lokal setelah verifikasi Google | Sesi server-side | Stateless, sederhana, cocok untuk satu layanan |
| 2 | GraphQL hybrid, REST tetap hidup | GraphQL-only atau REST-only | Satu API utama untuk klien, fallback dan kompatibilitas terjaga |
| 3 | Service layer bersama | Logika terpisah per transport | Menghindari duplikasi aturan bisnis |
| 4 | Caddy sebagai reverse proxy | Nginx + Certbot | HTTPS otomatis, konfigurasi jauh lebih sedikit |
| 5 | Notifikasi lokal, bukan push | FCM | Menghindari dependensi layanan push dan konfigurasi tambahan |
| 6 | Dialog berbasis aturan (tabel) | LLM | Sesuai batasan out-of-scope; deterministik dan murah |
| 7 | SQLAlchemy + PyMySQL | Async driver | Sederhana; beban MVP tidak menuntut async DB |
| 8 | API dan DB hanya di jaringan internal | Publikasi port langsung | Mengurangi permukaan serangan; TLS terpusat di Caddy |
