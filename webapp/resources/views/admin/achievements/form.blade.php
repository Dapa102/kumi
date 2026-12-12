@extends('admin.layout')

@php
  $isEdit = $achievement !== null;
@endphp

@section('title', $isEdit ? 'Ubah Badge' : 'Tambah Badge')
@section('heading', $isEdit ? 'Ubah Badge' : 'Tambah Badge')
@section('subheading', $isEdit ? $achievement['name'] : 'Tentukan pencapaian baru')

@section('content')
  <a href="{{ route('admin.achievements.index') }}" class="back-link">
    @include('admin.partials.icon', ['name' => 'arrow-left']) Kembali ke daftar badge
  </a>

  <section class="panel panel-narrow">
    <form method="POST"
          action="{{ $isEdit ? route('admin.achievements.update', $achievement['id']) : route('admin.achievements.store') }}"
          class="stack-form">
      @csrf
      @if ($isEdit)
        @method('PUT')
      @endif

      <div class="field">
        <label for="code">Kode unik</label>
        <input id="code" name="code" type="text" required pattern="[a-z0-9_]+" maxlength="50"
               value="{{ old('code', $achievement['code'] ?? '') }}" placeholder="mis. task_100">
        <small>Huruf kecil, angka, dan garis bawah. Tidak dapat dipakai ganda.</small>
      </div>

      <div class="field">
        <label for="name">Nama badge</label>
        <input id="name" name="name" type="text" required maxlength="100"
               value="{{ old('name', $achievement['name'] ?? '') }}" placeholder="mis. Seratus Tugas">
      </div>

      <div class="field">
        <label for="description">Deskripsi</label>
        <textarea id="description" name="description" required maxlength="255" rows="3"
                  placeholder="Selesaikan 100 tugas untuk membuka badge ini.">{{ old('description', $achievement['description'] ?? '') }}</textarea>
      </div>

      <div class="field-row">
        <div class="field">
          <label for="criteria_type">Jenis kriteria</label>
          @php($criteria = old('criteria_type', $achievement['criteria_type'] ?? 'total_completed'))
          <select id="criteria_type" name="criteria_type" required>
            <option value="total_completed" @selected($criteria === 'total_completed')>Total tugas selesai</option>
            <option value="streak" @selected($criteria === 'streak')>Streak hari beruntun</option>
          </select>
        </div>
        <div class="field">
          <label for="criteria_value">Nilai kriteria</label>
          <input id="criteria_value" name="criteria_value" type="number" required min="1" max="1000000"
                 value="{{ old('criteria_value', $achievement['criteria_value'] ?? 1) }}">
        </div>
      </div>

      <div class="field">
        <label for="icon">Nama ikon</label>
        <input id="icon" name="icon" type="text" required maxlength="50"
               value="{{ old('icon', $achievement['icon'] ?? '') }}" placeholder="mis. badge_hundred">
        <small>Nama aset ikon yang dikenali aplikasi Flutter.</small>
      </div>

      <div class="form-actions">
        <button type="submit" class="btn btn-primary">{{ $isEdit ? 'Simpan perubahan' : 'Tambah badge' }}</button>
        <a href="{{ route('admin.achievements.index') }}" class="btn btn-ghost">Batal</a>
      </div>
    </form>
  </section>
@endsection
