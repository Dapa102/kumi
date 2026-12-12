# Landing page Kumi (arsip desain)

> **Status: legacy.** Situs resmi sekarang disajikan oleh aplikasi Laravel di
> `webapp/` (landing page + panel admin). Folder ini disimpan sebagai arsip
> desain dan sumber konten awal; folder ini **tidak lagi dideploy** ke GitHub
> Pages. Lihat `docs/02-architecture-deployment.md` untuk alur deploy saat ini.

Halaman statis untuk `https://dbluesc.site` dengan tombol unduh APK. Tidak
butuh VPS: halaman disajikan oleh **GitHub Pages**, file APK oleh
**GitHub Releases**.

## Cara kerja (historis)

> Alur di bawah menggambarkan deployment lama. Situs resmi sekarang adalah
> Laravel di `webapp/`. Bagian ini disimpan sebagai referensi desain.

```
https://dbluesc.site                     → GitHub Pages (folder landing/) [lama]
https://github.com/Dapa102/kumi/releases → APK + checksum
```

Tombol unduh memakai URL tetap:

```
https://github.com/Dapa102/kumi/releases/latest/download/kumi.apk
```

URL itu selalu menunjuk aset `kumi.apk` pada rilis terbaru. Halaman juga
membaca GitHub API untuk menampilkan versi dan ukuran file secara otomatis;
kalau API tidak tersedia, tombol tetap mengarah ke halaman Releases.

## 1. (Historis) Aktifkan GitHub Pages

1. Buka repository → **Settings** → **Pages**.
2. Bagian **Build and deployment** → **Source** pilih **GitHub Actions**.
3. Buka tab **Actions**, jalankan workflow **Deploy landing page** (atau push
   perubahan di `landing/` ke branch `main`).
4. Setelah job hijau, buka **Settings → Pages** lagi, isi **Custom domain**
   dengan `dbluesc.site`, lalu **Save**.
5. Tunggu status HTTPS menjadi aktif, lalu centang **Enforce HTTPS**.
   Penerbitan sertifikat biasanya 1–30 menit setelah DNS benar.

Folder `landing/CNAME` sudah berisi `dbluesc.site` sebagai cadangan.

## 2. (Historis) Atur DNS di Cloudflare

Di dashboard Cloudflare untuk `dbluesc.site` → **DNS → Records**, tambahkan:

| Type | Name | Content | Proxy |
|---|---|---|---|
| A | `@` | `185.199.108.153` | **DNS only** (awan abu-abu) |
| A | `@` | `185.199.109.153` | **DNS only** |
| A | `@` | `185.199.110.153` | **DNS only** |
| A | `@` | `185.199.111.153` | **DNS only** |
| CNAME | `www` | `dapa102.github.io` | **DNS only** |

Opsional (IPv6), juga **DNS only**:

| Type | Name | Content |
|---|---|---|
| AAAA | `@` | `2606:50c0:8000::153` |
| AAAA | `@` | `2606:50c0:8001::153` |
| AAAA | `@` | `2606:50c0:8002::153` |
| AAAA | `@` | `2606:50c0:8003::153` |

**Penting:** biarkan **DNS only** (awan abu-abu) saat pertama kali agar GitHub
bisa menerbitkan sertifikat HTTPS. Setelah HTTPS aktif, kalau ingin memakai
proxy Cloudflare (awan oranye), ubah **SSL/TLS → Overview** menjadi
**Full (strict)**. Jangan pakai mode **Flexible** — akan terjadi redirect loop.

Cek propagasi:

```bash
dig +short dbluesc.site
dig +short www.dbluesc.site
```

## 3. Publikasikan APK

APK dibangun oleh workflow **Release APK** (`.github/workflows/release.yml`)
saat ada tag `v*`.

### 3a. Buat keystore rilis (sekali saja)

```bash
keytool -genkeypair -v -keystore ~/kumi-release.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias kumi
```

Simpan file dan password di tempat aman. **Jangan commit** `*.jks` atau
`android/key.properties`. Kalau keystore hilang, kamu tidak bisa merilis
pembaruan yang menimpa instalasi lama.

Ubah ke base64 untuk GitHub Secret:

```bash
base64 -w0 ~/kumi-release.jks > keystore.b64
```

Lalu di repository → **Settings → Secrets and variables → Actions**:

| Tipe | Nama | Isi |
|---|---|---|
| Secret | `ANDROID_KEYSTORE_BASE64` | isi file `keystore.b64` |
| Secret | `ANDROID_STORE_PASSWORD` | password keystore |
| Secret | `ANDROID_KEY_ALIAS` | `kumi` |
| Secret | `ANDROID_KEY_PASSWORD` | password key |

Jika secrets ini belum diisi, workflow tetap jalan tetapi APK ditandatangani
dengan debug key (muncul peringatan di log). Itu cukup untuk uji coba, tetapi
**jangan dipakai untuk rilis publik jangka panjang**.

### 3b. Atur URL API

Repository → **Settings → Secrets and variables → Actions → Variables**:

| Nama | Contoh | Keterangan |
|---|---|---|
| `API_BASE_URL` | `https://api.dbluesc.site` | Alamat backend yang dipakai APK |
| `GOOGLE_CLIENT_ID` | `xxx.apps.googleusercontent.com` | Opsional, untuk login Google |

Jika `API_BASE_URL` tidak diisi, workflow memakai `https://api.dbluesc.site`.

### 3c. Buat rilis

```bash
git tag v1.0.0
git push origin v1.0.0
```

Atau jalankan manual: **Actions → Release APK → Run workflow**, isi `tag`
dengan `v1.0.0`.

Hasil rilis berisi:

```
kumi.apk
kumi.apk.sha256
```

## 4. Backend tetap wajib tersedia

Landing page dan APK bisa terbit tanpa server, tetapi **aplikasi tidak bisa
login tanpa backend yang dapat diakses publik**. Karena belum ada VPS, pilihan
yang realistis:

- **Render / Koyeb** (Docker gratis) + **Aiven MySQL** (paket gratis).
- **Railway** (kredit awal, MySQL sebagai plugin).

Langkahnya singkat:

1. Deploy `backend/` sebagai Docker service.
2. Isi environment: `DATABASE_URL`, `JWT_SECRET` (minimal 32 karakter),
   `DEBUG=false`, `CORS_ORIGINS=https://dbluesc.site`,
   `GOOGLE_CLIENT_ID` bila memakai login Google.
3. Arahkan `API_BASE_URL` ke URL service tersebut, lalu rilis ulang APK.

Sampai backend aktif, aplikasi tetap bisa dipasang, tetapi layar masuk akan
gagal terhubung.

### Opsi sementara tanpa VPS: Cloudflare Tunnel

Kalau hanya butuh demo dan komputer kamu bisa tetap menyala:

```bash
# terminal 1 — backend lokal
make dev-up

# terminal 2 — ekspos ke internet
cloudflared tunnel --url http://127.0.0.1:8000
```

Cloudflare memberi URL `https://xxxx.trycloudflare.com`. Pengguna bisa
memasukkannya lewat ikon server di layar masuk aplikasi, jadi APK tidak perlu
di-build ulang. Ini bukan solusi produksi karena bergantung pada komputer yang
menyala.

## 5. Pratinjau lokal

```bash
python3 -m http.server -d landing 8080
```

Buka `http://localhost:8080`.

## 6. Alur pembaruan

1. Ubah `version:` di `pubspec.yaml`, mis. `1.1.0+2`.
2. Commit, lalu buat tag baru:
   ```bash
   git tag v1.1.0
   git push origin v1.1.0
   ```
3. Workflow membangun APK dan memperbarui rilis `latest`.
4. Landing page otomatis menampilkan versi dan ukuran terbaru (dibaca dari
   GitHub API).

## Troubleshooting

| Gejala | Penyebab & solusi |
|---|---|
| Halaman 404 | Workflow Pages belum jalan, atau Source belum diset ke GitHub Actions. |
| "DNS check unsuccessful" | Record Cloudflare belum propagasi atau masih proxy. Set **DNS only**, tunggu 5–30 menit. |
| HTTPS belum aktif | Sertifikat GitHub masih diterbitkan; tunggu, lalu centang **Enforce HTTPS**. |
| Tombol APK 404 | Belum ada rilis. Jalankan workflow **Release APK** lebih dulu. |
| APK tidak bisa login | `API_BASE_URL` salah atau backend belum online. Cek juga `CORS_ORIGINS`. |
| Redirect loop di Cloudflare | SSL/TLS diset **Flexible**. Ubah ke **Full (strict)**. |
| APK Play Protect warning | Normal untuk APK di luar Play Store. Pastikan hanya mengunduh dari rilis resmi. |
