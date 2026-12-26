@php
    use App\Support\Site;
    $bare ??= false;
    $wide ??= false;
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
        <a class="brand" href="{{ url('/') }}"><img src="{{ asset('img/logo.png') }}" alt="" width="40" height="40"><span>{{ Site::name() }}</span></a>
        @unless($bare)
        <button type="button" class="burger" aria-expanded="false" aria-controls="menu" aria-label="Menu"><i></i></button>
        <nav id="menu" aria-label="Main">
            @foreach(['/' => 'Home', '/#apps' => 'Apps', '/#how' => 'How it works', '/#people' => 'Who it is for', 'about' => 'About'] as $to => $label)
            <a href="{{ url($to) }}" @if(! str_contains($to, '#') && request()->is($to)) aria-current="page" @endif>{{ $label }}</a>
            @endforeach
            <a class="button" href="{{ url('contact') }}">Contact</a>
        </nav>
        @endunless
    </div>
</header>
<main id="main" class="{{ $wide ? 'wide' : ($bare ? 'wrap text' : 'wrap') }}">
    @yield('body')
</main>
@unless($bare)
<footer>
    <div class="wrap">
        <div>
            <a class="brand" href="{{ url('/') }}"><img src="{{ asset('img/logo.png') }}" alt="" width="40" height="40" loading="lazy"><span>{{ Site::name() }}</span></a>
            <p>This website shows what the app can do. Ordering and booking happen in the app.</p>
        </div>
        <div>
            <strong>Apps</strong>
            <a href="{{ url('/#shopping') }}">Shopping and food</a>
            <a href="{{ url('/#rides') }}">Rides and delivery</a>
            <a href="{{ url('/#travel') }}">Travel and going out</a>
            <a href="{{ url('/#health') }}">Health</a>
            <a href="{{ url('/#apps') }}">All apps</a>
        </div>
        <div>
            <strong>Project</strong>
            <a href="{{ url('about') }}">About us</a>
            <a href="{{ url('/#how') }}">How it works</a>
            <a href="{{ url('contact') }}">Contact</a>
            <a href="{{ url('support') }}">Support</a>
        </div>
        <div>
            <strong>Legal</strong>
            <a href="{{ url('privacy') }}">Privacy policy</a>
            <a href="{{ url('terms') }}">Terms and conditions</a>
        </div>
        <small>&copy; {{ date('Y') }} {{ Site::name() }}</small>
    </div>
</footer>
@endunless
</body>
</html>
