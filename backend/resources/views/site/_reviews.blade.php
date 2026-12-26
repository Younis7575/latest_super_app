@if($reviews->isNotEmpty())
<section><h2>What customers say</h2>
<ul class="reviews">@foreach($reviews as $x)<li><strong>{{ $x->user->name }}</strong> <small>{{ $x->rating }} of 5</small><p>{{ $x->review }}</p></li>@endforeach</ul></section>
@endif
