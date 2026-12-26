@extends('layout', ['bare' => true])
@section('title', $item->name)
@section('body')
@if($photo)<p><img class="photo" src="{{ $photo }}" alt=""></p>@endif
<h1>{{ $item->name }}</h1>
<p>{{ str(strip_tags((string) $item->description))->limit(400) }}</p>
@if($link)<p><a class="button" href="{{ $link }}">See it on the website</a></p>@endif
<p>Open this link on a phone with the {{ config('app.name') }} app to see it there.</p>
@endsection
