@extends('layout')
@section('title', $type?->name ?? 'All shops')
@section('body')
<h1>{{ $type?->name ?? 'All shops' }}</h1>
<nav class="chips" aria-label="Kind of shop">
    <a href="{{ url('shops') }}" @if(! $type) aria-current="page" @endif>All</a>
    @foreach($types as $t)<a href="{{ url('shops?type='.$t->slug) }}" @if($type?->id === $t->id) aria-current="page" @endif>{{ $t->name }}</a>@endforeach
</nav>
@if($shops->isEmpty())<p class="soft">There is no shop of this kind yet.</p>@endif
@include('site._shops')
@include('site._pages', ['list' => $shops])
@endsection
