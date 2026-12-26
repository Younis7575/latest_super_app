@extends('layout')
@php use App\Support\Site; @endphp
@section('title', 'Your basket')
@section('body')
<h1>Your basket</h1>
@if($gone)<p class="cut note"><span>Something was sold out or is no longer offered, so we took it out of your basket.</span></p>@endif
@forelse($shops as $s)
<section class="cut basket"><div>
    <h2><a href="{{ url('shops/'.$s['shop']->id) }}">{{ $s['shop']->name }}</a></h2>
    <ul class="lines">
        @foreach($s['lines'] as $key => $l)
        <li>
            <img src="{{ Site::photo($l['product']->photos) }}" alt="" width="64" height="64">
            <span><a href="{{ url('products/'.$l['product']->id) }}">{{ $l['product']->name }}</a>@if($l['options'])<small>{{ $l['options'] }}</small>@endif<small>{{ Site::money($l['price']) }} each</small></span>
            <form data-send="{{ url('cart') }}" data-method="PUT" data-auto>
                <input type="hidden" name="shop" value="{{ $s['shop']->id }}"><input type="hidden" name="key" value="{{ $key }}">
                <input type="number" name="qty" value="{{ $l['qty'] }}" min="0" max="{{ min(999, $l['product']->available_qty ?? 999) }}" aria-label="How many {{ $l['product']->name }}" inputmode="numeric">
                <button type="button" class="plain" data-remove aria-label="Remove {{ $l['product']->name }}">Remove</button>
                <p class="answer" role="status"></p>
            </form>
            <strong>{{ Site::money($l['price'] * $l['qty']) }}</strong>
        </li>
        @endforeach
    </ul>
    <p class="sum"><span>Items {{ Site::money($s['sum']) }}</span>
    @if($s['shop']->is_open)<a class="button" href="{{ url('checkout/'.$s['shop']->id) }}">Go to checkout</a>@else<em>Closed at the moment</em>@endif</p>
</div></section>
@empty
<p class="soft">Your basket is empty.</p>
<p><a class="button" href="{{ url('shops') }}">Look at the shops</a></p>
@endforelse
@if(count($shops) > 1)<p class="soft">Each shop delivers by itself, so each one is a separate order.</p>@endif
@endsection
