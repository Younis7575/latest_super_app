@extends('layout', ['wide' => true])
@php($shot = fn (string $f) => App\Support\Site::asset("screens/{$f}"))
@section('picture', $shot('home.webp'))
@section('body')
<section class="hero">
    <div class="wrap">
        <div class="say">
            <h1>{{ $count }} everyday apps in one</h1>
            <p>Food, rides, hotels, doctors, bills, music and much more. {{ App\Support\Site::name() }} brings them together on your phone, with one account and one wallet.</p>
            <p class="row"><a class="button dark" href="#apps">See all {{ $count }} apps</a><a class="button line" href="#how">How it works</a></p>
        </div>
        <div class="fan">
            <img class="phone" src="{{ $shot('fashion.webp') }}" width="640" height="1392" alt="Fashion: a new season of dresses">
            <img class="phone" src="{{ $shot('food.webp') }}" width="640" height="1392" alt="Eats: restaurants and dishes nearby">
            <img class="phone" src="{{ $shot('home.webp') }}" width="640" height="1392" alt="The first screen, with all the apps" fetchpriority="high">
            <img class="phone" src="{{ $shot('hotel.webp') }}" width="640" height="1392" alt="Hotel and stay: rooms for the night">
            <img class="phone" src="{{ $shot('wellness.webp') }}" width="640" height="1392" alt="Mental wellness: a diary of moods">
        </div>
    </div>
</section>

<section class="facts">
    <ul class="wrap">
        <li><strong>{{ $count }}</strong> apps inside</li>
        <li><strong>1</strong> account for all of them</li>
        <li><strong>1</strong> wallet to pay from</li>
        <li><strong>2</strong> phone systems, iPhone and Android</li>
    </ul>
</section>

<section id="apps">
    <div class="wrap head">
        <h2>Look inside every app</h2>
        <p class="lead">Real screens from {{ App\Support\Site::name() }}, filled with sample data.</p>
        <nav class="chips" aria-label="Kinds of apps">
            @foreach($groups as $id => $g)<a href="#{{ $id }}">{{ $g['name'] }}</a>@endforeach
        </nav>
    </div>
    @foreach($groups as $id => $g)
    <div class="group" id="{{ $id }}">
        <div class="wrap bar">
            <div><h3>{{ $g['name'] }}</h3><p>{{ $g['text'] }}</p></div>
            <div class="arrows" hidden><button type="button" data-move="-1" aria-label="Back in {{ $g['name'] }}">&larr;</button><button type="button" data-move="1" aria-label="Forward in {{ $g['name'] }}">&rarr;</button></div>
        </div>
        <ul class="shots" tabindex="0" aria-label="{{ $g['name'] }}">
            @foreach($g['apps'] as $t)
            <li>
                @if(is_file(public_path("site/apps/{$t->slug}.webp")))
                <img class="phone" src="{{ App\Support\Site::asset("apps/{$t->slug}.webp") }}" width="440" height="957" loading="lazy" alt="Screen of {{ $t->name }}">
                @else
                <span class="phone blank"><img src="{{ App\Support\Present::image($t->logo) }}" width="64" height="64" loading="lazy" alt=""></span>
                @endif
                <strong>{{ $t->name }}</strong><small>{{ $t->description }}</small>
            </li>
            @endforeach
        </ul>
    </div>
    @endforeach
</section>

<section id="how" class="grey">
    <div class="wrap">
        <h2>How it works</h2>
        <ol class="steps">
            <li><h3>Make one account</h3><p>Sign up once on the phone. The same account opens all {{ $count }} apps.</p></li>
            <li><h3>Open the app you need</h3><p>Every app is on the first screen. There is nothing else to install.</p></li>
            <li><h3>Order, book and follow</h3><p>Pay from the wallet or in cash, and see each step until it is done.</p></li>
        </ol>
    </div>
</section>

<section id="people">
    <div class="wrap">
        <h2>Made for both sides</h2>
        <p class="lead">Customers and the people who serve them use the same app. Each of them sees the screens for their own work.</p>
        <ul class="sides">
            @foreach([
                ['customer', 'Customers', 'Order, book, pay and look back at every order.', 'The orders of a customer'],
                ['shop', 'Shops', 'Look after products, services, prices and orders.', 'The services of a hotel, with prices'],
                ['driver', 'Drivers', 'Take deliveries and rides, with a map.', 'The map of a taxi driver'],
                ['lawyer', 'Doctors and lawyers', 'Plan their hours and answer appointments.', 'The appointments of a lawyer'],
            ] as [$file, $who, $what, $alt])
            <li><img class="phone" src="{{ $shot("{$file}.jpg") }}" width="480" height="1043" loading="lazy" alt="{{ $alt }}"><h3>{{ $who }}</h3><p>{{ $what }}</p></li>
            @endforeach
        </ul>
    </div>
</section>

<section class="grey">
    <div class="wrap built">
        <h2>How it is built</h2>
        <dl>
            <div><dt>Phone app</dt><dd>One Flutter app for iPhone and Android, for customers and partners.</dd></div>
            <div><dt>Server</dt><dd>Our own server keeps accounts, orders, bookings and wallets.</dd></div>
            <div><dt>Admin panel</dt><dd>The team looks after apps, shops, orders and people in one place.</dd></div>
        </dl>
    </div>
</section>

<section class="ask">
    <div class="wrap"><div><h2>Questions about the project?</h2><p>Write to us and we will answer by email.</p></div><a class="button dark" href="{{ url('contact') }}">Contact us</a></div>
</section>
@endsection
