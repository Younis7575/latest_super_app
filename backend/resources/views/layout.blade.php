<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>@yield('title')</title>
    <link rel="icon" href="{{ asset('img/favicon.png') }}">
    <style>
        body{font:16px/1.6 system-ui,sans-serif;max-width:34rem;margin:0 auto;padding:1.5rem;color:#222}
        img.logo{height:56px} img.photo{width:100%;max-height:300px;object-fit:cover;border-radius:12px}
        label{display:block;margin:.9rem 0;font-weight:600} input,select{display:block;width:100%;box-sizing:border-box;margin-top:.25rem;padding:.7rem;border:1px solid #bbb;border-radius:8px;font:inherit}
        button,.tab{background:#C4009F;color:#fff;border:0;border-radius:8px;padding:.8rem 1.4rem;font:600 1rem system-ui;text-decoration:none;cursor:pointer}
        .tab{background:#eee;color:#222;margin-right:.5rem} .tab.on{background:#C4009F;color:#fff} #result{margin:1rem 0;font-weight:600} [hidden]{display:none!important}
    </style>
</head>
<body>
    <img class="logo" src="{{ asset('img/logo.png') }}" alt="{{ config('app.name') }}">
    @yield('body')
</body>
</html>
