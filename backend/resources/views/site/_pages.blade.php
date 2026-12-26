@if($list->hasPages())
<nav class="pages" aria-label="Pages">
    @if($list->previousPageUrl())<a class="button quiet" href="{{ $list->previousPageUrl() }}">Previous</a>@endif
    <span>Page {{ $list->currentPage() }} of {{ $list->lastPage() }}</span>
    @if($list->nextPageUrl())<a class="button quiet" href="{{ $list->nextPageUrl() }}">Next</a>@endif
</nav>
@endif
