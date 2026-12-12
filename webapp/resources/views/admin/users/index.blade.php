@extends('admin.layout')

@section('title', 'Pengguna')
@section('heading', 'Pengguna')
@section('subheading', 'Cari, tinjau, dan atur akses akun')

@section('content')
  <form method="GET" action="{{ route('admin.users.index') }}" class="filter-bar">
    <div class="field field-grow">
      <label for="q">Cari nama atau email</label>
      <input id="q" type="search" name="q" value="{{ $filters['q'] }}" placeholder="mis. rani@example.com">
    </div>
    <div class="field">
      <label for="role">Peran</label>
      <select id="role" name="role">
        <option value="">Semua</option>
        <option value="user" @selected($filters['role'] === 'user')>Pengguna</option>
        <option value="admin" @selected($filters['role'] === 'admin')>Admin</option>
      </select>
    </div>
    <div class="field">
      <label for="active">Status</label>
      <select id="active" name="active">
        <option value="">Semua</option>
        <option value="1" @selected($filters['active'] === '1')>Aktif</option>
        <option value="0" @selected($filters['active'] === '0')>Nonaktif</option>
      </select>
    </div>
    <div class="filter-actions">
      <button type="submit" class="btn btn-primary">
        @include('admin.partials.icon', ['name' => 'search']) Terapkan
      </button>
      <a href="{{ route('admin.users.index') }}" class="btn btn-ghost">Reset</a>
    </div>
  </form>

  <section class="panel">
    @if (empty($users))
      <p class="empty">Tidak ada pengguna yang cocok dengan filter.</p>
    @else
      <div class="table-wrap">
        <table>
          <thead>
            <tr>
              <th>Nama</th>
              <th>Email</th>
              <th>Peran</th>
              <th>Status</th>
              <th class="num">Tugas</th>
              <th>Login terakhir</th>
              <th class="actions-col">Aksi</th>
            </tr>
          </thead>
          <tbody>
            @foreach ($users as $user)
              <tr>
                <td>
                  <a class="link" href="{{ route('admin.users.show', $user['id']) }}">{{ $user['name'] }}</a>
                  @if (! empty($user['current_streak']))
                    <span class="muted"> · {{ $user['current_streak'] }} hari beruntun</span>
                  @endif
                </td>
                <td class="muted">{{ $user['email'] }}</td>
                <td><span class="badge badge-{{ $user['role'] === 'admin' ? 'admin' : 'user' }}">{{ $user['role'] }}</span></td>
                <td>
                  <span class="badge badge-{{ $user['is_active'] ? 'active' : 'inactive' }}">
                    {{ $user['is_active'] ? 'Aktif' : 'Nonaktif' }}
                  </span>
                </td>
                <td class="num">{{ $user['completed_tasks'] ?? 0 }}/{{ $user['total_tasks'] ?? 0 }}</td>
                <td class="muted">
                  {{ $user['last_login_at'] ? \Illuminate\Support\Carbon::parse($user['last_login_at'])->translatedFormat('d M Y H:i') : 'Belum pernah' }}
                </td>
                <td class="actions-col">
                  <a class="btn btn-sm btn-ghost" href="{{ route('admin.users.show', $user['id']) }}">Detail</a>
                </td>
              </tr>
            @endforeach
          </tbody>
        </table>
      </div>
    @endif
  </section>

  @include('admin.partials.pagination', ['pagination' => $pagination])
@endsection
