<?php

namespace App\Http\Controllers\Api\Apps;

use App\Http\Controllers\Api\ApiController;
use App\Models\BikeBike;
use App\Models\BikeFavourite;
use App\Models\BikeRental;
use App\Models\User;
use App\Support\Present;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;

/** The Bike app (lib/Bike). Its JSON calls every bike a "car". */
class BikeController extends ApiController
{
    private const MAX_DAYS = 90;

    public function index()
    {
        return $this->visible()->limit(200)->get()->map($this->present(...));
    }

    public function search(Request $r)
    {
        $q = trim((string) ($r->validate(['search_query' => 'nullable|string|max:100'])['search_query'] ?? ''));
        $like = '%'.addcslashes($q, '%_\\').'%';
        $list = $this->visible()->when($q !== '', fn ($b) => $b->where(fn ($w) => $w->where('name', 'like', $like)->orWhere('model', 'like', $like)->orWhere('type', 'like', $like)))->limit(50)->get();

        // The screen shows `message` instead of the list, so it must be empty when there are results.
        return ['message' => $list->isEmpty() ? 'No bikes found' : null, 'data' => $list->map($this->present(...))];
    }

    public function show(int $id)
    {
        return $this->present($this->visible()->findOrFail($id));
    }

    /** All form fields arrive as text. The owner is the signed-in user, whatever the form says. */
    public function store(Request $r)
    {
        $d = $r->validate([
            'car_name' => 'required|string|max:100', 'car_model' => 'nullable|string|max:100', 'car_type' => 'nullable|string|max:50',
            'sit_number' => 'nullable|integer|min:1|max:10', 'car_color' => 'nullable|string|max:50', 'car_buy_date' => 'nullable|string|max:50',
            'car_details' => 'nullable|string|max:2000', 'car_number' => 'nullable|string|max:50', 'rent_price' => 'required|integer|min:1|max:1000000',
            'car_owner_name' => 'nullable|string|max:100',
        ]);
        $me = $this->maybeUser();
        $b = BikeBike::create([
            'owner_id' => $me->id, 'name' => $d['car_name'], 'model' => $d['car_model'] ?? null, 'type' => $d['car_type'] ?? null, 'seats' => $d['sit_number'] ?? 1,
            'color' => $d['car_color'] ?? null, 'buy_date' => $d['car_buy_date'] ?? null, 'details' => $d['car_details'] ?? null, 'number' => $d['car_number'] ?? null,
            'rent_price' => $d['rent_price'], 'owner_name' => $d['car_owner_name'] ?? $me->name,
        ]);

        // This one answer holds the numbers as text.
        return $this->ok('Bike added successfully', ['data' => ['sit_number' => (string) $b->seats, 'rent_price' => (string) $b->rent_price, 'owner_id' => (string) $b->owner_id] + $this->present($b)]);
    }

    /**
     * The screen has one field, "Rental (only Days)", and sends it as rental_start_date: a number of days from today.
     * A real start date (with an optional end date) works too. The renter pays the owner at pick-up; the app shows no payment step.
     */
    public function rent(Request $r)
    {
        $d = $r->validate(['bike_id' => 'required|integer', 'rental_start_date' => 'required|string|max:30', 'rental_end_date' => 'nullable|date']);
        $start = trim($d['rental_start_date']);
        if (ctype_digit($start)) {
            abort_if((int) $start < 1 || (int) $start > self::MAX_DAYS, 422, 'Please choose 1 to '.self::MAX_DAYS.' days');
            $from = today();
            $to = today()->addDays((int) $start - 1);
        } else {
            $r->validate(['rental_start_date' => 'date']);
            $from = Carbon::parse($start)->startOfDay();
            $to = isset($d['rental_end_date']) ? Carbon::parse($d['rental_end_date'])->startOfDay() : $from->copy();
            abort_if($from->lt(today()) || $to->lt($from) || $from->diffInDays($to) >= self::MAX_DAYS || $from->gt(today()->addYear()), 422, 'Please choose other dates');
        }
        $days = (int) $from->diffInDays($to) + 1;
        $me = $this->maybeUser();

        $rental = DB::transaction(function () use ($d, $from, $to, $days, $me) {
            // Locked, so two people cannot take the same days at the same moment.
            $bike = BikeBike::where('is_active', true)->lockForUpdate()->findOrFail($d['bike_id']);
            abort_if($bike->owner_id === $me->id, 400, 'This is your own bike');
            abort_if($bike->rentals()->busy($from->toDateString(), $to->toDateString())->exists(), 409, 'This bike is already rented for these days');

            return $bike->rentals()->create(['user_id' => $me->id, 'starts_on' => $from, 'ends_on' => $to, 'daily_price' => $bike->rent_price, 'total' => $days * $bike->rent_price]);
        });

        return $this->ok("Bike rented for {$days} ".($days === 1 ? 'day' : 'days').". Pay {$rental->total} at pick-up", ['rental' => ['bike_id' => (string) $rental->bike_id, 'user_id' => (string) $rental->user_id] + $this->rental($rental)]);
    }

    /** The number in the address is ignored: you only see your own rentals. */
    public function rented()
    {
        $list = BikeRental::where('user_id', $this->maybeUser()->id)->where('status', '!=', 'cancelled')->with('bike')->latest('id')->limit(200)->get();

        return ['rented_bikes' => $list->map(fn ($x) => $this->rental($x) + ['bike' => $this->present($x->bike)])];
    }

    public function toggleFavourite(Request $r)
    {
        $id = BikeBike::where('is_active', true)->findOrFail($r->validate(['bike_id' => 'required|integer'])['bike_id'])->id;
        $key = ['user_id' => $this->maybeUser()->id, 'bike_id' => $id];
        if (BikeFavourite::where($key)->delete()) {
            return $this->ok('Removed from favorites');
        }
        $f = BikeFavourite::firstOrCreate($key);

        return $this->ok('Added to favorites', ['favorite' => ['id' => $f->id, 'user_id' => (string) $f->user_id, 'bike_id' => (string) $f->bike_id] + $this->times($f)]);
    }

    public function favourites()
    {
        $me = $this->maybeUser();
        $list = BikeFavourite::where('user_id', $me->id)->whereHas('bike', fn ($q) => $q->where('is_active', true))->with('bike')->latest('id')->limit(200)->get();

        return [
            'user_id' => ['id' => $me->id, 'name' => $me->name, 'email' => (string) $me->email, 'phone' => (string) $me->phone, 'commission' => 0, 'is_active' => 1, 'type' => (string) $me->type],
            'total_favorites' => $list->count(),
            'favorites' => $list->map(fn ($f) => ['id' => $f->id, 'user_id' => $f->user_id, 'bike_id' => $f->bike_id, 'bike' => $this->present($f->bike)] + $this->times($f)),
        ];
    }

    /** The signed-in, active user, on addresses that Bike shares with Carlink (see SharedRentalController). */
    public function signedIn(): User
    {
        $me = $this->maybeUser();
        abort_unless($me && $me->is_active, 401, 'Please sign in first');

        return $me;
    }

    private function visible()
    {
        $today = today()->toDateString();

        return BikeBike::where('is_active', true)->withExists(['rentals as is_rented' => fn ($q) => $q->busy($today, $today)])->latest('id');
    }

    private function present(BikeBike $b): array
    {
        return [
            'id' => $b->id, 'car_name' => $b->name, 'car_model' => (string) $b->model, 'car_type' => (string) $b->type, 'sit_number' => $b->seats, 'car_color' => (string) $b->color,
            'car_buy_date' => (string) $b->buy_date, 'car_details' => (string) $b->details, 'car_number' => (string) $b->number, 'rent_price' => $b->rent_price,
            'car_owner_name' => (string) $b->owner_name, 'owner_id' => $b->owner_id,
            'rentor_id' => null, // Three of the app's models accept nothing but null here.
            'car_pic' => Present::image($b->photo), 'rent_status' => (int) $b->is_rented,
        ] + $this->times($b);
    }

    private function rental(BikeRental $x): array
    {
        return ['id' => $x->id, 'bike_id' => $x->bike_id, 'user_id' => $x->user_id, 'rental_start_date' => $x->starts_on->toDateString(), 'rental_end_date' => $x->ends_on->toDateString()] + $this->times($x);
    }

    private function times($m): array
    {
        return ['created_at' => $m->created_at->toISOString(), 'updated_at' => $m->updated_at->toISOString()];
    }
}
