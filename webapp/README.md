# Kumi Web

Landing page resmi dan konsol admin Kumi, dibangun dengan **Laravel 13** dan
Blade. Aplikasi ini tidak menyimpan data domain sendiri: semua data diambil dari
API FastAPI melalui HTTP server-to-server.

- Landing page: `/`
- Login admin: `/admin/login`
- Konsol admin: `/admin`

## Peran dalam arsitektur

```
Browser ── cookie sesi ──> Laravel ── Bearer JWT ──> FastAPI ──> MariaDB
```

JWT admin disimpan di **sesi server** Laravel. Browser hanya menerima cookie
sesi `HttpOnly`, sehingga token tidak dapat dibaca JavaScript. Laravel juga
memeriksa `user.role === "admin"` setelah login dan pada setiap request admin.

## Prasyarat

- PHP 8.3+ dengan ekstensi `intl`, `mbstring`, `curl`, `xml`, `zip`
- Composer 2
- API FastAPI berjalan (lihat `../backend/README` atau root `README.md`)

## Setup lokal

```bash
cd webapp
composer install
cp .env.example .env
php artisan key:generate
```

Sesuaikan `.env`:

```dotenv
APP_URL=http://localhost:8080
KUMI_API_URL=http://127.0.0.1:8000
KUMI_TZ_OFFSET=420
SESSION_DRIVER=file
```

Jalankan:

```bash
php artisan serve --host=127.0.0.1 --port=8080
```

Buka:

- `http://localhost:8080/` — landing page
- `http://localhost:8080/admin/login` — konsol admin

## Akun admin

Akun admin tidak dibuat dari UI. API FastAPI memprovision akun saat startup
berdasarkan environment:

```dotenv
ADMIN_EMAIL=admin@example.com
ADMIN_PASSWORD=minimal-12-karakter
ADMIN_NAME=Admin Kumi
```

Jika `ADMIN_EMAIL` dan `ADMIN_PASSWORD` kosong, provisioning dilewati. Akun
yang sudah ada akan dipromosikan menjadi `admin` dan diaktifkan. Jangan
meng-commit `.env` atau kredensial asli.

## Halaman admin

Landing page **tidak** menautkan konsol admin. Buka `URL/admin/login` secara
langsung; halaman admin memakai `noindex, nofollow` dan `/admin` diblokir di
`robots.txt`. Ini mengurangi paparan, tetapi bukan pengganti autentikasi:
keamanan utama tetap pada pengecekan `role = admin` di API.

| Halaman | Route | Fungsi |
|---|---|---|
| Ringkasan | `/admin` | Statistik platform, pengguna dan tugas terbaru |
| Pengguna | `/admin/users` | Cari/filter peran dan status, paginasi |
| Detail pengguna | `/admin/users/{id}` | Profil, statistik, tugas terbaru, ubah peran/status |
| Tugas | `/admin/tasks` | Cari/filter status, hapus tugas |
| Badge | `/admin/achievements` | Daftar, tambah, ubah, hapus badge |
| Dialog | `/admin/dialogs` | Daftar, tambah, ubah, hapus dialog |

Pengamanan yang ditegakkan API:

- Hanya akun `role = admin` dan `is_active = true` yang dapat memakai endpoint
  admin.
- Admin tidak dapat menurunkan peran atau menonaktifkan akunnya sendiri.
- Sistem menolak perubahan yang menghilangkan admin aktif terakhir.
- Akun nonaktif tidak dapat login; token lamanya langsung ditolak.

## Struktur penting

```
webapp/
├── app/
│   ├── Exceptions/KumiApiException.php
│   ├── Http/Controllers/
│   │   ├── LandingController.php
│   │   └── Admin/            # auth, dashboard, users, tasks, achievements, dialogs
│   ├── Http/Middleware/EnsureAdmin.php
│   └── Services/KumiApi.php  # client HTTP server-to-server
├── resources/views/
│   ├── landing.blade.php
│   └── admin/                # layout, login, dashboard, CRUD
├── public/css/               # landing.css, admin.css
├── routes/web.php
├── tests/Feature/            # landing, auth admin, CRUD dengan Http::fake
├── Dockerfile
└── docker/entrypoint.sh
```

## Testing dan format

```bash
php artisan test
./vendor/bin/pint --test
```

Feature test memakai `Http::fake`, jadi API tidak perlu berjalan saat test.

## Docker

Dari root repositori:

```bash
make dev-up   # API :8000, web :8080
make prod-up  # Caddy :80/:443, web + API + MariaDB
```

Variabel yang dibutuhkan container web (lihat `../deploy/.env.example`):

| Variabel | Keterangan |
|---|---|
| `APP_KEY` | `php artisan key:generate --show` |
| `APP_URL` | URL publik web |
| `WEB_DOMAIN` | Domain web untuk Caddy |
| `KUMI_API_URL` | URL API internal, mis. `http://api:8000` |
| `KUMI_TZ_OFFSET` | Offset menit, `420` untuk WIB |

Dokumen arsitektur lengkap: [`../docs/02-architecture-deployment.md`](../docs/02-architecture-deployment.md).
