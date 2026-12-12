<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Kumi — Daily companion untuk tugas dan jadwal</title>
  <meta name="description" content="Kumi membantu mahasiswa dan pekerja muda mengelola tugas, jadwal, dan progres harian dalam satu aplikasi Android yang ringan. Unduh APK gratis.">
  <meta name="theme-color" content="#C4754F">
  <link rel="canonical" href="https://dbluesc.site/">
  <link rel="icon" type="image/svg+xml" href="{{ asset('assets/kumi-mark.svg') }}">
  <link rel="stylesheet" href="{{ asset('css/landing.css') }}">

  <meta property="og:type" content="website">
  <meta property="og:site_name" content="Kumi">
  <meta property="og:title" content="Kumi — Tugas dan jadwal, rapi dalam satu tempat">
  <meta property="og:description" content="Daily companion untuk mahasiswa dan pekerja muda. Kelola tugas, pantau progres, jaga ritme harian. Unduh APK Android gratis.">
  <meta property="og:url" content="https://dbluesc.site/">
  <meta name="twitter:card" content="summary">
  <meta name="twitter:title" content="Kumi — Tugas dan jadwal, rapi dalam satu tempat">
  <meta name="twitter:description" content="Daily companion untuk mahasiswa dan pekerja muda. Unduh APK Android gratis.">

  <script type="application/ld+json">
  {
    "@@context": "https://schema.org",
    "@type": "SoftwareApplication",
    "name": "Kumi",
    "applicationCategory": "ProductivityApplication",
    "operatingSystem": "Android",
    "description": "Daily companion untuk mahasiswa dan pekerja muda: kelola tugas, jadwal, dan progres harian.",
    "offers": { "@type": "Offer", "price": "0", "priceCurrency": "IDR" },
    "url": "https://dbluesc.site/"
  }
  </script>
</head>
<body>
  <a class="skip-link" href="#main">Lewati ke konten</a>

  <header class="site-header">
    <div class="container header-inner">
      <a class="brand" href="#top" aria-label="Kumi, kembali ke atas">
        <img src="{{ asset('assets/kumi-mark.svg') }}" width="40" height="40" alt="">
        <span>Kumi</span>
      </a>
      <nav class="nav" aria-label="Navigasi utama">
        <a href="#fitur">Fitur</a>
        <a href="#install">Cara install</a>
        <a href="#faq">FAQ</a>
        <a class="nav-cta" id="download-btn-nav" href="https://github.com/Dapa102/kumi/releases/latest" rel="noopener">Unduh APK</a>
      </nav>
    </div>
  </header>

  <main id="main">
    <section class="hero" id="top">
      <div class="container hero-grid">
        <div class="hero-copy">
          <p class="eyebrow">
            <span class="dot" aria-hidden="true"></span>
            Aplikasi Android · <span data-release-version>v1.0.0</span>
          </p>
          <h1>Tugas dan jadwal,<br>rapi dalam satu tempat.</h1>
          <p class="lede">
            Kumi adalah <em>daily companion</em> untuk mahasiswa dan pekerja muda.
            Catat tugas, atur prioritas, dan lihat progres harian tanpa ribet —
            supaya kamu bisa fokus ke hal yang benar-benar penting.
          </p>

          <div class="cta-row">
            <a class="btn btn-primary" id="download-btn"
               href="https://github.com/Dapa102/kumi/releases/latest"
               rel="noopener">
              <svg viewBox="0 0 24 24" width="22" height="22" aria-hidden="true" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <path d="M12 3v12"/><path d="m7 10 5 5 5-5"/><path d="M5 21h14"/>
              </svg>
              <span class="btn-label">Unduh APK</span>
            </a>
            <a class="btn btn-ghost" href="#fitur">Lihat fitur</a>
          </div>

          <p class="micro" id="download-meta" aria-live="polite">
            Gratis · Android 8+ · <span data-file-size>APK</span>
          </p>
          <p class="micro muted">
            Butuh bantuan? <a href="#install">Lihat cara install</a>.
          </p>
        </div>

        <div class="hero-visual">
          <div class="phone" role="img" aria-label="Pratinjau aplikasi Kumi menampilkan daftar tugas dan progres harian">
            <div class="phone-notch" aria-hidden="true"></div>
            <div class="phone-screen">
              <div class="app-head">
                <div>
                  <p class="app-hello">Halo, Rara</p>
                  <p class="app-date">Senin, 9 Desember</p>
                </div>
                <span class="app-avatar" aria-hidden="true">R</span>
              </div>

              <div class="app-summary">
                <div class="ring" aria-hidden="true"><span>72%</span></div>
                <div class="app-summary-text">
                  <strong>Progres hari ini</strong>
                  <span>8 dari 11 tugas selesai</span>
                </div>
              </div>

              <p class="app-section">Tugas berikutnya</p>
              <ul class="task-list">
                <li class="is-done"><span class="tick" aria-hidden="true"></span>Review bab 4</li>
                <li class="is-done"><span class="tick" aria-hidden="true"></span>Kirim laporan mingguan</li>
                <li><span class="tick" aria-hidden="true"></span>Olahraga 20 menit</li>
                <li><span class="tick" aria-hidden="true"></span>Baca 10 halaman</li>
              </ul>

              <div class="app-fab" aria-hidden="true">+</div>
            </div>
          </div>
          <div class="hero-glow" aria-hidden="true"></div>
        </div>
      </div>
    </section>

    <section class="section" id="fitur">
      <div class="container">
        <div class="section-head">
          <p class="kicker">Fitur</p>
          <h2>Yang membuat hari lebih tenang</h2>
          <p class="section-lede">Semua yang kamu butuhkan untuk tetap di atas jadwal, tanpa fitur yang bikin bingung.</p>
        </div>

        <div class="feature-grid">
          <article class="feature-card">
            <span class="feature-icon" aria-hidden="true">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M9 11l3 3L22 4"/><path d="M21 12v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11"/></svg>
            </span>
            <h3>Kelola tugas</h3>
            <p>Tambah, ubah, tandai selesai, dan kelompokkan tugas kuliah maupun kerja dalam satu daftar.</p>
          </article>

          <article class="feature-card">
            <span class="feature-icon" aria-hidden="true">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M18 8a6 6 0 0 0-12 0c0 7-3 9-3 9h18s-3-2-3-9"/><path d="M13.7 21a2 2 0 0 1-3.4 0"/></svg>
            </span>
            <h3>Pengingat otomatis</h3>
            <p>Notifikasi jadwal membantu kamu tidak melewatkan tenggat, bahkan saat hari sedang padat.</p>
          </article>

          <article class="feature-card">
            <span class="feature-icon" aria-hidden="true">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M3 3v18h18"/><path d="M7 15l4-4 3 3 5-6"/></svg>
            </span>
            <h3>Progres harian</h3>
            <p>Lihat capaian hari ini secara sekilas, lalu putuskan langkah berikutnya dengan lebih tenang.</p>
          </article>

          <article class="feature-card">
            <span class="feature-icon" aria-hidden="true">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="9" r="5"/><path d="M8.5 13.5 7 22l5-3 5 3-1.5-8.5"/></svg>
            </span>
            <h3>Badge &amp; motivasi</h3>
            <p>Kumpulkan pencapaian saat konsisten. Dorongan kecil yang membuat kebiasaan bertahan.</p>
          </article>

          <article class="feature-card">
            <span class="feature-icon" aria-hidden="true">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/><path d="m9 12 2 2 4-4"/></svg>
            </span>
            <h3>Akun yang aman</h3>
            <p>Masuk dengan email dan password, atau Google. Sesi disimpan aman di perangkatmu.</p>
          </article>

          <article class="feature-card">
            <span class="feature-icon" aria-hidden="true">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M13 2 4.5 13.5H11l-1 8.5L19.5 10H13z"/></svg>
            </span>
            <h3>Ringan &amp; cepat</h3>
            <p>Dibangun dengan Flutter, Kumi tetap responsif meski daftar tugasmu panjang.</p>
          </article>
        </div>
      </div>
    </section>

    <section class="section section-alt" id="install">
      <div class="container">
        <div class="section-head">
          <p class="kicker">Cara install</p>
          <h2>Tiga langkah, langsung jalan</h2>
          <p class="section-lede">Kumi dibagikan sebagai file APK. Kamu tidak perlu akun Play Store untuk memasangnya.</p>
        </div>

        <ol class="steps">
          <li>
            <span class="step-num">1</span>
            <div>
              <h3>Unduh APK</h3>
              <p>Tekan tombol <strong>Unduh APK</strong>. File akan tersimpan di folder <em>Download</em> perangkat.</p>
            </div>
          </li>
          <li>
            <span class="step-num">2</span>
            <div>
              <h3>Izinkan instalasi</h3>
              <p>Jika muncul peringatan, pilih <strong>Setelan</strong> lalu aktifkan <strong>Izinkan dari sumber ini</strong> untuk aplikasi browser atau pengelola file yang kamu pakai.</p>
            </div>
          </li>
          <li>
            <span class="step-num">3</span>
            <div>
              <h3>Buka &amp; masuk</h3>
              <p>Buka file APK, tunggu proses pasang selesai, lalu masuk dengan akun Kumi kamu.</p>
            </div>
          </li>
        </ol>

        <div class="notice">
          <strong>Catatan keamanan.</strong>
          APK ini dibagikan di luar Play Store dan tidak melewati peninjauan toko aplikasi.
          Hanya pasang file yang kamu unduh dari halaman ini atau dari
          <a href="https://github.com/Dapa102/kumi/releases/latest" rel="noopener">GitHub Releases resmi</a>.
          Jangan pernah memasang APK dari sumber tidak dikenal.
        </div>
      </div>
    </section>

    <section class="section" id="faq">
      <div class="container narrow">
        <div class="section-head">
          <p class="kicker">FAQ</p>
          <h2>Pertanyaan yang sering muncul</h2>
        </div>

        <div class="faq">
          <details>
            <summary>Apakah Kumi gratis?</summary>
            <p>Ya. Tidak ada biaya, langganan, atau iklan di dalam aplikasi.</p>
          </details>
          <details>
            <summary>Kenapa tidak ada di Play Store?</summary>
            <p>Saat ini Kumi dibagikan langsung sebagai APK agar bisa dicoba lebih cepat. Distribusi lewat Play Store dapat ditambahkan nanti tanpa mengubah cara kamu memakai aplikasi.</p>
          </details>
          <details>
            <summary>Apakah tersedia untuk iPhone?</summary>
            <p>Belum. Versi saat ini khusus Android. Dukungan iOS memerlukan proses rilis tersendiri.</p>
          </details>
          <details>
            <summary>Bagaimana cara memperbarui aplikasi?</summary>
            <p>Unduh APK terbaru dari halaman ini, lalu pasang di atas versi lama. Data akunmu tetap tersimpan di server dan tidak terhapus saat pembaruan.</p>
          </details>
          <details>
            <summary>Apakah data saya aman?</summary>
            <p>Kata sandi tidak disimpan di perangkat. Sesi login disimpan menggunakan penyimpanan aman bawaan Android, dan komunikasi aplikasi dengan server menggunakan HTTPS.</p>
          </details>
        </div>
      </div>
    </section>

    <section class="section download-band">
      <div class="container download-inner">
        <div>
          <h2>Siap membuat hari lebih rapi?</h2>
          <p class="section-lede">Unduh Kumi dan mulai dari satu tugas kecil hari ini.</p>
        </div>
        <div class="download-actions">
          <a class="btn btn-primary btn-lg" id="download-btn-bottom"
             href="https://github.com/Dapa102/kumi/releases/latest"
             rel="noopener">
            <svg viewBox="0 0 24 24" width="22" height="22" aria-hidden="true" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
              <path d="M12 3v12"/><path d="m7 10 5 5 5-5"/><path d="M5 21h14"/>
            </svg>
            <span class="btn-label">Unduh APK</span>
          </a>
          <a class="btn btn-ghost" id="checksum-link" href="https://github.com/Dapa102/kumi/releases/latest" rel="noopener" hidden>
            Lihat checksum SHA-256
          </a>
        </div>
      </div>
    </section>
  </main>

  <footer class="site-footer">
    <div class="container footer-inner">
      <div class="footer-brand">
        <img src="{{ asset('assets/kumi-mark.svg') }}" width="32" height="32" alt="">
        <span>Kumi</span>
      </div>
      <p class="footer-note">Dibuat untuk mahasiswa dan pekerja muda. © <span id="year">2026</span> Kumi.</p>
      <nav class="footer-nav" aria-label="Tautan footer">
        <a href="https://github.com/Dapa102/kumi" rel="noopener">GitHub</a>
        <a href="https://github.com/Dapa102/kumi/releases" rel="noopener">Rilis</a>
        <a href="https://github.com/Dapa102/kumi/issues" rel="noopener">Laporkan masalah</a>
      </nav>
    </div>
  </footer>

  <script>
    (function () {
      var REPO = 'Dapa102/kumi';
      var releasesPage = 'https://github.com/' + REPO + '/releases';
      var latestApi = 'https://api.github.com/repos/' + REPO + '/releases/latest';

      var buttons = [
        document.getElementById('download-btn'),
        document.getElementById('download-btn-bottom'),
        document.getElementById('download-btn-nav')
      ].filter(Boolean);

      var versionEls = document.querySelectorAll('[data-release-version]');
      var sizeEls = document.querySelectorAll('[data-file-size]');
      var checksumLink = document.getElementById('checksum-link');
      var yearEl = document.getElementById('year');
      var metaEl = document.getElementById('download-meta');

      if (yearEl) yearEl.textContent = new Date().getFullYear();

      function setButtons(href) {
        buttons.forEach(function (b) { b.href = href; });
      }

      function setText(nodes, value) {
        nodes.forEach(function (n) { n.textContent = value; });
      }

      function formatSize(bytes) {
        if (!bytes || bytes <= 0) return 'APK';
        var mb = bytes / (1024 * 1024);
        return mb.toFixed(1).replace('.', ',') + ' MB';
      }

      setButtons(releasesPage);

      fetch(latestApi, { headers: { Accept: 'application/vnd.github+json' } })
        .then(function (res) {
          if (!res.ok) throw new Error('HTTP ' + res.status);
          return res.json();
        })
        .then(function (release) {
          var assets = release.assets || [];
          var apk = assets.filter(function (a) { return /\.apk$/i.test(a.name); })[0];
          var digest = assets.filter(function (a) { return /\.sha256$/i.test(a.name); })[0];

          if (release.tag_name) setText(versionEls, release.tag_name);
          if (apk) setText(sizeEls, formatSize(apk.size));

          if (!apk) return;

          setButtons(apk.browser_download_url);
          buttons.forEach(function (b) { b.setAttribute('download', ''); });

          if (digest && checksumLink) {
            checksumLink.href = digest.browser_download_url;
            checksumLink.hidden = false;
          }
        })
        .catch(function () {
          // Rilis belum tersedia atau API tidak dapat diakses.
          if (metaEl) {
            metaEl.innerHTML = 'Gratis · Android 8+ · <a href="' + releasesPage + '" rel="noopener">Lihat semua rilis</a>';
          }
        });
    })();
  </script>
</body>
</html>
