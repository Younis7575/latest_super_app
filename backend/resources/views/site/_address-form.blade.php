<form class="stack" data-send="{{ url('account/addresses') }}" data-method="POST" data-done="reload" data-place>
    <label>Name of the address<input name="name" required maxlength="255" placeholder="Home"></label>
    <label>Find the place<input name="address" required maxlength="255" autocomplete="off" placeholder="Street, area or a known place" role="combobox" aria-expanded="false" aria-controls="places"></label>
    <ul class="places" id="places" role="listbox" hidden></ul>
    <button type="button" class="quiet" data-here>Use my position</button>
    <label>House, floor, door<input name="description" maxlength="255"></label>
    <input type="hidden" name="latitude"><input type="hidden" name="longitude"><input type="hidden" name="city"><input type="hidden" name="state"><input type="hidden" name="country">
    <p class="answer" role="status"></p>
    <button>Save address</button>
</form>
