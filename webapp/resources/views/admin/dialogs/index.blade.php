@extends('admin.layout')

@section('title', 'Dialog')
@section('heading', 'Dialog Kumi')
@section('subheading', 'Kalimat pendamping yang muncul sesuai konteks')

@section('content')
  @php
    $labels = [
      'morning' => 'Pagi',
      'afternoon' => 'Siang',
      'night' => 'Malam',
      'task_done' => 'Tugas selesai',
      'idle' => 'Saat lengang',
    ];
  @endphp

  <div class="toolbar">
    <span class="muted">{{ count($dialogs) }} dialog terdaftar</span>
    <a href="{{ route('admin.dialogs.create') }}" class="btn btn-primary">
      @include('admin.partials.icon', ['name' => 'plus']) Tambah dialog
    </a>
  </div>

  <section class="panel">
    @if (empty($dialogs))
      <p class="empty">Belum ada dialog. Tambahkan kalimat pertama untuk Kumi.</p>
    @else
      <div class="table-wrap">
        <table>
          <thead>
            <tr>
              <th>Konteks</th>
              <th>Teks</th>
              <th>Status</th>
              <th>Dibuat</th>
              <th class="actions-col">Aksi</th>
            </tr>
          </thead>
          <tbody>
            @foreach ($dialogs as $dialog)
              <tr>
                <td><span class="badge badge-context">{{ $labels[$dialog['context']] ?? $dialog['context'] }}</span></td>
                <td>{{ $dialog['text'] }}</td>
                <td>
                  <span class="badge badge-{{ $dialog['is_active'] ? 'active' : 'inactive' }}">
                    {{ $dialog['is_active'] ? 'Aktif' : 'Nonaktif' }}
                  </span>
                </td>
                <td class="muted">{{ \Illuminate\Support\Carbon::parse($dialog['created_at'])->translatedFormat('d M Y') }}</td>
                <td class="actions-col">
                  <div class="row-actions">
                    <a class="btn btn-sm btn-ghost" href="{{ route('admin.dialogs.edit', $dialog['id']) }}">Ubah</a>
                    <form method="POST" action="{{ route('admin.dialogs.destroy', $dialog['id']) }}"
                          onsubmit="return confirm('Hapus dialog ini?');">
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
