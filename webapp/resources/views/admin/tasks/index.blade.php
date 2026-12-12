@extends('admin.layout')

@section('title', 'Tugas')
@section('heading', 'Tugas')
@section('subheading', 'Semua tugas yang dibuat pengguna aplikasi')

@section('content')
  <form method="GET" action="{{ route('admin.tasks.index') }}" class="filter-bar">
    <div class="field field-grow">
      <label for="q">Cari judul atau pengguna</label>
      <input id="q" type="search" name="q" value="{{ $filters['q'] }}" placeholder="mis. olahraga">
    </div>
    <div class="field">
      <label for="status">Status</label>
      <select id="status" name="status">
        <option value="all" @selected($filters['status'] === 'all')>Semua</option>
        <option value="pending" @selected($filters['status'] === 'pending')>Terbuka</option>
        <option value="completed" @selected($filters['status'] === 'completed')>Selesai</option>
      </select>
    </div>
    <div class="filter-actions">
      <button type="submit" class="btn btn-primary">
        @include('admin.partials.icon', ['name' => 'search']) Terapkan
      </button>
      <a href="{{ route('admin.tasks.index') }}" class="btn btn-ghost">Reset</a>
    </div>
  </form>

  <section class="panel">
    @if (empty($tasks))
      <p class="empty">Tidak ada tugas yang cocok dengan filter.</p>
    @else
      <div class="table-wrap">
        <table>
          <thead>
            <tr>
              <th>Judul</th>
              <th>Pengguna</th>
              <th>Jatuh tempo</th>
              <th>Status</th>
              <th class="actions-col">Aksi</th>
            </tr>
          </thead>
          <tbody>
            @foreach ($tasks as $task)
              <tr>
                <td>
                  <strong>{{ $task['title'] }}</strong>
                  @if (! empty($task['description']))
                    <small class="muted block">{{ \Illuminate\Support\Str::limit($task['description'], 90) }}</small>
                  @endif
                </td>
                <td>
                  <a class="link" href="{{ route('admin.users.show', $task['user_id']) }}">{{ $task['user_name'] }}</a>
                  <small class="muted block">{{ $task['user_email'] }}</small>
                </td>
                <td class="muted">{{ \Illuminate\Support\Carbon::parse($task['due_time'])->translatedFormat('d M Y H:i') }}</td>
                <td>
                  <span class="badge badge-{{ $task['is_completed'] ? 'done' : 'pending' }}">
                    {{ $task['is_completed'] ? 'Selesai' : 'Terbuka' }}
                  </span>
                </td>
                <td class="actions-col">
                  <form method="POST" action="{{ route('admin.tasks.destroy', $task['id']) }}"
                        onsubmit="return confirm('Hapus tugas ini? Tindakan tidak dapat dibatalkan.');">
                    @csrf
                    @method('DELETE')
                    <button type="submit" class="btn btn-sm btn-danger">
                      @include('admin.partials.icon', ['name' => 'trash']) Hapus
                    </button>
                  </form>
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
