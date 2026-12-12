<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <meta name="robots" content="noindex, nofollow">
  <title>@yield('title', 'Konsol Admin') · Kumi</title>
  <link rel="icon" type="image/svg+xml" href="{{ asset('assets/kumi-mark.svg') }}">
  <link rel="stylesheet" href="{{ asset('css/admin.css') }}">
</head>
<body class="admin-body">
@php
  $admin = session('admin_user', []);
  $route = request()->route()?->getName() ?? '';
  $nav = [
    ['route' => 'admin.dashboard', 'active' => 'admin.dashboard', 'label' => 'Ringkasan', 'icon' => 'grid'],
    ['route' => 'admin.users.index', 'active' => 'admin.users.*', 'label' => 'Pengguna', 'icon' => 'users'],
    ['route' => 'admin.tasks.index', 'active' => 'admin.tasks.*', 'label' => 'Tugas', 'icon' => 'check'],
    ['route' => 'admin.achievements.index', 'active' => 'admin.achievements.*', 'label' => 'Badge', 'icon' => 'award'],
    ['route' => 'admin.dialogs.index', 'active' => 'admin.dialogs.*', 'label' => 'Dialog', 'icon' => 'chat'],
  ];
@endphp

<aside class="sidebar" id="sidebar">
  <a class="brand" href="{{ route('admin.dashboard') }}">
    <img src="{{ asset('assets/kumi-mark.svg') }}" width="34" height="34" alt="">
    <span>
      <strong>Kumi</strong>
      <small>Konsol Admin</small>
    </span>
  </a>

  <nav class="side-nav" aria-label="Navigasi admin">
    @foreach ($nav as $item)
      <a href="{{ route($item['route']) }}"
         class="side-link {{ request()->routeIs($item['active']) ? 'is-active' : '' }}">
        @include('admin.partials.icon', ['name' => $item['icon']])
        <span>{{ $item['label'] }}</span>
      </a>
    @endforeach
  </nav>

  <div class="sidebar-foot">
    <a href="{{ route('landing') }}" class="side-link" target="_blank" rel="noopener">
      @include('admin.partials.icon', ['name' => 'external'])
      <span>Lihat situs</span>
    </a>
    <form method="POST" action="{{ route('admin.logout') }}">
      @csrf
      <button type="submit" class="side-link side-button">
        @include('admin.partials.icon', ['name' => 'logout'])
        <span>Keluar</span>
      </button>
    </form>
  </div>
</aside>

<div class="admin-main">
  <header class="topbar">
    <button type="button" class="menu-toggle" id="menu-toggle" aria-label="Buka menu" aria-controls="sidebar" aria-expanded="false">
      @include('admin.partials.icon', ['name' => 'menu'])
    </button>
    <div class="page-title">
      <h1>@yield('heading', 'Ringkasan')</h1>
      @hasSection('subheading')
        <p>@yield('subheading')</p>
      @endif
    </div>
    <div class="admin-identity">
      <span class="avatar" aria-hidden="true">{{ strtoupper(mb_substr($admin['name'] ?? 'A', 0, 1)) }}</span>
      <span class="identity-text">
        <strong>{{ $admin['name'] ?? 'Admin' }}</strong>
        <small>{{ $admin['email'] ?? '' }}</small>
      </span>
    </div>
  </header>

  <main class="content">
    @if (session('status'))
      <div class="alert alert-success" role="status">{{ session('status') }}</div>
    @endif

    @if ($errors->any())
      <div class="alert alert-error" role="alert">
        <strong>Periksa kembali isian berikut:</strong>
        <ul>
          @foreach ($errors->all() as $error)
            <li>{{ $error }}</li>
          @endforeach
        </ul>
      </div>
    @endif

    @yield('content')
  </main>

  <footer class="admin-footer">
    <span>Kumi Admin · data dari API FastAPI</span>
    <span>{{ now()->translatedFormat('d M Y H:i') }} WIB</span>
  </footer>
</div>

<div class="sidebar-backdrop" id="sidebar-backdrop" hidden></div>

<script>
  (function () {
    var toggle = document.getElementById('menu-toggle');
    var sidebar = document.getElementById('sidebar');
    var backdrop = document.getElementById('sidebar-backdrop');

    function setOpen(open) {
      sidebar.classList.toggle('is-open', open);
      backdrop.hidden = !open;
      toggle.setAttribute('aria-expanded', String(open));
      document.body.classList.toggle('nav-open', open);
    }

    toggle.addEventListener('click', function () {
      setOpen(!sidebar.classList.contains('is-open'));
    });
    backdrop.addEventListener('click', function () { setOpen(false); });
  })();
</script>
</body>
</html>
