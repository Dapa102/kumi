@extends('admin.layout')

@section('title', 'Detail Pengguna')
@section('heading', $user['name'])
@section('subheading', $user['email'])

@section('content')
  @php($isSelf = (int) session('admin_user.id') === (int) $user['id'])

  <a href="{{ route('admin.users.index') }}" class="back-link">
    @include('admin.partials.icon', ['name' => 'arrow-left']) Kembali ke daftar pengguna
  </a>

  <div class="detail-grid">
    <section class="panel">
      <div class="panel-head"><h2>Profil</h2></div>
      <dl class="detail-list">
        <div><dt>Nama</dt><dd>{{ $user['name'] }}</dd></div>
        <div><dt>Email</dt><dd>{{ $user['email'] }}</dd></div>
        <div><dt>Peran</dt><dd><span class="badge badge-{{ $user['role'] === 'admin' ? 'admin' : 'user' }}">{{ $user['role'] }}</span></dd></div>
        <div><dt>Status</dt><dd><span class="badge badge-{{ $user['is_active'] ? 'active' : 'inactive' }}">{{ $user['is_active'] ? 'Aktif' : 'Nonaktif' }}</span></dd></div>
        <div><dt>Streak saat ini</dt><dd>{{ $user['current_streak'] }} hari</dd></div>
        <div><dt>Tugas selesai</dt><dd>{{ $user['completed_tasks'] ?? 0 }} dari {{ $user['total_tasks'] ?? 0 }}</dd></div>
        <div><dt>Bergabung</dt><dd>{{ \Illuminate\Support\Carbon::parse($user['created_at'])->translatedFormat('d M Y H:i') }}</dd></div>
        <div><dt>Login terakhir</dt><dd>{{ $user['last_login_at'] ? \Illuminate\Support\Carbon::parse($user['last_login_at'])->translatedFormat('d M Y H:i') : 'Belum pernah' }}</dd></div>
      </dl>
    </section>

    <section class="panel">
      <div class="panel-head"><h2>Atur akses</h2></div>
      @if ($isSelf)
        <p class="notice">Kamu tidak dapat mengubah peran atau menonaktifkan akun sendiri. Minta admin lain bila perlu.</p>
      @endif

      <form method="POST" action="{{ route('admin.users.update', $user['id']) }}" class="stack-form">
        @csrf
        @method('PATCH')

        <div class="field">
          <label for="role">Peran</label>
          <select id="role" name="role" @disabled($isSelf)>
            <option value="user" @selected($user['role'] === 'user')>Pengguna</option>
            <option value="admin" @selected($user['role'] === 'admin')>Admin</option>
          </select>
          <small>Admin dapat mengakses konsol ini.</small>
        </div>

        <div class="field">
          <label for="is_active">Status akun</label>
          <select id="is_active" name="is_active" @disabled($isSelf)>
            <option value="1" @selected($user['is_active'])>Aktif</option>
            <option value="0" @selected(! $user['is_active'])>Nonaktif</option>
          </select>
          <small>Akun nonaktif tidak dapat masuk dan token lamanya langsung ditolak.</small>
        </div>

        <button type="submit" class="btn btn-primary" @disabled($isSelf)>Simpan perubahan</button>
      </form>
    </section>
  </div>

  <section class="panel">
    <div class="panel-head"><h2>Tugas terbaru</h2></div>
    @if (empty($user['recent_tasks']))
      <p class="empty">Pengguna ini belum memiliki tugas.</p>
    @else
      <div class="table-wrap">
        <table>
          <thead><tr><th>Judul</th><th>Jatuh tempo</th><th>Status</th></tr></thead>
          <tbody>
            @foreach ($user['recent_tasks'] as $task)
              <tr>
                <td>{{ $task['title'] }}</td>
                <td class="muted">{{ \Illuminate\Support\Carbon::parse($task['due_time'])->translatedFormat('d M Y H:i') }}</td>
                <td>
                  <span class="badge badge-{{ $task['is_completed'] ? 'done' : 'pending' }}">
                    {{ $task['is_completed'] ? 'Selesai' : 'Terbuka' }}
                  </span>
                </td>
              </tr>
            @endforeach
          </tbody>
        </table>
      </div>
    @endif
  </section>
@endsection
