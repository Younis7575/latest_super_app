@extends('layout')
@php use App\Support\Site; @endphp
@section('title', $item->name)
@section('about', str(strip_tags((string) $item->description))->limit(150))
@section('picture', Site::photo($item->photos))
@section('body')
<div class="detail">
    <div class="cut photo"><img src="{{ Site::photo($item->photos) }}" alt="{{ $item->name }}"></div>
    <div>
        <h1>{{ $item->name }}</h1>
        <p><a href="{{ url('shops/'.$item->vendor_id) }}">{{ $item->vendor->name }}</a></p>
        <p class="price big">{{ Site::money($item->sellPrice()) }}@if($item->sellPrice() < $item->price) <s>{{ Site::money($item->price) }}</s>@endif @if($item->duration !== 'fixed')<small>per {{ $item->duration }}</small>@endif</p>
        @if($item->description)<p>{{ strip_tags($item->description) }}</p>@endif
        @if(! $user)
            <p><a class="button" href="{{ url('login') }}">Sign in to book</a></p>
        @else
        <form class="stack" data-send="{{ url('services/'.$item->id) }}" data-method="POST" data-bill="{{ url('services/'.$item->id.'/summary') }}">
            <div class="two">
                <label>Day<input type="date" name="pickup_date" required min="{{ now()->toDateString() }}"></label>
                <label>Time<input type="time" name="pickup_time" required value="10:00"></label>
            </div>
            @if($item->duration !== 'fixed')<label class="qty">How many {{ $item->duration }}s<input type="number" name="hours" value="1" min="1" max="999" required inputmode="numeric"></label>@endif
            @include('site._options')
            @if($item->location)@include('site._addresses')@endif
            @include('site._pay')
            <button>Book now</button>
        </form>
        @if($item->location)<details class="more" @if($addresses->isEmpty()) open @endif><summary>Add an address</summary>@include('site._address-form')</details>@endif
        @endif
    </div>
</div>
@if($more->isNotEmpty())<section><h2>More from {{ $item->vendor->name }}</h2>@include('site._items', ['items' => $more, 'hideShop' => true])</section>@endif
@endsection
