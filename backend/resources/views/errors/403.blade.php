@extends('layout', ['bare' => false])
@section('title', 'This is not for your account')
@section('body')
<div class="narrow"><h1>This is not for your account</h1><p>Please sign in with another account.</p><p><a class="button" href="{{ url('/') }}">Go to the first page</a></p></div>
@endsection
