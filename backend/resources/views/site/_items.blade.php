@php use App\Support\Site; @endphp
<ul class="cards small">
@foreach($items as $i)
    <li class="cut"><a class="card" href="{{ url(($i instanceof App\Models\Service ? 'services/' : 'products/').$i->id) }}">
        <img src="{{ Site::photo($i->photos) }}" alt="" loading="lazy">
        <span class="in"><strong>{{ $i->name }}</strong>
        @unless($hideShop ?? false)<small>{{ $i->vendor->name }}</small>@endunless
        <span class="price">{{ Site::money($i->sellPrice()) }}@if($i->sellPrice() < $i->price) <s>{{ Site::money($i->price) }}</s>@endif
        @if($i instanceof App\Models\Service && $i->duration !== 'fixed')<small>per {{ $i->duration }}</small>@endif</span></span>
    </a></li>
@endforeach
</ul>
