@extends('layout')
@section('title', 'Create an account')
@section('body')
<div class="narrow">
<h1>Create an account</h1>
<p>It works on the website and in the app.</p>
<form class="stack" data-send="{{ url('signup') }}" data-method="POST">
    <label>Your name<input name="name" required maxlength="255" autocomplete="name"></label>
    <label>Email<input name="email" type="email" required maxlength="255" autocomplete="email"></label>
    <label>Phone, with country code<input name="phone" type="tel" required maxlength="30" placeholder="+92..." autocomplete="tel"></label>
    <label>Password, at least 6 characters<input name="password" type="password" required minlength="6" autocomplete="new-password"></label>
    <label>Invitation code (if you have one)<input name="code" maxlength="50" autocomplete="off"></label>
    <p class="soft">By creating an account you agree to the <a href="{{ url('terms') }}">terms</a> and the <a href="{{ url('privacy') }}">privacy policy</a>.</p>
    <p class="answer" role="status"></p>
    <button>Create account</button>
</form>
<p>Already have one? <a href="{{ url('login') }}">Sign in</a></p>
</div>
@endsection
