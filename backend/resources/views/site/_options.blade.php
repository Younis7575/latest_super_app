@foreach($groups as $g)
<fieldset>
    <legend>{{ $g->name }} <small>{{ $g->required ? 'please choose' : 'if you like' }}</small></legend>
    @foreach($g->options as $o)
    <label class="pick"><input type="{{ $g->multiple || ! $g->required ? 'checkbox' : 'radio' }}" name="options[{{ $g->id }}]" value="{{ $o->id }}" @checked(! $g->multiple && $g->required && $loop->first)>
        <span>{{ $o->name }}</span>@if($o->price > 0)<small>{{ App\Support\Site::money($o->price) }}</small>@endif</label>
    @endforeach
</fieldset>
@endforeach
