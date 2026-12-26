@extends('layout')
@section('body')
<section class="hero">
    <div>
        <h1>Shops, food and services, all in {{ App\Support\Site::name() }}</h1>
        <p>Order in your browser and pay on delivery or from your wallet. Your account, orders and wallet are the same as in the app.</p>
        <p class="row"><a class="button" href="{{ url('shops') }}">Start an order</a><a class="button quiet" href="#apps">See all {{ $types->count() }} apps</a></p>
    </div>
    <ul class="mosaic" aria-hidden="true">
        @foreach($types->take(12) as $t)<li class="cut"><img src="{{ App\Support\Site::photo($t->logo) }}" alt="" width="48" height="48"></li>@endforeach
    </ul>
</section>

<section class="six">
    <h2>Order here</h2>
    @include('site._apps', ['types' => $types->whereIn('slug', App\Support\Site::ORDER_HERE)])
</section>

@if($shops->isNotEmpty())
<section>
    <div class="head"><h2>Popular shops</h2><a href="{{ url('shops') }}">All shops</a></div>
    @include('site._shops')
</section>
@endif

@if($products->isNotEmpty())
<section><h2>Picked for today</h2>@include('site._items', ['items' => $products])</section>
@endif

@if($services->isNotEmpty())
<section><h2>Book a service or a room</h2>@include('site._items', ['items' => $services])</section>
@endif

<section id="apps">
    <div class="head"><h2>All {{ $types->count() }} apps</h2><input type="search" data-filter=".all-apps li" placeholder="Find an app" aria-label="Find an app"></div>
    <div class="all-apps">@include('site._apps')</div>
    <p class="none" hidden>No app has this name.</p>
</section>

<section class="cut join"><div>
    <h2>Do you have a shop, or a car?</h2>
    <p>Sign up as a shop or a driver and get orders through {{ App\Support\Site::name() }}.</p>
    <p class="row"><a class="button" href="{{ url('register#vendor') }}">Open a shop</a><a class="button quiet" href="{{ url('register#driver') }}">Become a driver</a></p>
</div></section>
@endsection
