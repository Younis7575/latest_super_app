@extends('layout', ['bare' => false])
@section('title', 'This page was open for too long')
@section('body')
<div class="narrow"><h1>This page was open for too long</h1><p>Please go back, load the page again and repeat the last step.</p><p><a class="button" href="{{ url('/') }}">Go to the first page</a></p></div>
@endsection
