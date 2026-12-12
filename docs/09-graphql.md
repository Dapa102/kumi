# Kumi — GraphQL Hybrid API

**Versi:** 1.1
**Endpoint:** `POST /graphql`
**Peran:** API utama aplikasi Flutter. REST tetap tersedia sebagai fallback dan untuk health check.

---

## 1. Mengapa Hybrid?

Kumi memakai dua transport di atas satu lapisan bisnis yang sama:

| Transport | Dipakai untuk | Status |
|---|---|---|
| GraphQL `/graphql` | Home, tugas, profil, achievement, dialog maskot, login | API utama |
| REST `/api/v1/**` | Fallback klien, integrasi sederhana, dokumentasi OpenAPI | Tetap didukung |
| REST `/api/v1/admin/**` | Konsol admin Laravel (server-to-server) | REST only |
| REST `/health` | Health check Docker/Caddy/monitoring | Wajib |

Semua resolver GraphQL dan router REST memanggil fungsi yang sama di
`backend/app/services/`. Tidak ada logika bisnis yang diduplikasi.

Flutter memakai GraphQL secara default (`USE_GRAPHQL=true`). Bila dijalankan
dengan `--dart-define=USE_GRAPHQL=false`, repository kembali memakai REST tanpa
perubahan UI.

---

## 2. Autentikasi & Header

GraphQL memakai kontrak yang sama dengan REST:

```http
POST /graphql
Content-Type: application/json
Authorization: Bearer <jwt>
X-Timezone-Offset: 420
```

| Header | Wajib | Keterangan |
|---|---|---|
| `Authorization: Bearer <jwt>` | Ya, kecuali mutation auth (`registerWithPassword`, `loginWithPassword`, `loginWithGoogle`) | JWT lokal hasil login |
| `X-Timezone-Offset` | Tidak | Offset menit dari UTC; default `DEFAULT_TZ_OFFSET_MINUTES` |
| `Content-Type` | Ya | `application/json` |

Daftar dan masuk dengan email + password:

```graphql
mutation Register($email: String!, $password: String!, $name: String!) {
  registerWithPassword(email: $email, password: $password, name: $name) {
    accessToken
    tokenType
    expiresIn
    isNewUser
    user { id email name pictureUrl role isActive currentStreak createdAt }
  }
}

mutation Login($email: String!, $password: String!) {
  loginWithPassword(email: $email, password: $password) {
    accessToken
    isNewUser
    user { id email name role isActive }
  }
}
```

Login Google tetap tersedia sebagai opsi:

```graphql
mutation LoginGoogle($idToken: String!) {
  loginWithGoogle(idToken: $idToken) {
    accessToken
    tokenType
    expiresIn
    isNewUser
    user { id email name pictureUrl role isActive currentStreak createdAt }
  }
}
```

Setelah menerima `accessToken`, klien menyimpannya di secure storage dan
mengirimnya pada setiap operasi berikutnya.

---

## 3. Skema

Skema lengkap dapat dilihat di GraphiQL saat `DEBUG=true`
(`http://localhost:8000/graphql`) atau lewat introspeksi:

```bash
curl -s http://localhost:8000/graphql \
  -H 'Content-Type: application/json' \
  -d '{"query":"{ __schema { queryType { name } mutationType { name } } }"}'
```

### 3.1 Query

| Field | Argumen | Mengembalikan | Auth |
|---|---|---|---|
| `me` | — | `UserProfile` + statistik | Ya |
| `tasks` | `date`, `status`, `limit`, `offset` | `TaskList` | Ya |
| `task` | `id` | `Task` | Ya |
| `achievements` | — | `AchievementList` | Ya |
| `kumiDialog` | `context`, `excludeId` | `Dialog` | Ya |
| `home` | `date`, `context` | Profil + tugas + achievement + dialog | Ya |

Contoh dashboard tunggal:

```graphql
query Home($date: Date) {
  home(date: $date) {
    profile {
      id
      email
      name
      role
      isActive
      currentStreak
      stats { totalTasks completedTasks completedToday completionRate }
    }
    tasks {
      total
      items { id title dueTime isCompleted completedAt }
    }
    achievements {
      total
      items { id code name earned earnedAt }
    }
    dialog { id context text }
  }
}
```

### 3.2 Mutation

| Field | Argumen | Mengembalikan | Auth |
|---|---|---|---|
| `registerWithPassword` | `email`, `password`, `name` | `AuthPayload` | Tidak |
| `loginWithPassword` | `email`, `password` | `AuthPayload` | Tidak |
| `loginWithGoogle` | `idToken` | `AuthPayload` | Tidak |
| `createTask` | `input: CreateTaskInput!` | `Task` | Ya |
| `updateTask` | `id`, `input: UpdateTaskInput!` | `Task` | Ya |
| `deleteTask` | `id` | `DeleteTaskPayload` | Ya |
| `toggleTaskComplete` | `id`, `isCompleted` | `TaskCompletePayload` | Ya |
| `updateProfile` | `input: UpdateProfileInput!` | `UserProfile` | Ya |

Contoh membuat tugas:

```graphql
mutation CreateTask($input: CreateTaskInput!) {
  createTask(input: $input) {
    id
    title
    description
    dueTime
    isCompleted
  }
}
```

```json
{
  "input": {
    "title": "Revisi Bab 3",
    "description": "Perbaiki metodologi",
    "dueTime": "2026-10-19T15:00:00Z"
  }
}
```

Contoh menyelesaikan tugas:

```graphql
mutation Toggle($id: Int!, $isCompleted: Boolean) {
  toggleTaskComplete(id: $id, isCompleted: $isCompleted) {
    task { id isCompleted completedAt }
    gamification {
      currentStreak
      streakIncreased
      newAchievements { id code name description icon earnedAt }
    }
  }
}
```

### 3.3 Enum

```graphql
enum TaskStatus { ALL PENDING COMPLETED }

enum DialogContext { MORNING AFTERNOON NIGHT TASK_DONE IDLE }
```

### 3.4 Peran dan konsol admin

`UserProfile` dan `AuthPayload.user` memuat `role` serta `isActive`. GraphQL
tidak menyediakan operasi admin; konsol Laravel memakai REST
`/api/v1/admin/**` agar otorisasi, paginasi, dan audit lebih mudah dikontrol.

### 3.5 Tipe waktu

- `DateTime` adalah scalar khusus yang selalu serialisasi ke UTC dengan sufiks
  `Z`, contoh `2026-10-19T15:00:00Z`.
- `Date` memakai scalar bawaan GraphQL untuk tanggal `YYYY-MM-DD`.
- Klien tetap mengirim `X-Timezone-Offset` agar batas hari lokal, streak, dan
  `completedToday` mengikuti kalender pengguna.

---

## 4. Format Error

GraphQL selalu membalas HTTP `200` untuk error domain. Klien harus memeriksa
array `errors`:

```json
{
  "data": null,
  "errors": [
    {
      "message": "Data tidak valid.",
      "path": ["createTask"],
      "extensions": {
        "code": "VALIDATION_ERROR",
        "fields": {
          "title": "Judul wajib diisi"
        }
      }
    }
  ]
}
```

| `extensions.code` | Arti |
|---|---|
| `UNAUTHORIZED` | Header/token tidak ada atau tidak valid |
| `TOKEN_EXPIRED` | JWT kedaluwarsa; klien harus logout |
| `INVALID_GOOGLE_TOKEN` | ID Token Google gagal diverifikasi |
| `EMAIL_NOT_VERIFIED` | Email Google belum terverifikasi |
| `VALIDATION_ERROR` | Input gagal validasi; lihat `extensions.fields` |
| `NOT_FOUND` | Resource tidak ada atau bukan milik pengguna |

Rate limit bukan error domain GraphQL: middleware membalas HTTP `429` dengan
body REST `{"detail": {"code": "RATE_LIMITED", ...}}` sebelum request mencapai
resolver.

`ApiClient.graphql()` di Flutter menerjemahkan envelope ini menjadi
`ApiException` dengan `code`, `message`, dan `fields`, sehingga controller tidak
perlu mengetahui transport yang dipakai.

---

## 5. Batasan & Keamanan

- **Kedalaman query maksimum 12** melalui `QueryDepthLimiter`. Query lebih dalam
  ditolak sebelum resolver dijalankan.
- **Paginasi divalidasi** pada `query tasks`: `limit` harus 1–100 dan `offset`
  tidak boleh negatif. Pelanggaran menghasilkan `VALIDATION_ERROR`.
- **Introspeksi dinonaktifkan** saat `DEBUG=false` melalui extension
  `DisableIntrospection`; GraphiQL juga nonaktif. Saat `DEBUG=true` keduanya
  tersedia untuk pengembangan.
- **Rate limiting** diterapkan per alamat IP klien: endpoint `/api/v1/auth/*`
  dibatasi 10 permintaan/menit dan endpoint lain 120 permintaan/menit (dapat
  diatur lewat `AUTH_RATE_LIMIT_PER_MINUTE` dan `RATE_LIMIT_PER_MINUTE`).
  Pelanggaran membalas HTTP `429` dengan `detail.code = "RATE_LIMITED"` dan
  header `Retry-After: 60`. Batas ini disimpan di memori proses, jadi berlaku
  per instance API; untuk skala horizontal gunakan rate limiter di edge atau
  store bersama.
- **Request ID**: setiap respons menyertakan header `X-Request-ID` (nilai dari
  klien dipakai ulang bila ada) dan log request memuat ID tersebut.
- Semua field terproteksi memanggil `_require_user()`; tidak ada akses resource
  tanpa `user_id` dari JWT.
- Resource milik pengguna lain menghasilkan `NOT_FOUND`, bukan `FORBIDDEN`,
  agar keberadaannya tidak bocor.
- GraphQL tidak membuka jalur data baru: resolver memakai service layer yang
  sama dengan REST dan tetap memfilter berdasarkan pengguna.

---

## 6. Pemetaan REST ↔ GraphQL

| Kebutuhan | REST | GraphQL |
|---|---|---|
| Login | `POST /api/v1/auth/google` | `mutation loginWithGoogle` |
| Profil | `GET /api/v1/user/profile` | `query me` |
| Ubah nama | `PUT /api/v1/user/profile` | `mutation updateProfile` |
| Daftar tugas | `GET /api/v1/tasks` | `query tasks` |
| Detail tugas | `GET /api/v1/tasks/{id}` | `query task(id:)` |
| Buat tugas | `POST /api/v1/tasks` | `mutation createTask` |
| Ubah tugas | `PUT /api/v1/tasks/{id}` | `mutation updateTask` |
| Hapus tugas | `DELETE /api/v1/tasks/{id}` | `mutation deleteTask` |
| Toggle selesai | `PATCH /api/v1/tasks/{id}/complete` | `mutation toggleTaskComplete` |
| Dialog | `GET /api/v1/kumi/dialog` | `query kumiDialog` |
| Achievement | `GET /api/v1/achievements` | `query achievements` |
| Dashboard | beberapa request | `query home` |

---

## 7. Menjalankan & Menguji

Backend:

```bash
cd backend
.venv/bin/python -m pytest tests/test_graphql.py -q
.venv/bin/python -m pytest -q
```

Flutter:

```bash
flutter test test/graphql_repository_test.dart
flutter test
```

Menjalankan aplikasi dengan GraphQL (default):

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

Memaksa fallback REST:

```bash
flutter run \
  --dart-define=API_BASE_URL=http://10.0.2.2:8000 \
  --dart-define=USE_GRAPHQL=false
```

Contoh curl:

```bash
curl -s http://localhost:8000/graphql \
  -H 'Content-Type: application/json' \
  -H "Authorization: Bearer $TOKEN" \
  -H 'X-Timezone-Offset: 420' \
  -d '{"query":"{ me { email stats { totalTasks completedToday } } }"}'
```
