<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>{{ $page->title }}</title>
    <link rel="icon" href="{{ asset('img/favicon.png') }}">
    <style>body{font:16px/1.6 system-ui,sans-serif;max-width:44rem;margin:0 auto;padding:1.5rem;color:#222}img.logo{height:56px}</style>
</head>
<body>
    <img class="logo" src="{{ asset('img/logo.png') }}" alt="">
    <h1>{{ $page->title }}</h1>
    {!! str($page->body)->sanitizeHtml() !!}
</body>
</html>
