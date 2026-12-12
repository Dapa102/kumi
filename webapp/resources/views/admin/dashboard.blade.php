@extends('admin.layout')

@section('title', 'Ringkasan')
@section('heading', 'Ringkasan')
@section('subheading', 'Gambaran singkat aktivitas Kumi')

@section('content')
  @php
    $cards = [
      ['label' => 'Total pengguna', 'value' => $stats['total_users'] ?? 0, 'hint' => ($stats['active_users'] ?? 0).' aktif', 'tone' => 'blue'],
      ['label' => 'Pengguna baru (7 hari)', 'value' => $stats['new_users_7d'] ?? 0, 'hint' => ($stats['active_users_7d'] ?? 0).' aktif 7 hari', 'tone' => 'green'],
      ['label' => 'Total tugas', 'value' => $stats['total_tasks'] ?? 0, 'hint' => ($stats['pending_tasks'] ?? 0).' belum selesai', 'tone' => 'amber'],
      ['label' => 'Tingkat penyelesaian', 'value' => number_format((float) ($stats['completion_rate'] ?? 0) * 100, 1).'%', 'hint' => ($stats['completed_tasks'] ?? 0).' tugas selesai', 'tone' => 'violet'],
    ];
  @endphp

  <div class="stat-grid">
    @foreach ($cards as $card)
      <article class="stat-card stat-{{ $card['tone'] }}">
        <span class="stat-label">{{ $card['label'] }}</span>
        <strong class="stat-value">{{ $card['value'] }}</strong>
        <span class="stat-hint">{{ $card['hint'] }}</span>
      </article>
    @endforeach
  </div>

  <div class="mini-stats">
    <div><strong>{{ $stats['completed_today'] ?? 0 }}</strong><span>selesai hari ini</span></div>
    <div><strong>{{ $stats['admin_users'] ?? 0 }}</strong><span>akun admin</span></div>
    <div><strong>{{ $stats['total_achievements'] ?? 0 }}</strong><span>badge</span></div>
    <div><strong>{{ $stats['total_dialogs'] ?? 0 }}</strong><span>dialog</span></div>
  </div>

  <div class="panel-grid">
    <section class="panel">
      <div class="panel-head">
        <h2>Pengguna terbaru</h2>
        <a href="{{ route('admin.users.index') }}" class="link">Lihat semua</a>
      </div>
      @if (empty($recentUsers))
        <p class="empty">Belum ada pengguna.</p>
      @else
        <div class="table-wrap">
          <table>
            <thead><tr><th>Nama</th><th>Email</th><th>Peran</th><th>Bergabung</th></tr></thead>
            <tbody>
              @foreach ($recentUsers as $user)
                <tr>
                  <td><a class="link" href="{{ route('admin.users.show', $user['id']) }}">{{ $user['name'] }}</a></td>
                  <td class="muted">{{ $user['email'] }}</td>
                  <td><span class="badge badge-{{ $user['role'] === 'admin' ? 'admin' : 'user' }}">{{ $user['role'] }}</span></td>
                  <td class="muted">{{ \Illuminate\Support\Carbon::parse($user['created_at'])->translatedFormat('d M Y') }}</td>
                </tr>
              @endforeach
            </tbody>
          </table>
        </div>
      @endif
    </section>

    <section class="panel">
      <div class="panel-head">
        <h2>Tugas terbaru</h2>
        <a href="{{ route('admin.tasks.index') }}" class="link">Lihat semua</a>
      </div>
      @if (empty($recentTasks))
        <p class="empty">Belum ada tugas.</p>
      @else
        <ul class="task-feed">
          @foreach ($recentTasks as $task)
            <li>
              <span class="dot {{ $task['is_completed'] ? 'dot-done' : 'dot-pending' }}"></span>
              <div>
                <strong>{{ $task['title'] }}</strong>
                <small>{{ $task['user_email'] }} · {{ \Illuminate\Support\Carbon::parse($task['due_time'])->translatedFormat('d M Y H:i') }}</small>
              </div>
            </li>
          @endforeach
        </ul>
      @endif
    </section>
  </div>
@endsection
