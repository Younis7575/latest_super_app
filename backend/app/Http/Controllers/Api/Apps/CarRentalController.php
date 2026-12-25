<?php

namespace App\Http\Controllers\Api\Apps;

use App\Http\Controllers\Api\ApiController;
use App\Models\CarRentalBanner;
use App\Models\CarRentalBooking;
use App\Models\CarRentalBrand;
use App\Models\CarRentalCar;
use App\Models\CarRentalCity;
use App\Models\CarRentalCoupon;
use App\Models\CarRentalFacility;
use App\Models\CarRentalFavourite;
use App\Models\CarRentalNotice;
use App\Models\CarRentalPayout;
use App\Models\CarRentalType;
use App\Models\Faq;
use App\Models\Page;
use App\Models\Setting;
use App\Models\User;
use App\Services\WalletService;
use Illuminate\Database\Eloquent\ModelNotFoundException;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpKernel\Exception\HttpExceptionInterface;

/**
 * Carlink (lib/carlink) and vehicle rental (lib/bike_rental): the same screens with two sets of addresses.
 * Nearly every value is text in the app's models, also ids and amounts.
 * The `uid` in each request is ignored: the login token says who is asking.
 */
class CarRentalController extends ApiController
{
    private const MAX_PHOTOS = 10;

    private const PHOTO = 'image|mimes:jpg,jpeg,png,webp|max:8192';

    private const MAX_DAYS = 90;

    /** Lists of pictures travel as one text, split by this. */
    private const GLUE = '$;';

    /**
     * The screens read ResponseMsg only from an answer with status 200; after any other status they hang on a spinner.
     * So "no" is also a 200, with Result "false" and the real code in ResponseCode.
     */
    public function callAction($method, $parameters)
    {
        try {
            return $this->{$method}(...array_values($parameters));
        } catch (ValidationException $e) {
            return $this->no(422, $e->validator->errors()->first());
        } catch (ModelNotFoundException) {
            return $this->no(404, 'Not found');
        } catch (HttpExceptionInterface $e) {
            return $this->no($e->getStatusCode(), $e->getMessage() ?: 'Something went wrong');
        }
    }

    // ---- lists everybody may see ----

    public function home(Request $r)
    {
        $me = $this->maybeUser();
        $cars = $this->offers($r)->with('type')->latest('id')->limit(30)->get();
        $featured = $cars->where('is_featured', true)->take(10);

        return $this->yes('Home', [
            'banner' => CarRentalBanner::where('is_active', true)->latest('id')->get()->map(fn ($b) => ['id' => (string) $b->id, 'img' => $this->pic($b->image)]),
            'is_block' => $me && ! $me->is_active ? '1' : '0', 'tax' => (string) $this->taxPercent(), 'currency' => $this->currency(),
            'cartypelist' => $this->options(CarRentalType::class), 'carbrandlist' => $this->options(CarRentalBrand::class),
            'FeatureCar' => $this->cars($r, $featured), 'Recommend_car' => $cars->map(fn ($c) => ['car_img' => $this->pics($c->images)] + $this->car($c, $r))->values(),
            // Uid 0 means "admin without an account" to these screens, and their admin log-out button wipes the whole app's storage.
            'show_add_car' => $me && (string) $r->input('uid') !== '0' ? '1' : '0',
        ]);
    }

    public function featured(Request $r)
    {
        return $this->yes('Cars', $this->money() + ['FeatureCar' => $this->cars($r, $this->offers($r)->where('is_featured', true)->with('type')->latest('id')->limit(100)->get())]);
    }

    public function popular(Request $r)
    {
        $list = $this->offers($r)->with('type')->withCount('bookings')->orderByDesc('bookings_count')->latest('id')->limit(100)->get();

        return $this->yes('Cars', $this->money() + ['Recommend_car' => $this->cars($r, $list)]);
    }

    public function byType(Request $r)
    {
        return $this->yes('Cars', ['FeatureCar' => $this->cars($r, $this->offers($r)->where('type_id', (int) $r->input('type_id'))->with('type')->latest('id')->limit(100)->get())]);
    }

    public function byBrand(Request $r)
    {
        return $this->yes('Cars', ['FeatureCar' => $this->cars($r, $this->offers($r)->where('brand_id', (int) $r->input('brand_id'))->with('type')->latest('id')->limit(100)->get())]);
    }

    public function explore(Request $r)
    {
        return $this->yes('Cars', ['FeatureCar' => $this->cars($r, $this->offers($r)->with('type')->latest('id')->limit(100)->get())->sortBy(fn ($c) => (float) $c['car_distance'])->values()]);
    }

    public function show(Request $r)
    {
        $me = $this->maybeUser();
        $id = (int) $r->input('car_id');
        // An owner may look at a car that is not published yet.
        $c = $this->rated()->where(fn ($q) => $q->onOffer()->when($me, fn ($w) => $w->orWhere(fn ($o) => $o->managedBy($me))))->with(['type', 'brand'])->findOrFail($id);
        $facilities = CarRentalFacility::whereIn('id', $c->facility_ids ?? [])->get();

        return $this->yes('Car', [
            'carinfo' => [
                'type_id' => (string) $c->type_id, 'city_id' => (string) $c->city_id, 'brand_id' => (string) $c->brand_id, 'min_hrs' => (string) $c->min_hours,
                'car_img' => $this->pics($c->images), 'total_km' => (string) $c->total_km, 'car_desc' => (string) $c->description,
                // Two texts that the app splits by comma and shows side by side; an empty one would still draw a row.
                'car_facility' => $facilities->map(fn ($f) => str_replace(',', ' ', $f->title))->join(',') ?: 'Basic equipment',
                'facility_img' => $facilities->map(fn ($f) => $this->pic($f->image))->join(',') ?: $this->pic(null),
                'car_type_img' => $this->pic($c->type->image), 'car_brand_title' => $c->brand->title, 'car_brand_img' => $this->pic($c->brand->image),
                'car_rent_price_driver' => $this->amount($c->price_with_driver), 'car_ac' => $c->has_ac ? '1' : '0',
                'IS_FAVOURITE' => (int) ($me && CarRentalFavourite::where(['user_id' => $me->id, 'car_id' => $c->id])->exists()),
            ] + $this->car($c, $r),
            'Gallery_images' => $this->pics($c->gallery, false),
        ]);
    }

    public function reviews(Request $r)
    {
        $list = CarRentalBooking::where('car_id', (int) $r->input('car_id'))->whereNotNull('rating')->with('user')->latest('reviewed_at')->limit(100)->get();

        return $this->yes('Reviews', ['reviewdata' => $list->map(fn ($b) => [
            'user_img' => $b->user->photo ? $this->pic($b->user->photo) : '', 'user_title' => $b->user->name, 'user_rate' => (string) $b->rating,
            'review_date' => $b->reviewed_at->toDateString(), 'user_desc' => (string) $b->review,
        ])]);
    }

    public function bookedDates(Request $r)
    {
        $list = CarRentalBooking::where('car_id', (int) $r->input('car_id'))->busy(now(), now()->addYears(2))->orderBy('pickup_at')->get();

        return $this->yes('Booked dates', ['bookeddate' => $list->map(fn ($b) => ['pickup_date' => $b->pickup_at->toDateString(), 'return_date' => $b->return_at->toDateString()])]);
    }

    public function cities()
    {
        return $this->yes('Cities', ['citylist' => CarRentalCity::where('is_active', true)->orderBy('title')->get()->map(fn ($c) => ['id' => (string) $c->id, 'title' => $c->title])]);
    }

    public function types()
    {
        return $this->yes('Car types', ['cartypelist' => $this->options(CarRentalType::class)]);
    }

    public function brands()
    {
        return $this->yes('Car brands', ['carbrandlist' => $this->options(CarRentalBrand::class)]);
    }

    public function facilities()
    {
        return $this->yes('Facilities', ['facilitylist' => $this->options(CarRentalFacility::class)]);
    }

    public function pages()
    {
        return $this->yes('Pages', ['pagelist' => Page::orderBy('id')->get()->map(fn ($p) => ['title' => $p->title, 'description' => (string) $p->body])]);
    }

    public function faqs()
    {
        return $this->yes('Questions', ['FaqData' => Faq::where('is_active', true)->where('type', 'customer')->get()->map(fn ($f) => ['id' => (string) $f->id, 'question' => $f->title, 'answer' => $f->body, 'status' => '1'])]);
    }

    /** There is no online payment company. The booking screen reads the first entry, so the list may not be empty. */
    public function paymentMethods()
    {
        return $this->yes('Payment methods', ['paymentdata' => [[
            'id' => '1', 'title' => 'Pay at pick-up', 'subtitle' => 'Pay the owner when you collect the car', 'img' => $this->pic('carrental/demo/cr-pay.png'), 'attributes' => '', 'status' => '1', 'p_show' => '1',
        ]]]);
    }

    // ---- favourites ----

    public function favourites(Request $r)
    {
        $me = $this->maybeUser();
        $ids = $me ? CarRentalFavourite::where('user_id', $me->id)->latest('id')->limit(200)->pluck('car_id') : collect();

        return $this->yes('Favorites', ['FeatureCar' => $this->cars($r, $this->rated()->onOffer()->whereIn('id', $ids)->with('type')->get())]);
    }

    public function toggleFavourite(Request $r)
    {
        $me = $this->me();
        $key = ['user_id' => $me->id, 'car_id' => CarRentalCar::onOffer()->findOrFail((int) $r->input('car_id'))->id];
        if (CarRentalFavourite::where($key)->delete()) {
            return $this->yes('Removed from favorites');
        }
        CarRentalFavourite::firstOrCreate($key);

        return $this->yes('Added to favorites');
    }

    // ---- booking ----

    public function coupons()
    {
        $me = $this->maybeUser();
        $used = $me ? $this->usedCoupons($me) : collect();
        $list = CarRentalCoupon::where('is_active', true)->whereDate('expires_on', '>=', today())->whereNotIn('id', $used)->get();

        return $this->yes('Coupons', ['couponlist' => $list->map(fn ($c) => [
            'id' => (string) $c->id, 'coupon_img' => $this->pic($c->image), 'expire_date' => $c->expires_on->toDateString(), 'c_desc' => (string) $c->description,
            'coupon_val' => $this->amount($c->amount), 'coupon_code' => $c->code, 'coupon_title' => $c->title, 'coupon_subtitle' => (string) $c->subtitle, 'min_amt' => (string) $c->min_amount,
        ])]);
    }

    public function checkCoupon(Request $r)
    {
        $this->coupon($this->me(), (int) $r->input('cid'));

        return $this->yes('Coupon applied');
    }

    /**
     * Prices, tax, coupon and total are worked out here; the amounts in the request are not used, with one exception:
     * `wall_amt` is what the customer agreed to pay from the wallet, so never more than that is taken.
     * The rest is paid to the owner at pick-up.
     */
    public function book(Request $r)
    {
        $me = $this->me();
        $d = $r->validate([
            'car_id' => 'required|integer', 'pickup_date' => 'required|date_format:Y-m-d', 'return_date' => 'required|date_format:Y-m-d',
            'pickup_time' => ['required', 'regex:/^\d{1,2}:\d{1,2}(:\d{1,2})?$/'], 'return_time' => ['required', 'regex:/^\d{1,2}:\d{1,2}(:\d{1,2})?$/'],
            'book_type' => 'required|in:With,Without', 'cou_id' => 'nullable|integer', 'cou_amt' => 'nullable|numeric|min:0', 'wall_amt' => 'nullable|numeric|min:0',
        ]);
        $from = $this->moment($d['pickup_date'], $d['pickup_time']);
        $to = $this->moment($d['return_date'], $d['return_time']);
        // The phone may be in another time zone, hence a day of slack.
        abort_if($from->lt(now()->subDay()) || $from->gt(now()->addYear()), 422, 'Please choose another pick-up date');
        abort_if($to->lte($from), 422, 'The return must be after the pick-up');
        abort_if($from->diffInDays($to) > self::MAX_DAYS, 422, 'A booking can be '.self::MAX_DAYS.' days at most');

        $b = DB::transaction(function () use ($me, $d, $from, $to) {
            // Locked, so two customers cannot take the same time at the same moment.
            $car = CarRentalCar::onOffer()->lockForUpdate()->findOrFail($d['car_id']);
            abort_if($car->owner_id === $me->id, 400, 'This is your own car');
            abort_if($car->bookings()->busy($from, $to)->exists(), 409, 'This car is already booked for these dates');

            $driver = $d['book_type'] === 'With';
            abort_if($driver && $car->price_with_driver <= 0, 400, 'This car is not offered with a driver');
            // Same counting as on the booking screen: whole hours, or started days.
            $units = $car->per_hour ? (int) floor($from->diffInMinutes($to) / 60) : (int) floor($from->diffInDays($to)) + 1;
            abort_if($car->per_hour && $units < max(1, $car->min_hours), 400, 'The shortest booking is '.max(1, $car->min_hours).' hours');

            $price = $driver ? $car->price_with_driver : $car->price;
            $subtotal = round($price * $units, 2);
            $percent = $this->taxPercent();
            $tax = round($subtotal * $percent / 100, 2);
            // Without a coupon the app still sends some coupon number, but with amount 0.
            $coupon = ($d['cou_amt'] ?? 0) > 0 ? $this->coupon($me, (int) ($d['cou_id'] ?? 0), $subtotal + $tax, true) : null;
            $discount = $coupon ? min($coupon->amount, $subtotal + $tax) : 0;
            $total = round($subtotal + $tax - $discount, 2);
            $wallet = min(round((float) ($d['wall_amt'] ?? 0), 2), $total);

            $b = $car->bookings()->create([
                'user_id' => $me->id, 'coupon_id' => $coupon?->id, 'pickup_at' => $from, 'return_at' => $to, 'with_driver' => $driver, 'per_hour' => $car->per_hour, 'units' => $units,
                'price' => $price, 'subtotal' => $subtotal, 'tax_percent' => $percent, 'tax' => $tax, 'discount' => $discount, 'wallet_amount' => $wallet, 'due_amount' => round($total - $wallet, 2),
                'pickup_otp' => $this->otp(), 'drop_otp' => $this->otp(),
            ]);
            if ($wallet > 0) {
                app(WalletService::class)->debit($me, $wallet, "Car booking #{$b->id}");
            }
            $this->tell($me->id, 'Booking sent', "{$car->title}, {$from->format('d M Y H:i')}. To pay at pick-up: {$this->currency()}{$this->amount($b->due_amount)}.");
            $this->tell($car->owner_id, 'New booking', "{$me->name} booked {$car->title} from {$from->format('d M Y H:i')}.");

            return $b;
        });

        return $this->yes($b->due_amount > 0 ? "Booked. Pay {$this->currency()}{$this->amount($b->due_amount)} at pick-up" : 'Booked and paid from your wallet');
    }

    public function myBookings(Request $r)
    {
        return $this->history($r, fn ($q, $me) => $q->where('user_id', $me->id));
    }

    public function myBooking(Request $r)
    {
        $b = $this->customerBooking($r);
        $owner = $b->car->owner;

        return $this->yes('Booking', ['book_details' => [[
            'owner_name' => $owner->name, 'owner_contact' => (string) $owner->phone, 'owner_img' => $owner->photo ? $this->pic($owner->photo) : '',
        ] + $this->booking($b)]]);
    }

    public function cancel(Request $r)
    {
        $d = $r->validate(['cancle_reason' => 'nullable|string|max:255']);
        $b = $this->customerBooking($r);
        $b->cancel($d['cancle_reason'] ?? 'Cancelled by the customer');
        $this->tell($b->car->owner_id, 'Booking cancelled', "{$b->car->title}, {$b->pickup_at->format('d M Y H:i')}.");

        return $this->yes($b->wallet_amount > 0 ? 'Cancelled. The money is back in your wallet' : 'Cancelled');
    }

    /** The owner reads the four digits from their own screen to the customer, who types them in. */
    public function verifyOtp(Request $r)
    {
        $d = $r->validate(['status' => 'required|in:Pickup,Drop', 'otp' => 'required|max:10']);
        $b = $this->customerBooking($r);
        [$field, $verified, $status] = $d['status'] === 'Pickup' ? ['pickup_otp', 'pickup_verified_at', 'Pending'] : ['drop_otp', 'drop_verified_at', 'Pick_up'];
        abort_if($b->status !== $status, 400, 'This booking can not be changed any more');
        $key = "carrental-otp:{$b->id}:{$field}";
        abort_if(RateLimiter::tooManyAttempts($key, 5), 429, 'Too many tries. Please wait ten minutes');
        if (! hash_equals($b->$field, (string) $d['otp'])) {
            RateLimiter::hit($key, 600);
            abort(400, 'The code is not correct');
        }
        RateLimiter::clear($key);
        $b->update([$verified => now()]);

        return $this->yes('Code is correct');
    }

    /** Photos of the car before the trip: carint0.. inside, carext0.. outside. */
    public function pickup(Request $r)
    {
        $b = $this->customerBooking($r);
        abort_if($b->status !== 'Pending', 400, 'This booking can not be changed any more');
        abort_unless($b->pickup_verified_at, 400, 'Please enter the code from the owner first');
        $inside = $this->uploads($r, 'carint', 'carrental/trips');
        $outside = $this->uploads($r, 'carext', 'carrental/trips');
        abort_if(! $inside || ! $outside, 422, 'Please add photos of the inside and the outside');
        $b->advance('Pending', 'Pick_up', ['interior_photos' => $inside, 'exterior_photos' => $outside]);
        $this->tell($b->car->owner_id, 'Car picked up', "{$b->user->name} has {$b->car->title}.");

        return $this->yes('Have a good trip');
    }

    public function drop(Request $r)
    {
        $b = $this->customerBooking($r);
        abort_unless($b->drop_verified_at, 400, 'Please enter the code from the owner first');
        $b->advance('Pick_up', 'Drop');
        $this->tell($b->car->owner_id, 'Car returned', "Please check {$b->car->title} and complete the booking.");

        return $this->yes('Car returned');
    }

    /** The app also calls this by itself after pick-up and drop-off, without a text. Those calls do not count. */
    public function rate(Request $r)
    {
        $d = $r->validate(['total_rate' => 'required|numeric|min:1|max:5', 'rate_text' => 'required|string|max:1000']);
        $b = $this->customerBooking($r);
        abort_if(! in_array($b->status, ['Drop', 'Completed']), 400, 'You can review a car after the trip');
        $new = CarRentalBooking::whereKey($b->id)->whereNull('rating')->update(['rating' => (int) round($d['total_rate']), 'review' => $d['rate_text'], 'reviewed_at' => now()]);
        abort_if(! $new, 400, 'You have already reviewed this trip');

        return $this->yes('Thank you for your review');
    }

    // ---- car owners ----

    public function dashboard()
    {
        $me = $this->me();
        $mine = fn () => CarRentalBooking::whereHas('car', fn ($q) => $q->managedBy($me));
        $asked = CarRentalPayout::where('user_id', $me->id)->where('status', '!=', 'rejected')->sum('amount');
        // The order matters: the app opens a screen by position, and reads earnings from 3 and the smallest payout from 5.
        $rows = [
            ['My cars', (string) CarRentalCar::managedBy($me)->count(), 'cr-car'],
            ['Booked', (string) $mine()->whereIn('status', CarRentalBooking::OPEN)->count(), 'cr-calendar'],
            ['Past bookings', (string) $mine()->whereIn('status', CarRentalBooking::CLOSED)->count(), 'cr-done'],
            ['Earnings', $this->amount(CarRentalBooking::earningsOf($me)), 'cr-money'],
            ['Payouts', $this->amount($asked), 'cr-payout'],
            ['Smallest payout', $this->amount($this->minPayout()), 'cr-limit'],
        ];

        return $this->yes('Dashboard', ['report_data' => array_map(fn ($x) => ['title' => $x[0], 'report_data' => $x[1], 'url' => $this->pic("carrental/demo/{$x[2]}.png")], $rows), 'Currency' => $this->currency()]);
    }

    public function myCars()
    {
        $me = $this->maybeUser();
        $list = $me ? $this->rated()->managedBy($me)->with('type')->latest('id')->limit(200)->get() : collect();

        return $this->yes('Cars', ['mycarlist' => $list->map(fn ($c) => [
            'car_img' => implode(self::GLUE, $this->pics($c->images)), 'car_status' => $c->is_published ? '1' : '0', 'car_ac' => $c->has_ac ? '1' : '0',
            'driver_name' => (string) $c->driver_name, 'driver_mobile' => (string) $c->driver_mobile, 'car_facility' => implode(',', $c->facility_ids ?? []),
            'car_type' => (string) $c->type_id, 'car_brand' => (string) $c->brand_id, 'car_available' => (string) $c->city_id, 'min_hrs' => (string) $c->min_hours,
            'car_rent_price_driver' => $this->amount($c->price_with_driver), 'car_rent_price' => $this->amount($c->price), 'car_desc' => (string) $c->description, 'total_km' => (string) $c->total_km,
            'total_gallery' => count($c->gallery ?? []),
        ] + $this->car($c))]);
    }

    /** New car, or changes to one when `record_id` is sent. `car_rating` is ignored: ratings come from customers. */
    public function saveCar(Request $r)
    {
        $me = $this->me();
        $new = ! $r->filled('record_id');
        $car = $new ? new CarRentalCar(['owner_id' => $me->id]) : CarRentalCar::managedBy($me)->findOrFail((int) $r->input('record_id'));
        $active = fn ($table) => Rule::exists($table, 'id')->where('is_active', true);
        $d = $r->validate([
            'car_title' => 'required|string|max:100', 'car_number' => 'required|string|max:50', 'car_status' => 'required|in:0,1', 'total_seat' => 'required|integer|min:1|max:100',
            'car_ac' => 'nullable|string|max:5', 'driver_name' => 'nullable|string|max:100', 'driver_mobile' => 'nullable|string|max:30', 'car_gear' => 'required|in:0,1',
            'car_facility' => 'nullable|string|max:500', 'car_type' => ['required', 'integer', $active('carrental_types')], 'car_brand' => ['required', 'integer', $active('carrental_brands')],
            'car_available' => 'nullable|string|max:20', 'car_rent_price' => 'required|numeric|min:1|max:1000000', 'car_rent_price_driver' => 'nullable|numeric|min:0|max:1000000',
            'engine_hp' => 'nullable|string|max:20', 'price_type' => 'required|in:0,1', 'fuel_type' => 'required|integer|between:0,4', 'car_desc' => 'nullable|string|max:3000',
            'pick_address' => 'required|string|max:255', 'pick_lat' => 'required|numeric|between:-90,90', 'pick_lng' => 'required|numeric|between:-180,180',
            'total_km' => 'nullable|string|max:20', 'min_hrs' => 'nullable|integer|min:1|max:720', 'imlist' => 'nullable|string|max:5000',
        ]);
        // The app has no working city field: it sends nothing, or a fixed number.
        $city = CarRentalCity::where('is_active', true)->find((int) ($d['car_available'] ?? 0))?->id ?? $car->city_id ?? CarRentalCity::where('is_active', true)->value('id');
        abort_unless($city, 400, 'No city is set up yet');
        $kept = $new ? [] : $this->kept($car->images, $d['imlist'] ?? '');
        $images = $this->photos($r, 'carphoto', 'carrental/cars', $kept);

        $old = $car->images ?? [];
        $car->fill([
            'title' => $d['car_title'], 'number' => $d['car_number'], 'is_published' => $d['car_status'] === '1', 'seats' => $d['total_seat'], 'has_ac' => ($d['car_ac'] ?? '') === '1',
            'driver_name' => $d['driver_name'] ?? null, 'driver_mobile' => $d['driver_mobile'] ?? null, 'is_automatic' => $d['car_gear'] === '1',
            'facility_ids' => CarRentalFacility::whereIn('id', array_map('intval', explode(',', $d['car_facility'] ?? '')))->pluck('id')->all(),
            'type_id' => $d['car_type'], 'brand_id' => $d['car_brand'], 'city_id' => $city, 'price' => $d['car_rent_price'], 'price_with_driver' => $d['car_rent_price_driver'] ?? 0,
            'engine_hp' => $d['engine_hp'] ?? null, 'per_hour' => $d['price_type'] === '1', 'fuel' => $d['fuel_type'], 'description' => $d['car_desc'] ?? null,
            'address' => $d['pick_address'], 'lat' => $d['pick_lat'], 'lng' => $d['pick_lng'], 'total_km' => $d['total_km'] ?? null, 'min_hours' => $d['min_hrs'] ?? 1, 'images' => $images,
        ])->save();
        $this->forget(array_diff($old, $images));

        return $this->yes($new ? 'Car added' : 'Car saved');
    }

    /** One gallery per car, so the gallery has the number of the car. */
    public function gallery(Request $r)
    {
        $c = CarRentalCar::managedBy($this->me())->findOrFail((int) $r->input('car_id'));

        return $this->yes('Gallery', ['gallerylist' => $c->gallery ? [['id' => (string) $c->id, 'img' => implode(self::GLUE, $this->pics($c->gallery)), 'car_title' => $c->title]] : []]);
    }

    public function saveGallery(Request $r)
    {
        $c = CarRentalCar::managedBy($this->me())->findOrFail((int) $r->input('car_id'));
        $old = $c->gallery ?? [];
        // "Add" sends no list of pictures to keep, so it keeps all of them.
        $gallery = $this->photos($r, 'cargallery', 'carrental/cars', $r->has('imlist') ? $this->kept($old, (string) $r->input('imlist')) : $old);
        $c->update(['gallery' => $gallery]);
        $this->forget(array_diff($old, $gallery));

        return $this->yes('Gallery saved');
    }

    public function ownerBookings(Request $r)
    {
        return $this->history($r, fn ($q, $me) => $q->whereHas('car', fn ($c) => $c->managedBy($me)));
    }

    /** Shows the owner the code that the customer has to type in. */
    public function ownerBooking(Request $r)
    {
        $b = $this->ownedBooking($r);

        return $this->yes('Booking', ['book_details' => [[
            'customer_name' => $b->user->name, 'customer_contact' => (string) $b->user->phone, 'customer_img' => $b->user->photo ? $this->pic($b->user->photo) : '',
            'pick_otp' => $b->pickup_otp, 'drop_otp' => $b->drop_otp,
        ] + $this->booking($b)]]);
    }

    public function complete(Request $r)
    {
        $b = $this->ownedBooking($r);
        $b->advance('Drop', 'Completed');
        $this->tell($b->user_id, 'Booking completed', "Thank you for renting {$b->car->title}. You can leave a review now.");

        return $this->yes('Booking completed');
    }

    public function payouts()
    {
        $me = $this->maybeUser();
        $list = $me ? CarRentalPayout::where('user_id', $me->id)->latest('id')->limit(200)->get() : collect();

        return $this->yes('Payouts', ['Payoutlist' => $list->map(fn ($p) => [
            'payout_id' => (string) $p->id, 'amt' => $this->amount($p->amount), 'status' => $p->status,
            // The app puts ".../api//" in front of this one, not the host.
            'proof' => '../../'.$this->pic($p->proof), 'r_date' => $p->created_at->toDateString(), 'r_type' => $p->method, 'acc_number' => (string) $p->account_number,
            'bank_name' => (string) $p->bank_name, 'acc_name' => (string) $p->account_name, 'ifsc_code' => (string) $p->ifsc_code, 'upi_id' => (string) $p->upi_id, 'paypal_id' => (string) $p->paypal_id,
        ])]);
    }

    public function requestPayout(Request $r)
    {
        $me = $this->me();
        $d = $r->validate([
            'amt' => 'required|numeric|min:'.$this->minPayout().'|max:10000000', 'r_type' => 'required|in:UPI,BANK Transfer,Paypal',
            'acc_number' => 'required_if:r_type,BANK Transfer|nullable|string|max:60', 'bank_name' => 'required_if:r_type,BANK Transfer|nullable|string|max:100',
            'acc_name' => 'required_if:r_type,BANK Transfer|nullable|string|max:100', 'ifsc_code' => 'nullable|string|max:30',
            'upi_id' => 'required_if:r_type,UPI|nullable|string|max:100', 'paypal_id' => 'required_if:r_type,Paypal|nullable|email|max:100',
        ]);
        DB::transaction(function () use ($me, $d) {
            User::whereKey($me->id)->lockForUpdate()->first();
            $amount = round((float) $d['amt'], 2);
            abort_if($amount > CarRentalBooking::earningsOf($me), 400, 'You do not have enough earnings');
            CarRentalPayout::create([
                'user_id' => $me->id, 'amount' => $amount, 'method' => $d['r_type'], 'account_number' => $d['acc_number'] ?? null, 'bank_name' => $d['bank_name'] ?? null,
                'account_name' => $d['acc_name'] ?? null, 'ifsc_code' => $d['ifsc_code'] ?? null, 'upi_id' => $d['upi_id'] ?? null, 'paypal_id' => $d['paypal_id'] ?? null,
            ]);
        });

        return $this->yes('Payout requested');
    }

    // ---- account ----

    public function notices()
    {
        $me = $this->maybeUser();
        $list = $me ? CarRentalNotice::where('user_id', $me->id)->latest('id')->limit(100)->get() : collect();

        return $this->yes('Notifications', ['NotificationData' => $list->map(fn ($n) => [
            'id' => (string) $n->id, 'uid' => (string) $n->user_id, 'datetime' => $n->created_at->toDateTimeString(), 'title' => $n->title, 'description' => $n->description,
        ])]);
    }

    public function wallet()
    {
        $w = $this->maybeUser()?->wallet;

        return $this->yes('Wallet', ['wallet' => $this->amount($w?->balance ?? 0), 'Walletitem' => $w ? $w->transactions()->latest('id')->limit(100)->get()->map(fn ($t) => [
            'message' => (string) $t->reason, 'status' => $t->is_credit ? 'Credit' : 'Debit', 'amt' => $this->amount($t->amount),
        ]) : []]);
    }

    /** The app only says "I have paid". Without a payment company nobody can check that, so no money is added. */
    public function topUp()
    {
        abort(400, 'Online top-up is not set up yet. Please contact support to add money.');
    }

    public function referral()
    {
        $reward = Setting::get('enable_refer', '1') === '1' ? $this->amount(Setting::get('refer_amount', 0)) : '0';

        return $this->yes('Invite a friend', ['code' => (string) $this->me()->code, 'signupcredit' => '0', 'refercredit' => $reward]);
    }

    /** `password` confirms the change; it does not set a new password. That is done in the main app's profile. */
    public function saveProfile(Request $r)
    {
        $me = $this->me();
        $d = $r->validate(['name' => 'required|string|max:255', 'email' => ['required', 'email', 'max:255', Rule::unique('users')->ignore($me->id)], 'password' => 'required|string|max:255']);
        $key = "carrental-profile:{$me->id}";
        abort_if(RateLimiter::tooManyAttempts($key, 5), 429, 'Too many tries. Please wait ten minutes');
        if (! Hash::check($d['password'], $me->password)) {
            RateLimiter::hit($key, 600);
            abort(400, 'Please enter your current password to save');
        }
        $me->update(['name' => $d['name'], 'email' => $d['email']]);

        return $this->yes('Profile saved', ['UserLogin' => $this->account($me)]);
    }

    public function profilePhoto(Request $r)
    {
        $me = $this->me();
        $photo = base64_decode($r->validate(['img' => 'required|string|max:11000000'])['img'], true) ?: '';
        $ext = [IMAGETYPE_JPEG => 'jpg', IMAGETYPE_PNG => 'png', IMAGETYPE_WEBP => 'webp'][@getimagesizefromstring($photo)[2] ?? 0] ?? null;
        abort_unless($ext, 422, 'Please choose a JPG, PNG or WEBP picture');
        Storage::disk('public')->put($path = 'users/'.Str::uuid().'.'.$ext, $photo);
        $me->update(['photo' => $path]);

        return $this->yes('Photo saved', ['UserLogin' => $this->account($me)]);
    }

    /** This closes the account of the whole super app, so it needs the password, which this screen does not ask for. */
    public function deleteAccount()
    {
        abort(400, 'Please delete your account in the profile of the main app');
    }

    // ---- helpers ----

    private function yes(string $message, array $data = [])
    {
        return response()->json(['ResponseCode' => '200', 'Result' => 'true', 'ResponseMsg' => $message] + $data);
    }

    private function no(int $code, string $message)
    {
        return response()->json(['ResponseCode' => (string) $code, 'Result' => 'false', 'ResponseMsg' => $message]);
    }

    private function me(): User
    {
        $me = $this->maybeUser();
        abort_unless($me && $me->is_active, 401, 'Please sign in first');

        return $me;
    }

    /** With the average of the reviews. */
    private function rated()
    {
        return CarRentalCar::withAvg('bookings as stars', 'rating');
    }

    private function offers(Request $r)
    {
        $city = (int) $r->input('cityid');

        return $this->rated()->onOffer()->when($city > 0, fn ($q) => $q->where('city_id', $city));
    }

    private function cars(Request $r, Collection $list): Collection
    {
        return $list->map(fn ($c) => $this->car($c, $r))->values();
    }

    private function car(CarRentalCar $c, ?Request $r = null): array
    {
        return [
            'id' => (string) $c->id, 'car_title' => $c->title, 'car_img' => $this->pics($c->images)[0], 'car_rating' => $c->stars ? number_format((float) $c->stars, 1) : '0',
            'car_number' => $c->number, 'total_seat' => (string) $c->seats, 'car_gear' => $c->is_automatic ? '1' : '0', 'car_rent_price' => $this->amount($c->price),
            'price_type' => $c->per_hour ? '1' : '0', 'engine_hp' => (string) $c->engine_hp, 'fuel_type' => (string) $c->fuel, 'car_type_title' => $c->type->title,
            'pick_lat' => (string) $c->lat, 'pick_lng' => (string) $c->lng, 'pick_address' => $c->address, 'car_distance' => $r ? $this->distance($c, $r) : '0',
        ];
    }

    private function distance(CarRentalCar $c, Request $r): string
    {
        [$lat, $lng] = [$r->input('lats'), $r->input('longs')];
        if (! is_numeric($lat) || ! is_numeric($lng) || (! (float) $lat && ! (float) $lng)) {
            return '0';
        }
        $h = sin(deg2rad($c->lat - $lat) / 2) ** 2 + cos(deg2rad((float) $lat)) * cos(deg2rad($c->lat)) * sin(deg2rad($c->lng - $lng) / 2) ** 2;

        return number_format(12742 * asin(min(1, sqrt($h))), 1, '.', '');
    }

    private function history(Request $r, callable $whose)
    {
        $me = $this->maybeUser();
        $status = $r->input('status') === 'Past' ? CarRentalBooking::CLOSED : CarRentalBooking::OPEN;
        $list = $me ? $whose(CarRentalBooking::query(), $me)->whereIn('status', $status)->with($this->withCar())->latest('id')->limit(200)->get() : collect();

        return $this->yes('Bookings', ['book_history' => $list->map(fn ($b) => ['car_img' => $this->pics($b->car->images)[0]] + $this->booking($b))]);
    }

    private function booking(CarRentalBooking $b): array
    {
        $c = $b->car;

        return [
            'book_id' => (string) $b->id, 'car_id' => (string) $c->id, 'car_title' => $c->title, 'car_number' => $c->number, 'car_img' => implode(self::GLUE, $this->pics($c->images)),
            'pick_lat' => (string) $c->lat, 'pick_lng' => (string) $c->lng, 'pick_address' => $c->address, 'city_title' => $c->city->title, 'car_rating' => $c->stars ? number_format((float) $c->stars, 1) : '0',
            'price_type' => $b->per_hour ? 'hr' : 'days', 'car_price' => $this->amount($b->price), 'pickup_date' => $b->pickup_at->toDateString(), 'pickup_time' => $b->pickup_at->format('H:i:s'),
            'return_date' => $b->return_at->toDateString(), 'return_time' => $b->return_at->format('H:i:s'), 'cou_amt' => $this->amount($b->discount), 'book_type' => $b->with_driver ? 'With' : 'Without',
            'wall_amt' => $this->amount($b->wallet_amount), 'total_day_or_hr' => (string) $b->units, 'tax_amt' => $this->amount($b->tax), 'tax_per' => (string) $b->tax_percent,
            'engine_hp' => (string) $c->engine_hp, 'fuel_type' => (string) $c->fuel, 'total_seat' => (string) $c->seats, 'car_gear' => $c->is_automatic ? '1' : '0',
            'cancle_reason' => (string) $b->cancel_reason, 'is_rate' => $b->rating ? '1' : '0', 'subtotal' => $this->amount($b->subtotal), 'o_total' => $this->amount($b->due_amount),
            // Number "0" is how the app knows that the wallet paid for everything.
            'Payment_method_name' => $b->due_amount > 0 ? 'Pay at pick-up' : 'Wallet', 'transaction_id' => $b->due_amount > 0 ? '-' : '0', 'book_status' => $b->status,
            'exter_photo' => $this->pics($b->exterior_photos, false), 'inter_photo' => $this->pics($b->interior_photos, false),
        ];
    }

    private function withCar(): array
    {
        return ['car' => fn ($q) => $q->withAvg('bookings as stars', 'rating'), 'car.city', 'car.owner', 'user'];
    }

    private function customerBooking(Request $r): CarRentalBooking
    {
        return CarRentalBooking::where('user_id', $this->me()->id)->with($this->withCar())->findOrFail((int) $r->input('book_id'));
    }

    private function ownedBooking(Request $r): CarRentalBooking
    {
        $me = $this->me();

        return CarRentalBooking::whereHas('car', fn ($q) => $q->managedBy($me))->with($this->withCar())->findOrFail((int) $r->input('book_id'));
    }

    private function usedCoupons(User $u): Collection
    {
        return CarRentalBooking::where('user_id', $u->id)->where('status', '!=', 'Cancelled')->whereNotNull('coupon_id')->pluck('coupon_id');
    }

    /** Each customer may use a coupon once. */
    private function coupon(User $u, int $id, ?float $amount = null, bool $lock = false): CarRentalCoupon
    {
        $c = CarRentalCoupon::where('is_active', true)->whereDate('expires_on', '>=', today())->when($lock, fn ($q) => $q->lockForUpdate())->find($id);
        abort_if(! $c || $this->usedCoupons($u)->contains($id), 400, 'This coupon can not be used');
        abort_if($amount !== null && $amount < $c->min_amount, 400, "This coupon needs a booking of at least {$this->currency()}{$c->min_amount}");

        return $c;
    }

    private function moment(string $day, string $time): Carbon
    {
        [$h, $m] = array_map('intval', explode(':', $time));
        abort_if($h > 23 || $m > 59, 422, 'Please choose the time again');

        return Carbon::parse($day)->setTime($h, $m);
    }

    private function otp(): string
    {
        return str_pad((string) random_int(0, 9999), 4, '0', STR_PAD_LEFT);
    }

    private function tell(int $userId, string $title, string $description): void
    {
        CarRentalNotice::create(['user_id' => $userId, 'title' => $title, 'description' => Str::limit($description, 480)]);
    }

    /** Files arrive as {name}0, {name}1, ... */
    private function uploads(Request $r, string $name, string $folder): array
    {
        $files = collect($r->allFiles())->filter(fn ($f, $k) => preg_match("/^{$name}\d+$/", $k))->all();
        abort_if(count($files) > self::MAX_PHOTOS, 422, 'Please choose '.self::MAX_PHOTOS.' photos at most');
        $r->validate(array_fill_keys(array_keys($files), self::PHOTO));

        return collect($files)->map(fn ($f) => $f->store($folder, 'public'))->values()->all();
    }

    private function photos(Request $r, string $name, string $folder, array $kept): array
    {
        abort_if(count($kept) + count($r->allFiles()) > self::MAX_PHOTOS, 422, 'Please choose '.self::MAX_PHOTOS.' photos at most');
        $all = [...$kept, ...$this->uploads($r, $name, $folder)];
        abort_if(! $all, 422, 'Please add a photo');

        return $all;
    }

    /** The app sends back the addresses it got. Only pictures that already belong to this car count. */
    private function kept(?array $paths, string $list): array
    {
        $wanted = explode(self::GLUE, $list);

        return array_values(array_filter($paths ?? [], fn ($p) => in_array($this->pic($p), $wanted, true)));
    }

    /** Removes files nobody uses any more; demo pictures are shared and stay. */
    private function forget(array $paths): void
    {
        Storage::disk('public')->delete(array_values(array_filter($paths, fn ($p) => str_starts_with($p, 'carrental/cars/'))));
    }

    /** The app writes the host and a slash in front of these. */
    private function pic(?string $path): string
    {
        return $path ? 'storage/'.$path : 'img/placeholder.png';
    }

    private function pics(?array $paths, bool $placeholder = true): array
    {
        return array_map($this->pic(...), array_values($paths ?: ($placeholder ? [null] : [])));
    }

    private function options(string $model): Collection
    {
        return $model::where('is_active', true)->orderBy('id')->get()->map(fn ($x) => ['id' => (string) $x->id, 'title' => $x->title, 'img' => $this->pic($x->image)]);
    }

    private function money(): array
    {
        return ['is_block' => '0', 'tax' => (string) $this->taxPercent(), 'currency' => $this->currency()];
    }

    private function currency(): string
    {
        return (string) Setting::get('currency', '$');
    }

    private function taxPercent(): int
    {
        return min(100, max(0, (int) Setting::get('car_rental_tax', 0)));
    }

    private function minPayout(): float
    {
        return max(1, (float) Setting::get('car_rental_min_payout', 10));
    }

    /** "40", "12.50"; the app compares with "0". */
    private function amount(mixed $n): string
    {
        return fmod((float) $n, 1) == 0 ? (string) (int) $n : number_format((float) $n, 2, '.', '');
    }

    private function account(User $u): array
    {
        return [
            'id' => (string) $u->id, 'name' => $u->name, 'mobile' => (string) $u->phone, 'password' => '', 'rdate' => $u->created_at->toDateTimeString(), 'status' => '1', 'ccode' => (string) $u->country_code,
            'code' => (string) $u->code, 'refercode' => null, 'wallet' => $this->amount($u->wallet?->balance ?? 0), 'email' => (string) $u->email, 'profile_pic' => $u->photo ? $this->pic($u->photo) : null,
        ];
    }
}
