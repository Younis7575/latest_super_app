@extends('layout')
@php use App\Support\Site; @endphp
@section('title', 'Checkout')
@section('body')
<h1>Checkout</h1>
<div class="detail">
    <div class="cut basket"><div>
        <h2>{{ $shop->name }}</h2>
        <ul class="lines">
            @foreach($lines as $l)
            <li><img src="{{ Site::photo($l['product']->photos) }}" alt="" width="56" height="56"><span>{{ $l['qty'] }} x {{ $l['product']->name }}@if($l['options'])<small>{{ $l['options'] }}</small>@endif</span><strong>{{ Site::money($l['price'] * $l['qty']) }}</strong></li>
            @endforeach
        </ul>
        <p><a href="{{ url('cart') }}">Change the basket</a></p>
    </div></div>
    <div>
        <form class="stack" data-send="{{ url('checkout/'.$shop->id) }}" data-method="POST" data-bill="{{ url('checkout/'.$shop->id.'/summary') }}">
            <fieldset>
                <legend>How do you get it?</legend>
                @if($shop->delivery)<label class="pick"><input type="radio" name="how" value="delivery" checked><span>Delivery</span></label>@endif
                @if($shop->pickup)<label class="pick"><input type="radio" name="how" value="pickup" @checked(! $shop->delivery)><span>I pick it up<small>{{ $shop->address }}</small></span></label>@endif
            </fieldset>
            @if($shop->delivery)<div data-delivery>@include('site._addresses')</div>@endif
            @include('site._pay')
            <button>Place order</button>
        </form>
        @if($shop->delivery)<details class="more" @if($addresses->isEmpty()) open @endif><summary>Add an address</summary>@include('site._address-form')</details>@endif
    </div>
</div>
@endsection
