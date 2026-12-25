<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Pay for your appointment</title>
    <link rel="icon" href="{{ asset('img/favicon.png') }}">
    <style>body{font:16px/1.6 system-ui,sans-serif;max-width:30rem;margin:0 auto;padding:1.5rem;color:#222}img.logo{height:56px}button,a.no{display:block;box-sizing:border-box;width:100%;padding:.9rem;margin-top:1rem;border:0;border-radius:.5rem;font:inherit;text-align:center;text-decoration:none}button{background:#0f766e;color:#fff}a.no{background:#eee;color:#222}.note{background:#fef3c7;padding:.75rem;border-radius:.5rem}</style>
</head>
<body>
    <img class="logo" src="{{ asset('img/logo.png') }}" alt="">
    @if ($message)
        <p class="note">{{ $message }}</p>
    @endif
    @if ($appointment)
        <h1>Appointment</h1>
        <p>{{ $appointment->doctor->user->name }}<br>{{ $appointment->date->format('d M Y') }}, {{ $time }}</p>
        <p><strong>{{ \App\Models\Setting::get('currency', '$') }}{{ number_format($appointment->fee, 2) }}</strong> from your Super App wallet</p>
        @if ($open)
            <form method="post" action="{{ request()->fullUrl() }}"><button>Pay from wallet</button></form>
        @endif
        <a class="no" href="{{ url('api/payment_failed') }}">Cancel</a>
    @endif
</body>
</html>
