@extends('admin.layout')

@section('title', 'Badge')
@section('heading', 'Badge')
@section('subheading', 'Pencapaian yang dapat diraih pengguna')

@section('content')
  <div class="toolbar">
    <span class="muted">{{ count($achievements) }} badge terdaftar</span>
    <a href="{{ route('admin.achievements.create') }}" class="btn btn-primary">
      @include('admin.partials.icon', ['name' => 'plus']) Tambah badge
    </a>
  </div>

  <section class="panel">
    @if (empty($achievements))
      <p class="empty">Belum ada badge. Tambahkan pencapaian pertama.</p>
    @else
      <div class="table-wrap">
        <table>
          <thead>
            <tr>
              <th>Kode</th>
              <th>Nama</th>
              <th>Kriteria</th>
              <th>Ikon</th>
              <th>Dibuat</th>
              <th class="actions-col">Aksi</th>
            </tr>
          </thead>
          <tbody>
            @foreach ($achievements as $achievement)
              <tr>
                <td><code>{{ $achievement['code'] }}</code></td>
                <td>
                  <strong>{{ $achievement['name'] }}</strong>
                  <small class="muted block">{{ $achievement['description'] }}</small>
                </td>
                <td class="muted">
                  {{ $achievement['criteria_type'] === 'streak' ? 'Streak' : 'Total selesai' }}
                  · {{ $achievement['criteria_value'] }}
                </td>
                <td class="muted">{{ $achievement['icon'] }}</td>
                <td class="muted">{{ \Illuminate\Support\Carbon::parse($achievement['created_at'])->translatedFormat('d M Y') }}</td>
                <td class="actions-col">
                  <div class="row-actions">
                    <a class="btn btn-sm btn-ghost" href="{{ route('admin.achievements.edit', $achievement['id']) }}">Ubah</a>
                    <form method="POST" action="{{ route('admin.achievements.destroy', $achievement['id']) }}"
                          onsubmit="return confirm('Hapus badge {{ $achievement['name'] }}?');">
                      @csrf
                      @method('DELETE')
                      <button type="submit" class="btn btn-sm btn-danger">Hapus</button>
                    </form>
                  </div>
                </td>
              </tr>
            @endforeach
          </tbody>
        </table>
      </div>
    @endif
  </section>
@endsection
