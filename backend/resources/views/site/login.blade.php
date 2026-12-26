@extends('layout')
@section('title', 'Sign in')
@section('body')
<div class="narrow">
<h1>Sign in</h1>
<p>Use the same email and password as in the app.</p>
<form class="stack" data-send="{{ url('login') }}" data-method="POST">
    <label>Email or phone<input name="email" required autocomplete="username"></label>
    <label>Password<input name="password" type="password" required autocomplete="current-password"></label>
    <p class="answer" role="status"></p>
    <button>Sign in</button>
</form>
<p>New here? <a href="{{ url('signup') }}">Create an account</a></p>
</div>
@endsection
