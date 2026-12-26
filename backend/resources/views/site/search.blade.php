@extends('layout')
@section('title', $q === '' ? 'Search' : 'Search: '.$q)
@section('body')
<h1>{{ $q === '' ? 'What are you looking for?' : 'Results for "'.$q.'"' }}</h1>
@if($q !== '' && $apps->isEmpty() && $shops->isEmpty() && $products->isEmpty() && $services->isEmpty())<p class="soft">Nothing found. Try a shorter or a different word.</p>@endif
@if($products->isNotEmpty())<section><h2>Products</h2>@include('site._items', ['items' => $products])</section>@endif
@if($services->isNotEmpty())<section><h2>Services</h2>@include('site._items', ['items' => $services])</section>@endif
@if($shops->isNotEmpty())<section><h2>Shops</h2>@include('site._shops')</section>@endif
@if($apps->isNotEmpty())<section><h2>Apps</h2>@include('site._apps', ['types' => $apps])</section>@endif
@endsection
