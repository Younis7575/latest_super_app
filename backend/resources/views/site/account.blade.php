@extends('layout')
@php use App\Support\Site; @endphp
@section('title', 'Your account')
@section('body')
<div class="head"><h1>Hello, {{ $user->name }}</h1>
<form method="post" action="{{ url('logout') }}">@csrf<button class="quiet">Sign out</button></form></div>
<p class="row"><a class="button" href="{{ url('orders') }}">Your orders</a><a class="button quiet" href="{{ url('cart') }}">Your basket</a></p>
<div class="halves">
    <section class="cut box"><div>
        <h2>Wallet</h2>
        <p class="price big">{{ Site::money($wallet?->balance ?? 0) }}</p>
        <ul class="plain-list">@foreach($moves as $m)<li><span>{{ $m->reason }}<small>{{ $m->created_at->format('d M Y') }}</small></span><strong>{{ $m->is_credit ? '+' : '-' }}{{ Site::money($m->amount) }}</strong></li>@endforeach</ul>
    </div></section>
    <section class="cut box"><div>
        <h2>Your details</h2>
        <form class="stack" data-send="{{ url('account') }}" data-method="PUT" data-done="stay">
            <label>Name<input name="name" value="{{ $user->name }}" required maxlength="255" autocomplete="name"></label>
            <label>Email<input name="email" type="email" value="{{ $user->email }}" required maxlength="255" autocomplete="email"></label>
            <label>Phone<input name="phone" type="tel" value="{{ $user->phone }}" maxlength="30" autocomplete="tel"></label>
            <p class="answer" role="status"></p>
            <button>Save</button>
        </form>
    </div></section>
    <section class="cut box"><div>
        <h2>Your addresses</h2>
        <ul class="plain-list">
        @forelse($addresses as $a)
            <li><span>{{ $a->name }}<small>{{ $a->address }}</small></span>
            <form data-send="{{ url('account/addresses/'.$a->id) }}" data-method="DELETE" data-done="reload"><button class="plain" aria-label="Remove {{ $a->name }}">Remove</button></form></li>
        @empty<li class="soft">No saved address yet.</li>@endforelse
        </ul>
    </div></section>
    <section class="cut box"><div><h2>Add an address</h2>@include('site._address-form')</div></section>
</div>
@endsection
