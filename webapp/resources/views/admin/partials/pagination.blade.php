@php
  $page = $pagination['page'] ?? 1;
  $lastPage = $pagination['lastPage'] ?? 1;
  $total = $pagination['total'] ?? 0;
  $perPage = $pagination['perPage'] ?? 20;
  $from = $total === 0 ? 0 : ($page - 1) * $perPage + 1;
  $to = min($page * $perPage, $total);
  $query = request()->query();
@endphp

@if ($lastPage > 1 || $total > 0)
  <div class="pagination">
    <span class="pagination-info">
      @if ($total === 0)
        Tidak ada data
      @else
        Menampilkan {{ $from }}–{{ $to }} dari {{ $total }}
      @endif
    </span>
    @if ($lastPage > 1)
      <div class="pagination-links">
        @if ($page > 1)
          <a class="page-btn" href="{{ request()->url().'?'.http_build_query(array_merge($query, ['page' => $page - 1])) }}" rel="prev">Sebelumnya</a>
        @endif
        <span class="page-current">Hal. {{ $page }} / {{ $lastPage }}</span>
        @if ($page < $lastPage)
          <a class="page-btn" href="{{ request()->url().'?'.http_build_query(array_merge($query, ['page' => $page + 1])) }}" rel="next">Berikutnya</a>
        @endif
      </div>
    @endif
  </div>
@endif
