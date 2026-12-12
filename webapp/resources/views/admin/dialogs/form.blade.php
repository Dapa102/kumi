@extends('admin.layout')

@php
  $isEdit = $dialog !== null;
  $labels = [
    'morning' => 'Pagi',
    'afternoon' => 'Siang',
    'night' => 'Malam',
    'task_done' => 'Tugas selesai',
    'idle' => 'Saat lengang',
  ];
@endphp

@section('title', $isEdit ? 'Ubah Dialog' : 'Tambah Dialog')
@section('heading', $isEdit ? 'Ubah Dialog' : 'Tambah Dialog')
@section('subheading', $isEdit ? \Illuminate\Support\Str::limit($dialog['text'], 60) : 'Tulis kalimat pendamping baru')

@section('content')
  <a href="{{ route('admin.dialogs.index') }}" class="back-link">
    @include('admin.partials.icon', ['name' => 'arrow-left']) Kembali ke daftar dialog
  </a>

  <section class="panel panel-narrow">
    <form method="POST"
          action="{{ $isEdit ? route('admin.dialogs.update', $dialog['id']) : route('admin.dialogs.store') }}"
          class="stack-form">
      @csrf
      @if ($isEdit)
        @method('PUT')
      @endif

      <div class="field">
        <label for="context">Konteks</label>
        @php($context = old('context', $dialog['context'] ?? 'morning'))
        <select id="context" name="context" required>
          @foreach ($contexts as $value)
            <option value="{{ $value }}" @selected($context === $value)>{{ $labels[$value] ?? $value }}</option>
          @endforeach
        </select>
        <small>Menentukan kapan kalimat ini ditampilkan.</small>
      </div>

      <div class="field">
        <label for="text">Teks dialog</label>
        <textarea id="text" name="text" required maxlength="255" rows="3"
                  placeholder="Pagi, mari mulai dengan satu langkah kecil.">{{ old('text', $dialog['text'] ?? '') }}</textarea>
        <small>Maksimal 255 karakter.</small>
      </div>

      <label class="checkbox">
        <input type="checkbox" name="is_active" value="1"
               @checked(old('is_active', $dialog['is_active'] ?? true))>
        <span>Aktifkan dialog ini</span>
      </label>

      <div class="form-actions">
        <button type="submit" class="btn btn-primary">{{ $isEdit ? 'Simpan perubahan' : 'Tambah dialog' }}</button>
        <a href="{{ route('admin.dialogs.index') }}" class="btn btn-ghost">Batal</a>
      </div>
    </form>
  </section>
@endsection
