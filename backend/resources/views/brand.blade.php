<span style="display:flex;align-items:center;gap:.6rem;height:100%">
    <img src="{{ asset('img/logo.png') }}" alt="" style="height:2.5rem;width:2.5rem;border-radius:.5rem">
    <strong style="font-size:1.05rem">{{ \App\Models\Setting::get('app_name', 'Super App') }}</strong>
</span>
