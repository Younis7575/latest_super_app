@extends('layout', ['bare' => $bare])
@section('title', $page->title)
@section('body')
<article class="text">
    <h1>{{ $page->title }}</h1>
    @if($page->written() || ! $form){!! $page->text() !!}@endif
    @if($form)
        <h2>Write to us</h2>
        <form class="stack" data-send="{{ url('contact') }}" data-method="POST" data-done="clear">
            @if($u = App\Support\Site::customer())
                <p class="soft">Signed in as {{ $u->name }}, {{ $u->email }}</p>
            @else
                <label>Your name<input name="name" required maxlength="255" autocomplete="name"></label>
                <label>Email<input name="email" type="email" required maxlength="255" autocomplete="email"></label>
                <label>Phone (if you want a call)<input name="phone" type="tel" maxlength="30" autocomplete="tel"></label>
            @endif
            <label class="trap" aria-hidden="true">Homepage<input name="homepage" tabindex="-1" autocomplete="off"></label>
            <label>Message<textarea name="message" rows="6" required minlength="5" maxlength="5000"></textarea></label>
            <input type="hidden" name="source" value="{{ $bare ? 'app' : 'website' }}">
            <p class="answer" role="status"></p>
            <button>Send message</button>
        </form>
    @endif
</article>
@endsection
