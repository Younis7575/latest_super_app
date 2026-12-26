<ul class="cards">
@foreach($shops as $s)
    <li class="cut"><a class="card" href="{{ url('shops/'.$s->id) }}">
        <img src="{{ App\Support\Site::photo($s->feature_image ?: $s->logo) }}" alt="" loading="lazy">
        <span class="in"><strong>{{ $s->name }}</strong>
        <small>{{ $s->vendorType->name }}@if($s->reviews_count), {{ number_format($s->reviews_avg_rating, 1) }} of 5 ({{ $s->reviews_count }})@endif</small>
        @unless($s->is_open)<em>Closed at the moment</em>@endunless</span>
    </a></li>
@endforeach
</ul>
