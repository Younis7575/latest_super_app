@php
    use App\Support\Site;
    $bare ??= false;
    $customer = $bare ? null : Site::customer();
    $basket = $bare ? 0 : Site::cartCount();
    $about = trim($__env->yieldContent('about')) ?: 'Order from shops and restaurants, book services and find every app of '.Site::name().' in one place.';
@endphp
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="csrf-token" content="{{ csrf_token() }}">
    <meta name="theme-color" content="#000000">
    <title>@hasSection('title')@yield('title') | {{ Site::name() }}@else{{ Site::name() }}@endif</title>
    <meta name="description" content="{{ $about }}">
    <meta property="og:title" content="@yield('title', Site::name())">
    <meta property="og:description" content="{{ $about }}">
    <meta property="og:image" content="@yield('picture', asset('img/logo.png'))">
    <link rel="icon" href="{{ asset('img/favicon.png') }}">
    <link rel="stylesheet" href="{{ asset('fonts/filament/filament/inter/index.css') }}">
    <link rel="stylesheet" href="{{ Site::asset('site.css') }}">
    <script src="{{ Site::asset('site.js') }}" defer></script>
</head>
<body>
<a class="skip" href="#main">Skip to the content</a>
<header class="top">
    <div class="wrap">
        <a class="brand" href="{{ url('/') }}"><img src="{{ asset('img/logo.png') }}" alt="" width="36" height="36"><span>{{ Site::name() }}</span></a>
        @unless($bare)
        <form class="find" action="{{ url('search') }}" role="search">
            <input type="search" name="q" value="{{ request('q') }}" placeholder="Search shops, food, services" aria-label="Search" maxlength="80">
        </form>
        <nav aria-label="Main">
            <a href="{{ url('/#apps') }}">Apps</a>
            <a href="{{ url('shops') }}">Shops</a>
            <a href="{{ url($customer ? 'account' : 'login') }}">{{ $customer ? 'Account' : 'Sign in' }}</a>
            <a href="{{ url('cart') }}">Basket <b id="basket" @if(! $basket) hidden @endif>{{ $basket }}</b></a>
        </nav>
        @endunless
    </div>
</header>
<main id="main" class="wrap {{ $bare ? 'text' : '' }}">
    @yield('body')
</main>
@unless($bare)
<footer>
    <div class="wrap">
        <div>
            <strong>{{ Site::name() }}</strong>
            <p>One account for the app and the website. Your orders and your wallet are the same in both.</p>
        </div>
        <div>
            <strong>Order</strong>
            <a href="{{ url('shops') }}">All shops</a>
            <a href="{{ url('orders') }}">Your orders</a>
            <a href="{{ url('faq') }}">Questions and answers</a>
            <a href="{{ url('support') }}">Support</a>
        </div>
        <div>
            <strong>Work with us</strong>
            <a href="{{ url('register#vendor') }}">Open a shop</a>
            <a href="{{ url('register#driver') }}">Become a driver</a>
            <a href="{{ url('contact') }}">Contact</a>
        </div>
        <div>
            <strong>Information</strong>
            <a href="{{ url('about') }}">About us</a>
            <a href="{{ url('privacy') }}">Privacy policy</a>
            <a href="{{ url('terms') }}">Terms and conditions</a>
        </div>
    </div>
</footer>
@endunless
<div id="toast" role="status" aria-live="polite"></div>
</body>
</html>
