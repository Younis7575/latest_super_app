@extends('layout')
@php use App\Support\Site; $open = ! in_array($o->status, ['delivered', 'cancelled', 'failed'], true); @endphp
@section('title', 'Order '.$o->code)
@section('body')
<div @if($open) data-watch="{{ url('orders/'.$o->id) }}" data-status="{{ $o->status }}" @endif>
<h1>{{ request('new') ? 'Thank you, your order is placed' : 'Order '.$o->code }}</h1>
<p><span class="state s-{{ $o->status }}">{{ Site::STATUS[$o->status] ?? $o->status }}</span> <span class="soft">Order code {{ $o->code }}</span></p>
<div class="halves">
    <section class="cut box"><div>
        <h2>{{ $o->vendor?->name ?? 'Ride' }}</h2>
        <ul class="plain-list">
        @foreach($o->products as $p)<li><span>{{ $p->quantity }} x {{ $p->product?->name ?? 'Product' }}@if($p->options)<small>{{ $p->options }}</small>@endif</span><strong>{{ Site::money($p->price * $p->quantity) }}</strong></li>@endforeach
        @if($s = $o->orderService)<li><span>{{ $s->service?->name ?? 'Service' }}@if($s->options)<small>{{ $s->options }}</small>@endif @if($s->service && $s->service->duration !== 'fixed')<small>{{ $s->hours }} {{ $s->service->duration }}{{ $s->hours > 1 ? 's' : '' }}</small>@endif</span></li>@endif
        </ul>
        <dl class="bill">
            <div><dt>Items</dt><dd>{{ Site::money($o->sub_total) }}</dd></div>
            @foreach(['Discount' => -$o->discount, 'Delivery' => $o->delivery_fee, 'Tax' => $o->tax, 'Tip' => $o->tip] as $k => $v)@if(abs((float) $v) > 0)<div><dt>{{ $k }}</dt><dd>{{ Site::money($v) }}</dd></div>@endif @endforeach
            <div class="total"><dt>Total</dt><dd>{{ Site::money($o->total) }}</dd></div>
        </dl>
        <p class="soft">{{ $o->paymentMethod?->name }}{{ ['successful' => ', paid', 'refunded' => ', money returned to your wallet', 'pending' => ', not paid yet'][$o->payment_status] ?? '' }}</p>
    </div></section>
    <section class="cut box"><div>
        <h2>What happened so far</h2>
        <ol class="steps">@foreach($o->statuses as $x)<li><strong>{{ Site::STATUS[$x->name] ?? $x->name }}</strong><small>{{ $x->created_at->format('d M Y, H:i') }}</small></li>@endforeach</ol>
        @if($o->pickup_date)<p>Booked for {{ \Illuminate\Support\Carbon::parse($o->pickup_date)->format('d M Y') }}@if($o->pickup_time), {{ substr($o->pickup_time, 0, 5) }}@endif</p>@endif
        @if($o->deliveryAddress)<p>Address: {{ $o->deliveryAddress->name }}<br><span class="soft">{{ $o->deliveryAddress->address }}</span></p>@endif
        @if($o->driver && $open)<p>Your driver: {{ $o->driver->name }}</p>@endif
        @if($open && $o->verification_code)<p>Hand-over code: <strong>{{ $o->verification_code }}</strong><br><span class="soft">Tell it to the driver only when you have everything.</span></p>@endif
        @if($cancel)<form data-send="{{ url('orders/'.$o->id.'/cancel') }}" data-method="POST" data-sure="Press once more to cancel"><p class="answer" role="status"></p><button class="quiet">Cancel order</button></form>@endif
    </div></section>
</div>
</div>
@endsection
