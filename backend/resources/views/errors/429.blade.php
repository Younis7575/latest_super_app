@extends('layout', ['bare' => false])
@section('title', 'That was too fast')
@section('body')
<div class="narrow"><h1>That was too fast</h1><p>Please wait a minute and try again.</p><p><a class="button" href="{{ url('/') }}">Go to the first page</a></p></div>
@endsection
