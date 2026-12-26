<ul class="apps">
@foreach($types as $t)
    <li class="cut" data-name="{{ mb_strtolower($t->name.' '.$t->description) }}"><a href="{{ url('apps/'.$t->slug) }}">
        <img src="{{ App\Support\Site::photo($t->logo) }}" alt="" width="40" height="40" loading="lazy">
        <span><strong>{{ $t->name }}</strong><small>{{ $t->description }}</small></span>
    </a></li>
@endforeach
</ul>
