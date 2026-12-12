# Kumi — Referensi API

**Versi:** 1.3
**Tanggal:** 12 Desember 2026
**Basis URL lokal:** `http://127.0.0.1:8000`
**Basis URL produksi:** `https://<API_DOMAIN>` (mis. `https://api.example.com`)

Dokumen ini merangkum **seluruh API yang benar-benar tersedia di kode saat ini**:
REST `/api/v1/**` dan GraphQL `POST /graphql`. Dokumen rinci ada di:

- [`04-api-contract.md`](04-api-contract.md) — kontrak REST.
- [`09-graphql.md`](09-graphql.md) — skema dan contoh GraphQL.

Aplikasi Flutter memakai **GraphQL secara default** (`USE_GRAPHQL=true`); REST
tetap tersedia sebagai fallback dan untuk integrasi lain. Keduanya memakai
service layer, JWT, aturan timezone, dan kode error yang sama.

---

## 1. Konvensi Umum

### 1.1 Header

| Header | Arah | Wajib | Keterangan |
|---|---|---|---|
| `Content-Type: application/json` | Request | Ya untuk POST/PUT/PATCH | Format body |
| `Authorization: Bearer <jwt>` | Request | Ya di endpoint terproteksi | Token dari login/register |
| `X-Timezone-Offset` | Request | Tidak | Offset klien dari UTC dalam menit (`420` = WIB). Dipakai untuk batas hari lokal, `completed_today`, dan streak. Default dari `DEFAULT_TZ_OFFSET_MINUTES` (0 bila tidak diisi) |
| `X-Request-ID` | Request | Tidak | ID korelasi. Bila dikirim, nilainya dipakai ulang; bila tidak, server membuat baru |
| `X-Request-ID` | Response | Selalu | ID korelasi untuk log |
| `Retry-After` | Response | Saat `429` | Selalu `60` detik |

### 1.2 Autentikasi

- Login/register menghasilkan JWT HS256 berisi `sub` (user id), `iat`, dan `exp`.
- Masa berlaku default **7 hari** (`JWT_EXPIRE_DAYS=7`), dikirim juga sebagai
  `expires_in` dalam detik.
- Endpoint terproteksi selalu memfilter data dengan `user_id` dari token.
- Resource milik pengguna lain dibalas `404 NOT_FOUND` (bukan `403`) agar
  keberadaannya tidak bocor.
- Setiap request membaca ulang `users.role` dan `users.is_active`. Akun
  nonaktif langsung ditolak `403 ACCOUNT_DISABLED`, termasuk token yang sudah
  terbit. Endpoint `/api/v1/admin/**` juga mensyaratkan `role = admin`.
- Respons login/register memuat `user.role` dan `user.is_active`.
- `TOKEN_EXPIRED` berarti klien harus menghapus sesi dan login ulang.

### 1.3 Format waktu

- Timestamp: ISO 8601 UTC dengan sufiks `Z`, contoh `2026-10-19T09:30:00Z`.
- Tanggal tanpa waktu: `YYYY-MM-DD`.
- Database menyimpan naive UTC; konversi hari lokal dilakukan memakai
  `X-Timezone-Offset`.

### 1.4 Paginasi

Daftar tugas memakai `limit`/`offset` (bukan cursor):

| Parameter | Default | Batas |
|---|---|---|
| `limit` | 50 | 1–100 |
| `offset` | 0 | ≥ 0 |

Respons daftar selalu `{ "items": [...], "total": <jumlah total> }`.

### 1.5 Rate limiting

Dibatasi per alamat IP klien, per proses API:

| Bucket | Path | Default |
|---|---|---|
| Auth | `/api/v1/auth/*` | 10 permintaan/menit |
| Umum | semua path lain kecuali `OPTIONS` dan `/health` | 120 permintaan/menit |

Dapat diubah lewat `AUTH_RATE_LIMIT_PER_MINUTE` dan `RATE_LIMIT_PER_MINUTE`.
Pelanggaran membalas HTTP `429`:

```json
{
  "detail": {
    "code": "RATE_LIMITED",
    "message": "Terlalu banyak permintaan. Coba lagi sebentar."
  }
}
```

Karena disimpan di memori proses, batas ini berlaku per instance API. Untuk
skala horizontal, pindahkan ke reverse proxy/edge atau store bersama.

### 1.6 Format error REST

```json
{
  "detail": {
    "code": "VALIDATION_ERROR",
    "message": "Data tidak valid.",
    "fields": {
      "title": "Judul wajib diisi"
    }
  }
}
```

`fields` hanya ada pada error validasi. GraphQL memakai kode yang sama di
`errors[].extensions.code` dan `errors[].extensions.fields`.

### 1.7 Kode error

| HTTP | `code` | Kapan |
|---|---|---|
| 400 | `BAD_REQUEST` | Permintaan tidak dapat diproses |
| 401 | `UNAUTHORIZED` | Header/token tidak ada atau tidak valid |
| 401 | `TOKEN_EXPIRED` | JWT kedaluwarsa |
| 401 | `INVALID_CREDENTIALS` | Email/password salah |
| 401 | `INVALID_GOOGLE_TOKEN` | ID Token Google gagal diverifikasi |
| 401 | `EMAIL_NOT_VERIFIED` | Email Google belum terverifikasi |
| 403 | `FORBIDDEN` | Bukan admin, atau perubahan admin tidak diizinkan |
| 403 | `ACCOUNT_DISABLED` | Akun dinonaktifkan admin |
| 404 | `NOT_FOUND` | Resource tidak ada atau bukan milik pengguna |
| 409 | `EMAIL_ALREADY_REGISTERED` | Email sudah dipakai |
| 409 | `CONFLICT` | Duplikasi kode badge atau konflik data admin |
| 422 | `VALIDATION_ERROR` | Body/parameter gagal validasi |
| 429 | `RATE_LIMITED` | Melebihi batas permintaan |
| 500 | `INTERNAL_ERROR` | Kesalahan server |

---

## 2. Ringkasan Endpoint REST

| # | Method | Path | Auth | Sukses | Deskripsi |
|---|---|---|---|---|---|
| 1 | POST | `/api/v1/auth/register` | Tidak | `201` | Daftar dengan email + password |
| 2 | POST | `/api/v1/auth/login` | Tidak | `200` | Masuk dengan email + password |
| 3 | POST | `/api/v1/auth/google` | Tidak | `200` | Tukar ID Token Google dengan JWT lokal |
| 4 | GET | `/api/v1/user/profile` | Ya | `200` | Profil + statistik |
| 5 | PUT | `/api/v1/user/profile` | Ya | `200` | Ubah nama tampilan |
| 6 | GET | `/api/v1/tasks` | Ya | `200` | Daftar tugas (filter tanggal/status) |
| 7 | POST | `/api/v1/tasks` | Ya | `201` | Buat tugas |
| 8 | GET | `/api/v1/tasks/{id}` | Ya | `200` | Detail satu tugas |
| 9 | PUT | `/api/v1/tasks/{id}` | Ya | `200` | Ubah tugas |
| 10 | DELETE | `/api/v1/tasks/{id}` | Ya | `204` | Hapus tugas |
| 11 | PATCH | `/api/v1/tasks/{id}/complete` | Ya | `200` | Toggle/set status selesai |
| 12 | GET | `/api/v1/kumi/dialog` | Ya | `200` | Dialog maskot sesuai konteks |
| 13 | GET | `/api/v1/achievements` | Ya | `200` | Daftar badge + status diraih |
| 14 | GET | `/health` | Tidak | `200`/`503` | Health check API + database |

**Admin (REST saja, wajib `role = admin`):**

| Method | Path | Sukses | Deskripsi |
|---|---|---|---|
| GET | `/api/v1/admin/overview` | `200` | Statistik + pengguna/tugas terbaru |
| GET | `/api/v1/admin/users` | `200` | Cari/filter/paginasi pengguna |
| GET | `/api/v1/admin/users/{id}` | `200` | Detail pengguna + tugas terbaru |
| PATCH | `/api/v1/admin/users/{id}` | `200` | Ubah `role` / `is_active` |
| GET | `/api/v1/admin/tasks` | `200` | Cari/filter/paginasi seluruh tugas |
| DELETE | `/api/v1/admin/tasks/{id}` | `204` | Hapus tugas siapa pun |
| GET | `/api/v1/admin/achievements` | `200` | Daftar badge |
| POST | `/api/v1/admin/achievements` | `201` | Tambah badge |
| PUT | `/api/v1/admin/achievements/{id}` | `200` | Ubah badge |
| DELETE | `/api/v1/admin/achievements/{id}` | `204` | Hapus badge |
| GET | `/api/v1/admin/dialogs` | `200` | Daftar dialog |
| POST | `/api/v1/admin/dialogs` | `201` | Tambah dialog |
| PUT | `/api/v1/admin/dialogs/{id}` | `200` | Ubah dialog |
| DELETE | `/api/v1/admin/dialogs/{id}` | `204` | Hapus dialog |

Saat `DEBUG=true`, dokumentasi OpenAPI tersedia di `GET /docs` dan
`GET /redoc`. Keduanya nonaktif saat `DEBUG=false`.

---

## 3. Detail Endpoint REST

### 3.1 POST `/api/v1/auth/register`

Membuat akun baru dengan email + password. Email dinormalisasi menjadi
lowercase dan di-trim.

**Body**

```json
{
  "email": "rani@example.com",
  "password": "rahasia123",
  "name": "Rani Putri"
}
```

Validasi: `email` valid, `password` 8–128 karakter, `name` 1–100 karakter
(tidak boleh kosong setelah trim).

**Respons `201`**

```json
{
  "access_token": "eyJhbGciOiJIUzI1NiIs...",
  "token_type": "bearer",
  "expires_in": 604800,
  "is_new_user": true,
  "user": {
    "id": 1,
    "email": "rani@example.com",
    "name": "Rani Putri",
    "picture_url": null,
    "current_streak": 0,
    "created_at": "2026-12-07T09:00:00Z"
  }
}
```

Error: `409 EMAIL_ALREADY_REGISTERED`, `422 VALIDATION_ERROR`.

### 3.2 POST `/api/v1/auth/login`

**Body**

```json
{
  "email": "rani@example.com",
  "password": "rahasia123"
}
```

**Respons `200`**: sama dengan `AuthResponse`, dengan `is_new_user=false`.

Error: `401 INVALID_CREDENTIALS`, `422 VALIDATION_ERROR`.

### 3.3 POST `/api/v1/auth/google`

Menukar Google ID Token dengan JWT lokal. Pengguna baru dibuat otomatis.
Akun password yang email-nya sama **tidak** ditautkan otomatis (mencegah
account takeover); pengguna diarahkan login dengan email/password.

**Body**

```json
{
  "id_token": "<google-id-token>"
}
```

Validasi: panjang 20–4096 karakter. Respons sama dengan `AuthResponse`.

Error: `401 INVALID_GOOGLE_TOKEN`, `401 EMAIL_NOT_VERIFIED`,
`409 EMAIL_ALREADY_REGISTERED`, `422 VALIDATION_ERROR`.

### 3.4 GET `/api/v1/user/profile`

**Respons `200`**

```json
{
  "id": 1,
  "email": "rani@example.com",
  "name": "Rani Putri",
  "picture_url": "https://...",
  "current_streak": 3,
  "last_completed_date": "2026-12-06",
  "created_at": "2026-12-01T08:00:00Z",
  "stats": {
    "total_tasks": 12,
    "completed_tasks": 7,
    "completed_today": 2,
    "completion_rate": 0.5833
  }
}
```

`completed_today` dan streak mengikuti hari lokal berdasarkan
`X-Timezone-Offset`.

### 3.5 PUT `/api/v1/user/profile`

**Body**

```json
{
  "name": "Rani P."
}
```

`name` 1–100 karakter, di-trim. Respons sama dengan profil lengkap.

### 3.6 GET `/api/v1/tasks`

**Query**

| Parameter | Wajib | Nilai |
|---|---|---|
| `date` | Tidak | `YYYY-MM-DD`, difilter menurut hari lokal |
| `status` | Tidak | `all` (default), `pending`, `completed` |
| `limit` | Tidak | 1–100, default 50 |
| `offset` | Tidak | ≥ 0, default 0 |

**Respons `200`**

```json
{
  "items": [
    {
      "id": 10,
      "title": "Revisi Bab 3",
      "description": "Tambahkan hasil uji",
      "due_time": "2026-12-08T10:00:00Z",
      "is_completed": false,
      "completed_at": null,
      "created_at": "2026-12-07T09:00:00Z",
      "updated_at": "2026-12-07T09:00:00Z"
    }
  ],
  "total": 1
}
```

### 3.7 POST `/api/v1/tasks`

**Body**

```json
{
  "title": "Revisi Bab 3",
  "description": "Tambahkan hasil uji",
  "due_time": "2026-12-08T10:00:00Z"
}
```

Aturan: `title` 1–150 karakter dan tidak boleh blank, `description` maksimal
1000 karakter, `due_time` **harus di masa depan**.

**Respons `201`**: objek tugas. Header `Location: /api/v1/tasks/{id}`.

Error: `422 VALIDATION_ERROR` dengan `fields.due_time` bila tenggat lampau.

### 3.8 GET `/api/v1/tasks/{id}`

**Respons `200`**: objek tugas. Error: `404 NOT_FOUND`.

### 3.9 PUT `/api/v1/tasks/{id}`

Body sama dengan create. Aturan khusus:

- Tenggat baru **hanya divalidasi bila berubah**.
- Tugas yang sudah overdue tetap bisa diedit judul/deskripsinya selama
  `due_time` tidak diubah.
- Tugas yang sudah selesai tidak divalidasi tenggatnya.

Error: `404 NOT_FOUND`, `422 VALIDATION_ERROR`.

### 3.10 DELETE `/api/v1/tasks/{id}`

**Respons `204`** tanpa body. Menghapus tugas dan menghitung ulang streak bila
tugas itu sudah selesai. Error: `404 NOT_FOUND`.

### 3.11 PATCH `/api/v1/tasks/{id}/complete`

Body opsional:

```json
{ "is_completed": true }
```

- Tanpa body / `is_completed: null` → toggle status saat ini.
- `true` → selesai (idempotent; `completed_at` tidak berubah bila sudah selesai).
- `false` → belum selesai.

**Respons `200`**

```json
{
  "id": 10,
  "title": "Revisi Bab 3",
  "description": "Tambahkan hasil uji",
  "due_time": "2026-12-08T10:00:00Z",
  "is_completed": true,
  "completed_at": "2026-12-07T12:00:00Z",
  "created_at": "2026-12-07T09:00:00Z",
  "updated_at": "2026-12-07T12:00:00Z",
  "gamification": {
    "current_streak": 3,
    "streak_increased": true,
    "new_achievements": [
      {
        "id": 1,
        "code": "first_steps",
        "name": "Langkah Pertama",
        "description": "Selesaikan tugas pertamamu",
        "icon": "badge_first",
        "earned_at": "2026-12-07T12:00:00Z"
      }
    ]
  }
}
```

`new_achievements` hanya berisi badge yang **baru** diraih pada aksi tersebut.

### 3.12 GET `/api/v1/kumi/dialog`

**Query**

| Parameter | Wajib | Nilai |
|---|---|---|
| `context` | Tidak | `morning`, `afternoon`, `night`, `task_done`, `idle` |
| `exclude_id` | Tidak | ID dialog yang ingin dihindari, ≥ 1 |

**Respons `200`**

```json
{
  "id": 7,
  "context": "morning",
  "text": "Selamat pagi! Hari ini kita mulai pelan-pelan, ya."
}
```

Bila konteks tidak dikirim, service memilih berdasarkan waktu lokal pengguna.
Bila tidak ada dialog yang cocok, error `NOT_FOUND`.

### 3.13 GET `/api/v1/achievements`

**Respons `200`**

```json
{
  "items": [
    {
      "id": 1,
      "code": "first_steps",
      "name": "Langkah Pertama",
      "description": "Selesaikan tugas pertamamu",
      "icon": "badge_first",
      "earned": true,
      "earned_at": "2026-12-07T12:00:00Z"
    }
  ],
  "total": 6
}
```

Badge bawaan dari seed:

| `code` | Nama | Kriteria |
|---|---|---|
| `first_steps` | Langkah Pertama | Total 1 tugas selesai |
| `task_10` | Produktif | Total 10 tugas selesai |
| `task_50` | Sangat Produktif | Total 50 tugas selesai |
| `streak_3` | Tiga Hari | Streak 3 hari |
| `streak_7` | Seminggu Konsisten | Streak 7 hari |
| `streak_30` | Sebulan Penuh | Streak 30 hari |

### 3.14 GET `/health`

Tidak butuh auth dan tidak kena rate limit.

**Respons `200`**

```json
{
  "status": "ok",
  "database": "ok",
  "version": "1.0.0",
  "time": "2026-12-07T09:00:00Z"
}
```

Bila database tidak dapat dihubungi: `503` dengan `status: "degraded"` dan
`database: "error"`.

### 3.15 Admin `/api/v1/admin/**`

Semua endpoint pada bagian ini memerlukan `Authorization: Bearer <jwt>` milik
akun dengan `role = "admin"` dan `is_active = true`. Token pengguna biasa
dibalas `403 FORBIDDEN`. Laravel memanggil endpoint ini dari server; JWT tidak
dikirim ke browser.

#### GET `/api/v1/admin/overview`

```json
{
  "stats": {
    "total_users": 42,
    "active_users": 40,
    "admin_users": 2,
    "new_users_7d": 5,
    "active_users_7d": 18,
    "total_tasks": 310,
    "completed_tasks": 180,
    "pending_tasks": 130,
    "completion_rate": 0.5806,
    "completed_today": 7,
    "total_achievements": 6,
    "total_dialogs": 13
  },
  "recent_users": [],
  "recent_tasks": []
}
```

#### GET `/api/v1/admin/users`

Query: `q` (nama/email), `role` (`user`/`admin`), `active` (`true`/`false`),
`limit` (1–100, default 20), `offset` (default 0).

```json
{
  "items": [
    {
      "id": 2,
      "email": "rani@example.com",
      "name": "Rani",
      "picture_url": null,
      "role": "user",
      "is_active": true,
      "current_streak": 3,
      "created_at": "2026-12-01T08:00:00Z",
      "last_login_at": "2026-12-12T01:00:00Z",
      "total_tasks": 5,
      "completed_tasks": 3
    }
  ],
  "total": 1
}
```

#### PATCH `/api/v1/admin/users/{id}`

Body minimal salah satu:

```json
{ "role": "admin", "is_active": true }
```

Aturan:

- Admin tidak dapat menurunkan peran atau menonaktifkan akun sendiri → `403`.
- Perubahan yang menghilangkan admin aktif terakhir → `403`.
- Akun nonaktif tidak dapat login dan token lamanya langsung ditolak.

Respons `200` memakai bentuk `AdminUserOut`. Endpoint detail
(`GET /api/v1/admin/users/{id}`) menambahkan `recent_tasks`.

#### Task, badge, dan dialog

| Endpoint | Body utama |
|---|---|
| `GET /admin/tasks?q=&status=all\|pending\|completed&limit=&offset=` | — |
| `DELETE /admin/tasks/{id}` | — |
| `POST /admin/achievements` | `code`, `name`, `description`, `icon`, `criteria_type` (`total_completed`/`streak`), `criteria_value` |
| `PUT /admin/achievements/{id}` | sama dengan create |
| `POST /admin/dialogs` | `context` (`morning`/`afternoon`/`night`/`task_done`/`idle`), `text`, `is_active` |
| `PUT /admin/dialogs/{id}` | sama dengan create |

Kode badge duplikat dibalas `409 CONFLICT`. Validasi mengikuti aturan Pydantic
dan mengembalikan `422 VALIDATION_ERROR` dengan `fields`.

---

## 4. GraphQL

**Endpoint:** `POST /graphql`
**GraphiQL:** `GET /graphql` hanya saat `DEBUG=true`
**Auth:** header `Authorization: Bearer <jwt>` untuk semua field kecuali
mutation login/register.

Saat `DEBUG=false`, introspeksi dinonaktifkan melalui `DisableIntrospection`.
Kedalaman query dibatasi 12.

### 4.1 Enum

```graphql
enum TaskStatus { ALL PENDING COMPLETED }
enum DialogContext { MORNING AFTERNOON NIGHT TASK_DONE IDLE }
```

### 4.2 Tipe utama

| Tipe | Field |
|---|---|
| `AuthPayload` | `accessToken`, `tokenType`, `expiresIn`, `isNewUser`, `user` |
| `UserType` | `id`, `email`, `name`, `pictureUrl`, `currentStreak`, `createdAt` |
| `UserProfileType` | field `UserType` + `lastCompletedDate`, `stats` |
| `UserStatsType` | `totalTasks`, `completedTasks`, `completedToday`, `completionRate` |
| `TaskType` | `id`, `title`, `description`, `dueTime`, `isCompleted`, `completedAt`, `createdAt`, `updatedAt` |
| `TaskListType` | `items`, `total` |
| `AchievementType` | `id`, `code`, `name`, `description`, `icon`, `earned`, `earnedAt` |
| `AchievementListType` | `items`, `total` |
| `GamificationType` | `currentStreak`, `streakIncreased`, `newAchievements` |
| `TaskCompleteType` | `task`, `gamification` |
| `DialogType` | `id`, `context`, `text` |
| `DeleteTaskPayload` | `success`, `deletedId` |
| `HomeDashboardType` | `profile`, `tasks`, `achievements`, `dialog` |

Input:

```graphql
input CreateTaskInput { title: String! description: String dueTime: DateTime! }
input UpdateTaskInput { title: String! description: String dueTime: DateTime! }
input UpdateProfileInput { name: String! }
```

Scalar `DateTime` menerima/mengembalikan ISO 8601 UTC (`...Z`).

### 4.3 Query

| Field | Argumen | Keterangan |
|---|---|---|
| `me` | — | Profil + statistik pengguna |
| `tasks` | `date`, `status`, `limit`, `offset` | Daftar tugas; `limit` 1–100, `offset ≥ 0` |
| `task` | `id: Int!` | Detail tugas milik pengguna |
| `achievements` | — | Semua badge + status |
| `kumiDialog` | `context`, `excludeId` | Dialog maskot |
| `home` | `date`, `context` | Dashboard gabungan dalam satu request |

Contoh:

```graphql
query Home {
  home {
    profile {
      id
      name
      currentStreak
      stats { totalTasks completedTasks completedToday completionRate }
    }
    tasks {
      total
      items { id title dueTime isCompleted }
    }
    achievements {
      total
      items { code name earned earnedAt }
    }
    dialog { text }
  }
}
```

```graphql
query Tasks($date: Date, $status: TaskStatus, $limit: Int!, $offset: Int!) {
  tasks(date: $date, status: $status, limit: $limit, offset: $offset) {
    total
    items { id title dueTime isCompleted }
  }
}
```

Variabel:

```json
{ "date": "2026-12-07", "status": "PENDING", "limit": 50, "offset": 0 }
```

Catatan: pada skema GraphQL saat ini argumen `date` bertipe `Date` bawaan
Strawberry dan dikirim sebagai string `YYYY-MM-DD`; `status` memakai enum
`TaskStatus`.

### 4.4 Mutation

| Mutation | Argumen | Keterangan |
|---|---|---|
| `loginWithGoogle` | `idToken: String!` | Login Google |
| `registerWithPassword` | `email`, `password`, `name` | Daftar akun |
| `loginWithPassword` | `email`, `password` | Login email/password |
| `createTask` | `input: CreateTaskInput!` | Buat tugas |
| `updateTask` | `id: Int!`, `input: UpdateTaskInput!` | Ubah tugas |
| `deleteTask` | `id: Int!` | Hapus tugas |
| `toggleTaskComplete` | `id: Int!`, `isCompleted: Boolean` | Toggle/set selesai |
| `updateProfile` | `input: UpdateProfileInput!` | Ubah nama |

Contoh login:

```graphql
mutation Login($email: String!, $password: String!) {
  loginWithPassword(email: $email, password: $password) {
    accessToken
    tokenType
    expiresIn
    isNewUser
    user { id email name currentStreak }
  }
}
```

Contoh membuat tugas:

```graphql
mutation Create($input: CreateTaskInput!) {
  createTask(input: $input) {
    id
    title
    dueTime
    isCompleted
  }
}
```

Variabel:

```json
{
  "input": {
    "title": "Revisi Bab 3",
    "description": "Tambahkan hasil uji",
    "dueTime": "2026-12-08T10:00:00Z"
  }
}
```

Contoh menyelesaikan tugas:

```graphql
mutation Toggle($id: Int!) {
  toggleTaskComplete(id: $id) {
    task { id isCompleted completedAt }
    gamification {
      currentStreak
      streakIncreased
      newAchievements { code name earnedAt }
    }
  }
}
```

Contoh menghapus:

```graphql
mutation Delete($id: Int!) {
  deleteTask(id: $id) { success deletedId }
}
```

### 4.5 Error GraphQL

Error domain dibalas **HTTP 200** dengan array `errors`:

```json
{
  "data": null,
  "errors": [
    {
      "message": "Data tidak valid.",
      "path": ["createTask"],
      "extensions": {
        "code": "VALIDATION_ERROR",
        "fields": { "title": "Judul wajib diisi" }
      }
    }
  ]
}
```

Rate limit tetap membalas HTTP `429` dengan body REST, karena middleware
berjalan sebelum GraphQL. Klien perlu menangani `429` secara terpisah.

---

## 5. Ringkasan Perilaku Penting

1. **Multi-user aman:** semua query data selalu difilter `user_id`.
2. **Hari lokal:** `date`, `completed_today`, dan streak memakai
   `X-Timezone-Offset`.
3. **Overdue:** tugas lampau tidak bisa dibuat, tetapi tugas yang sudah
   overdue bisa diedit selama tenggat tidak diubah.
4. **Gamifikasi:** menyelesaikan tugas menghitung ulang streak dan badge baru
   dalam transaksi yang sama.
5. **Idempotensi:** `toggleTaskComplete` dengan `isCompleted` eksplisit aman
   dipanggil berulang; `completed_at` tidak berubah bila sudah selesai.
6. **Seed:** 6 badge dan 13 dialog awal di-seed otomatis saat startup
   (`AUTO_SEED=true`). Akun admin awal diprovision dari `ADMIN_EMAIL`,
   `ADMIN_PASSWORD` (min. 12 karakter), dan `ADMIN_NAME` setiap startup.
7. **Introspeksi & OpenAPI:** hanya aktif saat `DEBUG=true`.
8. **Rate limit:** per IP, per proses; lihat bagian 1.5.
9. **Admin:** endpoint admin hanya REST, membaca ulang role/status dari DB,
   dan tidak tersedia melalui GraphQL.
