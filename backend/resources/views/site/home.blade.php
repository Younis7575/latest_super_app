@extends('layout')
@php($shot = fn (string $f) => App\Support\Site::asset("screens/{$f}.jpg"))
@section('body')
<section class="hero">
    <div>
        <h1>{{ $types->count() }} everyday apps in one</h1>
        <p>{{ App\Support\Site::name() }} is a phone app with one account and one wallet for shopping, food, rides, bookings, doctors, lawyers and much more.</p>
        <p><a class="button" href="#apps">See all {{ $types->count() }} apps</a></p>
    </div>
    <div class="trio">
        <img class="phone" src="{{ $shot('food') }}" width="480" height="1043" alt="The food app with restaurants and dishes">
        <img class="phone" src="{{ $shot('home') }}" width="480" height="1043" alt="The first screen with all apps">
        <img class="phone" src="{{ $shot('menu') }}" width="480" height="1043" alt="A restaurant with its menu and prices">
    </div>
</section>

<section id="screens">
    <h2>One app for everybody involved</h2>
    <ul class="sides">
        @foreach([
            ['customer', 'Customers', 'Order, book, pay from the wallet and follow each step.', 'The orders of a customer'],
            ['shop', 'Shops', 'Look after products, services, prices and orders.', 'The services of a hotel, with prices'],
            ['driver', 'Drivers', 'Take deliveries and rides, with a map.', 'The map of a taxi driver'],
            ['lawyer', 'Doctors and lawyers', 'Plan their hours and answer appointments.', 'The appointments of a lawyer'],
        ] as [$file, $who, $what, $alt])
        <li><img class="phone" src="{{ $shot($file) }}" width="480" height="1043" loading="lazy" alt="{{ $alt }}"><h3>{{ $who }}</h3><p>{{ $what }}</p></li>
        @endforeach
    </ul>
</section>

<section id="apps">
    <h2>All {{ $types->count() }} apps</h2>
    <ul class="apps">
    @foreach($types as $t)
        <li class="cut"><div>
            <img src="{{ App\Support\Present::image($t->logo) }}" alt="" width="40" height="40" loading="lazy">
            <span><strong>{{ $t->name }}</strong><small>{{ $t->description }}</small></span>
        </div></li>
    @endforeach
    </ul>
</section>

<section>
    <h2>How it is built</h2>
    <dl class="parts">
        <div><dt>Phone app</dt><dd>One Flutter app for iPhone and Android, for customers and partners.</dd></div>
        <div><dt>Server</dt><dd>Our own server keeps accounts, orders, bookings and wallets.</dd></div>
        <div><dt>Admin panel</dt><dd>The team looks after apps, shops, orders and people in one place.</dd></div>
    </dl>
</section>
@endsection
