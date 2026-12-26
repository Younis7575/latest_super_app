@php
    use App\Support\Site;
    $bare ??= false;
    $about = trim($__env->yieldContent('about')) ?: 'An overview of '.Site::name().': one phone app for shopping, food, rides, bookings, doctors, lawyers and much more.';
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
        <nav aria-label="Main">
            <a href="{{ url('/#screens') }}">Screens</a>
            <a href="{{ url('/#apps') }}">Apps</a>
            <a href="{{ url('contact') }}">Contact</a>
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
            <p>This website shows what the app can do. Ordering and booking happen in the app.</p>
        </div>
        <div>
            <strong>Project</strong>
            <a href="{{ url('about') }}">About us</a>
            <a href="{{ url('contact') }}">Contact</a>
            <a href="{{ url('support') }}">Support</a>
        </div>
        <div>
            <strong>Legal</strong>
            <a href="{{ url('privacy') }}">Privacy policy</a>
            <a href="{{ url('terms') }}">Terms and conditions</a>
        </div>
    </div>
</footer>
@endunless
</body>
</html>
