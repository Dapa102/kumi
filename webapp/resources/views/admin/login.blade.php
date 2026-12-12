<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <meta name="robots" content="noindex, nofollow">
  <title>Masuk Admin · Kumi</title>
  <link rel="icon" type="image/svg+xml" href="{{ asset('assets/kumi-mark.svg') }}">
  <link rel="stylesheet" href="{{ asset('css/admin.css') }}">
</head>
<body class="auth-body">
  <div class="auth-shell">
    <section class="auth-hero">
      <img src="{{ asset('assets/kumi-mark.svg') }}" width="52" height="52" alt="">
      <h1>Konsol Admin Kumi</h1>
      <p>Kelola pengguna, tugas, badge, dan dialog pendamping agar pengalaman Kumi tetap rapi dan hangat.</p>
      <ul class="auth-points">
        <li>Kelola akun dan status aktif pengguna.</li>
        <li>Pantau tugas yang dibuat di aplikasi.</li>
        <li>Atur badge dan dialog harian.</li>
      </ul>
      <a class="auth-back" href="{{ route('landing') }}">&larr; Kembali ke situs</a>
    </section>

    <section class="auth-card" aria-labelledby="login-heading">
      <h2 id="login-heading">Masuk</h2>
      <p class="auth-sub">Gunakan akun admin yang sudah dikonfigurasi di server API.</p>

      @if (session('status'))
        <div class="alert alert-success" role="status">{{ session('status') }}</div>
      @endif

      @if ($errors->any())
        <div class="alert alert-error" role="alert">
          @foreach ($errors->all() as $error)
            <p>{{ $error }}</p>
          @endforeach
        </div>
      @endif

      <form method="POST" action="{{ route('admin.login.store') }}" class="auth-form">
        @csrf
        <label for="email">Email</label>
        <input id="email" name="email" type="email" value="{{ old('email') }}"
               autocomplete="username" required autofocus
               @error('email') aria-invalid="true" @enderror>

        <label for="password">Kata sandi</label>
        <input id="password" name="password" type="password"
               autocomplete="current-password" required
               @error('password') aria-invalid="true" @enderror>

        <button type="submit" class="btn btn-primary btn-block">Masuk ke konsol</button>
      </form>

      <p class="auth-note">Sesi disimpan di server. Jangan bagikan akses admin ke orang lain.</p>
    </section>
  </div>
</body>
</html>
