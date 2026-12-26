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
        <p><a href="{{ url('shops/'.$item->vendor_id) }}">{{ $item->vendor->name }}</a>@if($item->reviews_count)<span class="soft">, {{ number_format($item->reviews_avg_rating, 1) }} of 5 ({{ $item->reviews_count }})</span>@endif</p>
        <p class="price big">{{ Site::money($item->sellPrice()) }}@if($item->sellPrice() < $item->price) <s>{{ Site::money($item->price) }}</s>@endif @if($item->capacity)<small>{{ rtrim(rtrim((string) $item->capacity, '0'), '.') }} {{ $item->unit }}</small>@endif</p>
        @if($item->description)<p>{{ strip_tags($item->description) }}</p>@endif
        @if($item->available_qty === 0)
            <p class="cut note"><span>Sold out at the moment.</span></p>
        @elseif(! $item->vendor->is_open)
            <p class="cut note"><span>{{ $item->vendor->name }} is closed at the moment.</span></p>
        @else
        <form class="stack" data-send="{{ url('cart') }}" data-method="POST" data-done="basket">
            <input type="hidden" name="product_id" value="{{ $item->id }}">
            @include('site._options')
            <label class="qty">How many<input type="number" name="qty" value="1" min="1" max="{{ min(999, $item->available_qty ?? 999) }}" required inputmode="numeric"></label>
            <p class="answer" role="status"></p>
            <button>Add to basket</button>
        </form>
        @endif
    </div>
</div>
@include('site._reviews', ['reviews' => $reviews->filter(fn ($x) => filled($x->review))])
@if($more->isNotEmpty())<section><h2>More from {{ $item->vendor->name }}</h2>@include('site._items', ['items' => $more, 'hideShop' => true])</section>@endif
@endsection
