@extends('layout')
@php use App\Support\Site; @endphp
@section('title', $shop->name)
@section('about', str(strip_tags((string) $shop->description))->limit(150))
@section('picture', Site::photo($shop->feature_image ?: $shop->logo))
@section('body')
<div class="cut banner"><img src="{{ Site::photo($shop->feature_image ?: $shop->logo) }}" alt=""></div>
<div class="title">
    <span class="cut icon"><img src="{{ Site::photo($shop->logo) }}" alt="" width="64" height="64" class="full"></span>
    <div>
        <h1>{{ $shop->name }}</h1>
        <p>{{ $shop->is_open ? 'Open now' : 'Closed at the moment' }}@if($shop->reviews_count), {{ number_format($shop->reviews_avg_rating, 1) }} of 5 from {{ $shop->reviews_count }} ratings @endif @if($shop->address)<br>{{ $shop->address }}@endif</p>
    </div>
</div>
@if($shop->description)<p class="lead">{{ strip_tags($shop->description) }}</p>@endif
@if($shop->min_order > 0)<p class="soft">Smallest order: {{ Site::money($shop->min_order) }}</p>@endif
@if($groups->count() > 1)
<nav class="chips" aria-label="Categories">
    <a href="{{ url('shops/'.$shop->id) }}" @if(! $group) aria-current="page" @endif>All</a>
    @foreach($groups as $g)<a href="{{ url('shops/'.$shop->id.'?category='.$g->id) }}" @if($group?->id === $g->id) aria-current="page" @endif>{{ $g->name }}</a>@endforeach
</nav>
@endif
@include('site._items', ['items' => $products, 'hideShop' => true])
@include('site._pages', ['list' => $products])
@if($services->isNotEmpty())@include('site._items', ['items' => $services, 'hideShop' => true])@endif
@if($products->isEmpty() && $services->isEmpty())<p class="soft">This shop has nothing on its shelves yet.</p>@endif
@include('site._reviews')
@endsection
