@extends('layout', ['bare' => false])
@section('title', 'This page does not exist')
@section('body')
<div class="narrow"><h1>This page does not exist</h1><p>The address may be wrong, or the offer has ended.</p><p><a class="button" href="{{ url('/') }}">Go to the first page</a></p></div>
@endsection
