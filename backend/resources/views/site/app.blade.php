@extends('layout')
@section('title', $type->name)
@section('about', $type->name.': '.$type->description)
@section('body')
<div class="title">
    <span class="cut icon"><img src="{{ App\Support\Site::photo($type->logo) }}" alt="" width="48" height="48"></span>
    <div><h1>{{ $type->name }}</h1><p>{{ $type->description }}</p></div>
</div>
@if($here)
    @if($shops->isNotEmpty())<section><h2>Shops</h2>@include('site._shops')</section>@endif
    @if($products->isNotEmpty())<section><h2>Products</h2>@include('site._items', ['items' => $products])@include('site._pages', ['list' => $products])</section>@endif
    @if($services->isNotEmpty())<section><h2>To book</h2>@include('site._items', ['items' => $services])</section>@endif
    @if($shops->isEmpty())<p class="soft">There is no shop here yet. Please come back soon.</p>@endif
@else
    <p class="cut note"><span>{{ $type->name }} works in our app on the phone. Sign in there with the same account.</span></p>
    @if($cards->isNotEmpty())
    <section><h2>What you find inside</h2>
    <ul class="cards small">
        @foreach($cards as $c)
        <li class="cut"><div class="card"><img src="{{ $c['photo'] }}" alt="" loading="lazy">
            <span class="in"><strong>{{ $c['title'] }}</strong><small>{{ $c['text'] }}</small>
            @if($c['price'] > 0)<span class="price">{{ App\Support\Site::money($c['price']) }} <small>{{ $c['per'] }}</small></span>@endif</span></div></li>
        @endforeach
    </ul></section>
    @endif
@endif
<section><h2>Other apps</h2>@include('site._apps', ['types' => $more])</section>
@endsection
