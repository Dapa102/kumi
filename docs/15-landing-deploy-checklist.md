# Kumi — Checklist Perbaikan Deployment Landing Page

> **Status: arsip (12 Desember 2026).** Situs resmi kini disajikan oleh Laravel
> (`webapp/`) di domain web, bukan GitHub Pages. Workflow Pages sudah dihapus.
> Checklist deployment yang berlaku ada di
> [`docs/02-architecture-deployment.md`](02-architecture-deployment.md) §7 dan
> [`README.md`](../README.md#deployment-produksi). Dokumen ini dipertahankan
> sebagai catatan audit historis.

Dokumen ini adalah hasil audit pada 9 Desember 2026 dan berisi langkah perbaikan
yang harus dijalankan **berurutan**. Centang satu per satu.

- Domain: `dbluesc.site`
- Repo: `Dapa102/kumi`
- Hosting halaman: GitHub Pages (folder `landing/`)
- Hosting APK: GitHub Releases
- DNS: Cloudflare

---

## Ringkasan status audit

| Komponen | Status | Bukti |
|---|---|---|
| File landing page | Siap | Sudah di `main`, HTML/CSS valid |
| Workflow `Deploy landing page` | Siap | Run hijau |
| Workflow `Release APK` | Siap | YAML valid |
| Keystore rilis | Siap | `gradlew signingReport` → alias `kumi`, SHA-256 `28:46:B9:…:B7:5B:A8` |
| 4 Secrets GitHub | Belum terverifikasi | Nilai secret tidak bisa dibaca ulang |
| GitHub Pages aktif | **Gagal** | API `/pages` = 404, annotation = HTTP 403 |
| DNS `dbluesc.site` | **Gagal** | HTTP 522, origin tidak merespons |
| DNS `www.dbluesc.site` | **Gagal** | HTTP 522 |
| Rilis APK | **Belum ada** | 0 tag, 0 release |
| Backend `api.dbluesc.site` | **Belum ada** | Tidak ada record DNS |
| Kode lokal | **25 file belum commit** | Tidak akan masuk APK |

### Tiga penyebab utama

1. Record DNS Cloudflare masih **diproxy** dan mengarah ke origin yang tidak bisa
   dijangkau (Cloudflare membalas **522**), bukan ke GitHub Pages.
2. **GitHub Pages belum diaktifkan** (Source belum diset ke GitHub Actions).
3. **Belum ada tag/rilis** sehingga file APK belum tersedia.

---

## 1. Perbaiki DNS di Cloudflare

Buka Cloudflare → zona `dbluesc.site` → **DNS → Records**.

### 1.1 Ganti record A untuk root domain

Hapus atau ubah record A `@` yang ada sekarang, lalu pastikan hasil akhirnya
persis seperti ini. **Proxy harus OFF (awan abu-abu / DNS only).**

| Type | Name | Content | Proxy |
|---|---|---|---|
| A | `@` | `185.199.108.153` | DNS only |
| A | `@` | `185.199.109.153` | DNS only |
| A | `@` | `185.199.110.153` | DNS only |
| A | `@` | `185.199.111.153` | DNS only |

### 1.2 Ganti record `www`

| Type | Name | Content | Proxy |
|---|---|---|---|
| CNAME | `www` | `dapa102.github.io` | DNS only |

### 1.3 Hapus record yang bertabrakan

- Hapus A/CNAME lama untuk `@` dan `www` yang mengarah ke server lain.
- Jika ada **Page Rule** atau **Redirect Rule** untuk domain ini, nonaktifkan dulu.

### 1.4 Verifikasi DNS

Tunggu 1–5 menit, lalu jalankan:

```bash
dig +short dbluesc.site
dig +short www.dbluesc.site
```

Yang diharapkan:

```text
185.199.108.153
185.199.109.153
185.199.110.153
185.199.111.153
dapa102.github.io.
```

Kalau hasilnya masih `104.21.x.x` atau `172.67.x.x`, berarti proxy masih ON.
Matikan proxy-nya.

- [ ] Record A `@` sudah 4 IP GitHub Pages, DNS only
- [ ] Record `www` sudah CNAME ke `dapa102.github.io`, DNS only
- [ ] Record lama yang bertabrakan sudah dihapus
- [ ] `dig +short dbluesc.site` menampilkan 4 IP GitHub Pages

---

## 2. Aktifkan GitHub Pages

1. Buka `https://github.com/Dapa102/kumi/settings/pages`.
2. Bagian **Build and deployment** → **Source** → pilih **GitHub Actions**.
3. Jangan pilih “Deploy from a branch”.

- [ ] Source sudah **GitHub Actions**

> Catatan: langkah ini tidak bisa diotomatisasi. `GITHUB_TOKEN` ditolak GitHub
> dengan HTTP 403 saat workflow mencoba mengaktifkannya.

---

## 3. Deploy landing page

1. Buka `https://github.com/Dapa102/kumi/actions/workflows/pages.yml`.
2. Klik **Run workflow** → **Run workflow**.
3. Tunggu sampai job `build` dan `deploy` hijau.

Workflow akan otomatis memasang custom domain `dbluesc.site` ke Pages
(melalui API) setelah Pages aktif.

- [ ] Workflow `Deploy landing page` selesai hijau tanpa langkah yang di-skip

---

## 4. Verifikasi situs dan HTTPS

```bash
curl -sS -o /dev/null -w "%{http_code}\n" https://dapa102.github.io/kumi/
curl -sS -o /dev/null -w "%{http_code}\n" https://dbluesc.site/
curl -sS -o /dev/null -w "%{http_code}\n" https://www.dbluesc.site/
```

Yang diharapkan: **200** untuk ketiganya. Jika `dbluesc.site` masih 522, kembali
ke langkah 1 (DNS). Jika 404, kembali ke langkah 2–3 (Pages).

Setelah sertifikat terbit (bisa 1–30 menit):

1. Buka **Settings → Pages**.
2. Centang **Enforce HTTPS**.

- [ ] `https://dapa102.github.io/kumi/` → 200
- [ ] `https://dbluesc.site/` → 200
- [ ] `https://www.dbluesc.site/` → 200
- [ ] **Enforce HTTPS** aktif

> Jangan menyalakan proxy Cloudflare sebelum sertifikat GitHub terbit. Kalau
> nanti ingin memakai proxy, ubah **SSL/TLS → Overview** ke **Full (strict)**.
> Mode **Flexible** menyebabkan redirect loop.

---

## 5. Putuskan kode yang belum di-commit

Saat audit ada **25 file** belum di-commit (18 di `lib/`, 2 `android/`,
2 `backend/`, 2 `test/`, `README.md`). Tag rilis akan membangun kode dari
commit terakhir, bukan dari file lokal.

Kalau perubahan itu memang ingin masuk ke APK:

```bash
git add -A
git commit -m "feat: ..."
git push origin main
```

Kalau belum siap dirilis, lewati langkah ini dan lanjut ke rilis.

- [ ] Perubahan lokal sudah diputuskan (commit atau sengaja ditinggal)

---

## 6. Rilis APK

### 6.1 Pastikan 4 secrets sudah ada

Buka `https://github.com/Dapa102/kumi/settings/secrets/actions`.

| Name | Sumber nilai |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | `cat ~/kumi-signing/keystore.b64` |
| `ANDROID_STORE_PASSWORD` | baris `storePassword=` di `~/kumi-signing/credentials.txt` |
| `ANDROID_KEY_ALIAS` | `kumi` |
| `ANDROID_KEY_PASSWORD` | baris `keyPassword=` di `~/kumi-signing/credentials.txt` |

- [ ] Keempat secret terlihat di daftar **Repository secrets**
- [ ] Nama secret persis sama (huruf besar, garis bawah)

### 6.2 Picu rilis

Pilih salah satu:

**Lewat UI**

1. Buka `https://github.com/Dapa102/kumi/actions/workflows/release.yml`.
2. **Run workflow**.
3. Isi `tag` dengan `v1.0.0`.
4. Jalankan.

**Lewat terminal**

```bash
cd /home/dafarafi/pemob/project/kumi
git tag v1.0.0
git push origin v1.0.0
```

- [ ] Workflow `Release APK` selesai hijau

### 6.3 Pastikan APK benar-benar ditandatangani kunci rilis

Buka halaman run → tab **Annotations**. Kalau muncul:

```text
Debug signing — Keystore rilis belum diatur
```

berarti salah satu secret belum terbaca. Perbaiki nama/nilainya, lalu rilis
ulang dengan tag baru (mis. `v1.0.1`). Kalau tidak ada warning itu, signing
sudah memakai keystore rilis.

- [ ] Tidak ada warning `Debug signing`

---

## 7. Verifikasi rilis

```bash
# daftar rilis
curl -s https://api.github.com/repos/Dapa102/kumi/releases/latest \
  | python3 -c "import sys,json;d=json.load(sys.stdin);print(d['tag_name']);[print(a['name'],a['size']) for a in d['assets']]"

# aset harus bisa diunduh
curl -sSI -L https://github.com/Dapa102/kumi/releases/latest/download/kumi.apk | tail -5
```

Yang diharapkan:

- Ada aset `kumi.apk` dan `kumi.apk.sha256`.
- URL `.../releases/latest/download/kumi.apk` mengembalikan **200**.
- Tombol download di `https://dbluesc.site` otomatis menampilkan versi dan ukuran
  terbaru (dibaca dari GitHub API).

- [ ] Aset `kumi.apk` ada
- [ ] `kumi.apk.sha256` ada
- [ ] URL download mengembalikan 200
- [ ] Tombol di landing mengarah ke rilis terbaru

---

## 8. Backend (agar aplikasi bisa login)

APK bisa dipasang tanpa backend, tetapi login akan gagal. `api.dbluesc.site`
saat ini belum punya record DNS.

Pilihan tanpa VPS:

- **Render / Koyeb** (Docker gratis) + **Aiven MySQL** (paket gratis).
- **Railway** (kredit awal, MySQL sebagai plugin).
- **Cloudflare Tunnel** untuk demo sementara dari komputer lokal.

Setelah backend online, set variable repo `API_BASE_URL` ke URL backend, lalu
rilis ulang APK.

- [ ] Backend online dan `https://<backend>/health` sehat
- [ ] `API_BASE_URL` di GitHub Actions Variables sudah diisi
- [ ] APK dirilis ulang dengan URL backend yang benar

---

## 9. Troubleshooting

| Gejala | Penyebab | Solusi |
|---|---|---|
| `dbluesc.site` → 522 | Record proxied ke origin mati | Ganti ke 4 IP GitHub Pages, proxy OFF |
| `dbluesc.site` → 404 | Pages belum aktif / deploy belum jalan | Aktifkan Pages, run ulang workflow |
| `dapa102.github.io/kumi` → 404 | Pages belum aktif | Langkah 2 |
| Sertifikat tidak terbit | Proxy Cloudflare aktif | Set DNS only, tunggu, lalu Enforce HTTPS |
| Redirect loop | SSL/TLS Cloudflare = Flexible | Ubah ke Full (strict) |
| Tombol APK → 404 | Belum ada rilis | Langkah 6 |
| APK tidak bisa login | `API_BASE_URL` salah / backend mati | Langkah 8 |
| Run rilis warning `Debug signing` | Secret tidak terbaca | Periksa nama & nilai 4 secret |

---

## 10. Checklist akhir

- [ ] `dig +short dbluesc.site` → 4 IP GitHub Pages
- [ ] Pages Source = GitHub Actions
- [ ] `Deploy landing page` hijau tanpa skip
- [ ] `https://dbluesc.site` → 200
- [ ] `https://www.dbluesc.site` → 200
- [ ] Enforce HTTPS aktif
- [ ] Perubahan lokal sudah diputuskan
- [ ] `Release APK` hijau tanpa warning `Debug signing`
- [ ] `kumi.apk` + `kumi.apk.sha256` dapat diunduh
- [ ] Backend online dan `API_BASE_URL` benar

Kalau semua tercentang, landing page dan APK sudah bisa dibuka publik.
