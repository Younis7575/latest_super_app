@extends('layout', ['bare' => true])
@section('title', 'Something went wrong on our side')
@section('body')
<div class="narrow"><h1>Something went wrong on our side</h1><p>Please try again in a moment.</p><p><a class="button" href="{{ url('/') }}">Go to the first page</a></p></div>
@endsection
