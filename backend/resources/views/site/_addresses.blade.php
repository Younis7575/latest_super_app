<fieldset>
    <legend>Address</legend>
    @forelse($addresses as $a)
    <label class="pick"><input type="radio" name="delivery_address_id" value="{{ $a->id }}" @checked($loop->first)><span>{{ $a->name }}<small>{{ $a->address }}</small></span></label>
    @empty
    <p class="soft">You have no saved address yet. Please add one below.</p>
    @endforelse
</fieldset>
