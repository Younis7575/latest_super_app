@extends('layout')
@section('title', 'Questions and answers')
@section('body')
<div class="text"><h1>Questions and answers</h1>
@foreach($faqs as $f)<details class="more"><summary>{{ $f->title }}</summary><p>{{ strip_tags($f->body) }}</p></details>@endforeach
<p>Did you not find your question? <a href="{{ url('support') }}">Write to us</a></p></div>
@endsection
