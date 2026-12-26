@extends('layout', ['bare' => true])
@section('title', 'Join us')
@section('body')
<h1>Join us</h1>
<p><a class="tab" href="#driver">Driver</a><a class="tab" href="#vendor">Vendor</a></p>
<form>
    <label>Your name<input name="name" required maxlength="255" autocomplete="name"></label>
    <label>Email<input name="email" type="email" required autocomplete="email"></label>
    <label>Phone, with country code<input name="phone" type="tel" required placeholder="+92..." autocomplete="tel"></label>
    <label>Password<input name="password" type="password" required minlength="6" autocomplete="new-password"></label>
    <fieldset data-for="driver" style="border:0;padding:0">
        <label>Work<select name="driver_type"><option value="regular">Delivery</option><option value="taxi">Taxi</option></select></label>
        <div id="taxi">
            <label>Vehicle type<select name="vehicle_type_id">@foreach($vehicleTypes as $t)<option value="{{ $t->id }}">{{ $t->name }}</option>@endforeach</select></label>
            <label>Car<select name="car_model_id">@foreach($carModels as $m)<option value="{{ $m->id }}">{{ $m->carMake?->name }} {{ $m->name }}</option>@endforeach</select></label>
            <label>Number plate<input name="reg_no" required maxlength="50"></label>
            <label>Colour<input name="color" required maxlength="50"></label>
        </div>
    </fieldset>
    <fieldset data-for="vendor" style="border:0;padding:0">
        <label>Shop name<input name="vendor_name" required maxlength="255"></label>
        <label>Shop type<select name="vendor_type_id">@foreach($vendorTypes as $t)<option value="{{ $t->id }}">{{ $t->name }}</option>@endforeach</select></label>
        <label>Shop email<input name="vendor_email" type="email" required></label>
        <label>Shop phone<input name="vendor_phone" type="tel" required></label>
        <label>Address<input name="address" maxlength="255"></label>
    </fieldset>
    <label>Documents (pictures or PDF)<input name="documents[]" type="file" multiple accept=".jpg,.jpeg,.png,.webp,.pdf"></label>
    <p id="result" role="status"></p>
    <button>Register</button>
</form>
<script>
const form = document.forms[0], result = document.getElementById('result'), taxi = document.getElementById('taxi');
const kind = () => location.hash === '#vendor' ? 'vendor' : 'driver';
function show() {
    document.querySelectorAll('.tab').forEach(t => t.classList.toggle('on', t.hash === '#' + kind()));
    form.querySelectorAll('fieldset').forEach(f => f.hidden = f.disabled = f.dataset.for !== kind());
    taxi.hidden = form.driver_type.value !== 'taxi';
    taxi.querySelectorAll('input,select').forEach(i => i.disabled = taxi.hidden);
}
addEventListener('hashchange', show); form.driver_type.addEventListener('change', show); show();
form.addEventListener('submit', async e => {
    e.preventDefault();
    const button = form.querySelector('button'); button.disabled = true; result.textContent = 'Sending...';
    const data = new FormData(form);
    if (![...data.getAll('documents[]')].some(f => f.size)) data.delete('documents[]');
    try {
        const r = await fetch(`/api/${kind()}/register`, {method: 'POST', body: data, headers: {Accept: 'application/json'}});
        const body = await r.json().catch(() => ({}));
        result.textContent = body.message || (r.ok ? 'Registered' : 'Something went wrong');
        if (r.ok) form.reset(), show();
    } catch { result.textContent = 'No connection. Please try again.'; }
    button.disabled = false;
});
</script>
@endsection
