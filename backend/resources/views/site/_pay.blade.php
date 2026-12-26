{{-- Payment, voucher and note, for a basket and for a booking. --}}
<fieldset>
    <legend>Payment</legend>
    @foreach($methods as $m)
    <label class="pick"><input type="radio" name="payment_method_id" value="{{ $m->id }}" @checked($loop->first) required><span>{{ $m->name }}</span>@if($m->slug === 'wallet')<small>You have {{ App\Support\Site::money($balance) }}</small>@endif</label>
    @endforeach
</fieldset>
<label>Voucher code<input name="coupon_code" maxlength="50" autocomplete="off"></label>
<label>Note<textarea name="note" rows="2" maxlength="1000"></textarea></label>
<dl class="bill" aria-live="polite"></dl>
<p class="answer" role="status"></p>
