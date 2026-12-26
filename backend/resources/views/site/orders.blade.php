@extends('layout')
@php use App\Support\Site; @endphp
@section('title', 'Your orders')
@section('body')
<h1>Your orders</h1>
@if($orders->isEmpty())<p class="soft">You have not ordered anything yet.</p><p><a class="button" href="{{ url('shops') }}">Look at the shops</a></p>@endif
<ul class="orders">
@foreach($orders as $o)
    <li class="cut"><a href="{{ url('orders/'.$o->id) }}">
        <span><strong>{{ $o->vendor?->name ?? 'Ride' }}</strong><small>{{ $o->orderService?->service?->name ?? $o->products->map(fn ($p) => $p->quantity.' x '.$p->product?->name)->take(3)->implode(', ') }}</small></span>
        <span class="state s-{{ $o->status }}">{{ Site::STATUS[$o->status] ?? $o->status }}</span>
        <span><strong>{{ Site::money($o->total) }}</strong><small>{{ $o->created_at->format('d M Y') }}</small></span>
    </a></li>
@endforeach
</ul>
@include('site._pages', ['list' => $orders])
@endsection
