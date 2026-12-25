<?php

namespace App\Http\Controllers\Api\Apps;

use App\Http\Controllers\Api\ApiController;
use App\Models\DocAppointment;
use App\Models\DocDoctor;
use App\Models\DocSpeciality;
use App\Models\Page;
use App\Models\User;
use App\Services\AppointmentDesk;
use App\Support\Geo;
use App\Support\Present;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\Request;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\URL;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpKernel\Exception\HttpException;

/**
 * The doctor app (lib/zocdoc). `success` is a string on some calls and a number on others,
 * and problems come back as a 200 with success 0: that is how each screen reads it.
 */
class DoctorController extends ApiController
{
    /** An online booking keeps its time this long while the customer pays. */
    private const PAY_MINUTES = 20;

    public function __construct(private AppointmentDesk $desk) {}

    // ---- Finding a doctor ----

    public function home()
    {
        $me = $this->person();
        $mine = $me ? DocAppointment::with('doctor.user', 'doctor.speciality')->confirmed()->where('customer_id', $me->id)
            ->whereIn('status', [DocAppointment::NEW, DocAppointment::ACCEPTED])->where('date', '>=', today()->toDateString())
            ->orderBy('date')->orderBy('start_min')->limit(5)->get() : collect();

        return ['status' => 1, 'msg' => 'Home', 'data' => [
            'banner' => [],
            // This screen adds the folder itself, so it gets the file name only.
            'speciality' => DocSpeciality::orderBy('name')->get()->map(fn ($s) => ['id' => $s->id, 'name' => $s->name, 'icon' => basename((string) $s->icon)]),
            'appointment' => $mine->map(fn ($a) => [
                'id' => $a->id, 'doctor_id' => $a->doc_doctor_id, 'date' => $a->date->format('Y-m-d'), 'slot' => $this->slot($a), 'phone' => $a->phone,
                'department_name' => $a->doctor->speciality->name,
                'doctorls' => [
                    'name' => $a->doctor->user->name, 'email' => '', 'working_time' => $a->doctor->working_time, 'address' => $a->doctor->address,
                    'lat' => (string) $a->doctor->lat, 'lon' => (string) $a->doctor->lon, 'phoneno' => (string) $a->doctor->user->phone,
                    'image' => basename((string) $a->doctor->photo()), 'password' => '', 'consultation_fees' => (string) $a->doctor->fee,
                ],
            ]),
        ]];
    }

    public function specialities()
    {
        return ['success' => '1', 'register' => 'Specialities', 'data' => DocSpeciality::withCount(['doctors' => fn ($d) => $d->open()])->orderBy('name')->get()
            ->map(fn ($s) => ['id' => $s->id, 'name' => $s->name, 'icon' => Present::image($s->icon), 'total_doctors' => $s->doctors_count])];
    }

    public function bySpeciality(Request $r)
    {
        $list = $this->doctors()->where('doc_speciality_id', (int) $r->query('department_id'))->orderByDesc('reviews_avg_rating')->orderBy('id')->paginate(self::PER_PAGE);

        return ['success' => $list->isEmpty() ? '0' : '1', 'register' => 'Doctors', 'data' => Present::page($list, fn ($d) => $this->card($d))];
    }

    public function nearby(Request $r)
    {
        [$lat, $lon] = [$r->query('lat'), $r->query('lon')];
        $all = $this->doctors()->get();
        if (is_numeric($lat) && is_numeric($lon) && ((float) $lat || (float) $lon)) {
            $all = $all->sortBy(fn ($d) => $d->lat || $d->lon ? Geo::km((float) $lat, (float) $lon, $d->lat, $d->lon) : INF)->values();
        }
        $list = new LengthAwarePaginator($all->forPage($this->page($r), self::PER_PAGE)->values(), $all->count(), self::PER_PAGE, $this->page($r), ['path' => $r->url()]);

        return ['status' => $list->isEmpty() ? 0 : 1, 'msg' => 'Doctors near you', 'data' => Present::page($list, fn ($d) => $this->card($d))];
    }

    public function search(Request $r)
    {
        $term = addcslashes(mb_substr((string) $r->query('term'), 0, 100), '%_\\');
        $list = $this->doctors()->where(fn ($q) => $q->whereHas('user', fn ($u) => $u->where('name', 'like', "%{$term}%"))
            ->orWhereHas('speciality', fn ($s) => $s->where('name', 'like', "%{$term}%"))->orWhere('address', 'like', "%{$term}%"))->orderBy('id')->paginate(self::PER_PAGE);
        $data = Present::page($list, fn ($d) => $this->card($d));
        // The app opens the last link without looking whether there is one.
        $data['links'][array_key_last($data['links'])]['url'] ??= $list->url($list->currentPage() + 1);

        return ['status' => $list->isEmpty() ? 0 : 1, 'msg' => $list->isEmpty() ? 'No doctors found' : 'Doctors', 'data' => $data];
    }

    public function show(Request $r)
    {
        $d = $this->open($r->query('doctor_id'));

        return ['success' => '1', 'register' => 'Doctor', 'data' => $this->profile($d) + ['department_id' => $d->doc_speciality_id, 'total_review' => (int) $d->reviews_count, 'avgratting' => round((float) $d->reviews_avg_rating, 1)]];
    }

    public function reviews(Request $r)
    {
        $list = $this->open($r->query('doctor_id'))->reviews()->with('user')->latest()->limit(100)->get();

        return ['success' => $list->isEmpty() ? 0 : 1, 'register' => 'Reviews', 'data' => $list->map(fn ($v) => ['name' => $v->user->name, 'rating' => (string) $v->rating, 'description' => (string) $v->description, 'image' => Present::image($v->user->photo)])];
    }

    public function about()
    {
        return ['status' => 1, 'data' => ['about' => (string) str((string) Page::where('slug', 'terms')->value('body'))->sanitizeHtml()]];
    }

    /** Public pictures at the addresses the app builds itself. Only the file name counts. */
    public function picture(string $file, string $folder = 'doctor')
    {
        $disk = Storage::disk('public');
        foreach ($folder === 'doctor' ? ['doctor', 'users'] : [$folder] as $dir) {
            if ($disk->exists($path = $dir.'/'.basename($file))) {
                return $disk->response($path, headers: ['Cache-Control' => 'public, max-age=86400']);
            }
        }

        return response()->file(public_path('img/placeholder.png'));
    }

    // ---- Booking ----

    public function checkHoliday(Request $r)
    {
        $date = $this->date($r->query('date'));
        $away = ! $date || $this->open($r->query('doctor_id'))->onHoliday($date);

        return ['success' => $away ? '0' : '1', 'msg' => $away ? 'The doctor is away on this day' : 'The doctor is available'];
    }

    public function slots(Request $r)
    {
        $d = $this->open($r->query('doctor_id'));
        $date = $this->date($r->query('date'));
        $groups = $date ? $this->slotGroups($d, $date) : [];

        return $groups ? ['success' => '1', 'register' => 'Free times', 'data' => $groups] : ['success' => '0', 'register' => 'There are no times on this day', 'data' => []];
    }

    public function book(Request $r)
    {
        if (! $me = $this->person()) {
            return ['success' => '3', 'register' => 'Please sign in first'];
        }

        return $this->answer(function () use ($r, $me) {
            $d = $r->validate([
                'doctor_id' => 'required|integer', 'date' => 'required|date_format:Y-m-d', 'slot_id' => 'required|integer',
                'phone' => 'required|string|max:30', 'user_description' => 'nullable|string|max:2000', 'payment_type' => 'required|in:COD,online',
            ]);
            $doctor = $this->open($d['doctor_id']);
            abort_if($doctor->user_id === $me->id, 422, 'You cannot book yourself');
            $slot = collect($this->slotGroups($doctor, $d['date']))->flatMap(fn ($g) => $g['slottime'])->firstWhere('id', (int) $d['slot_id']);
            abort_unless($slot, 422, 'Please choose one of the times shown');
            // Fee and length come from the doctor's page, never from the phone.
            $start = $slot['id'] % 10000;
            $length = $doctor->schedules->firstWhere('id', intdiv($slot['id'], 10000))->duration;
            $a = $this->desk->reserve($doctor, $d['date'], $start, $start + $length, [
                'customer_id' => $me->id, 'phone' => $d['phone'], 'description' => $d['user_description'] ?? '', 'fee' => $doctor->fee, 'payment_type' => $d['payment_type'],
            ]);

            return ['success' => '1', 'register' => 'Appointment booked', 'data' => $a->payment_type === 'online' ? $this->signed($a) : (string) $a->id];
        });
    }

    /** The app opens this page in its web view, without a token. The signature in the id is the key. */
    public function payPage(Request $r)
    {
        $a = $this->fromSigned($r);

        return $this->payView($a, $this->payable($a) ? '' : 'This appointment is no longer waiting for payment.');
    }

    public function pay(Request $r)
    {
        $a = $this->fromSigned($r);
        if (! $this->payable($a)) {
            return redirect(url('api/payment_failed'));
        }
        try {
            $this->desk->pay($a, "Appointment #{$a->id} with {$a->doctor->user->name}");
        } catch (HttpException $e) {
            return $this->payView($a->refresh(), $e->getMessage());
        }

        return redirect(url('api/payment_success'));
    }

    public function payResult(bool $paid)
    {
        return response()->view('apps.doctor-pay', ['appointment' => null, 'message' => $paid ? 'Payment received. Your appointment is booked.' : 'The payment did not go through.']);
    }

    // ---- The customer's side ----

    public function customerList(Request $r, bool $past)
    {
        $list = $this->split(DocAppointment::with('doctor.user', 'doctor.speciality')->where('customer_id', $r->user()->id), $past)->paginate(self::PER_PAGE);

        return ['success' => $list->isEmpty() ? '0' : '1', 'register' => $list->isEmpty() ? 'No appointments yet' : 'Appointments', 'data' => Present::page($list, fn ($a) => [
            'id' => $a->id, 'date' => $a->date->format('Y-m-d'), 'slot' => $this->slot($a), 'phone' => (string) $a->doctor->user->phone, 'name' => $a->doctor->user->name,
            'address' => $a->doctor->address, 'image' => Present::image($a->doctor->photo()), 'department_name' => $a->doctor->speciality->name, 'status' => DocAppointment::NAMES[$a->status],
        ])];
    }

    /** Only the customer and the doctor of this appointment may read it. */
    public function detail(Request $r)
    {
        $me = $r->user();
        $a = DocAppointment::with('doctor.user', 'customer')->findOrFail((int) $r->query('id'));
        $forDoctor = $a->doctor->user_id === $me->id;
        abort_unless($forDoctor || $a->customer_id === $me->id, 404, 'Not found');
        $other = $forDoctor ? $a->customer : $a->doctor->user;
        $starts = $a->date->copy()->addMinutes($a->start_min);
        $now = now()->between($starts, $a->date->copy()->addMinutes($a->end_min));

        return ['success' => 1, 'register' => 'Appointment', 'data' => [
            'id' => $a->id, 'doctor_id' => $a->doc_doctor_id, 'user_id' => $a->customer_id, 'status' => $a->status,
            'doctor_name' => $a->doctor->user->name, 'doctor_image' => Present::image($a->doctor->photo()),
            'user_name' => $a->customer->name, 'user_image' => Present::image($a->customer->photo),
            'date' => $a->date->format('Y-m-d'), 'slot' => $this->slot($a), 'phone' => $forDoctor ? $a->phone : (string) $other->phone, 'email' => (string) $other->email,
            'description' => (string) $a->description, 'prescription' => $a->prescription ? URL::temporarySignedRoute('doctor.prescription', now()->addMinutes(30), ['appointment' => $a->id]) : null,
            'connectycube_user_id' => null, 'device_token' => [],
            'remain_time' => $now ? 'Now' : ($starts->isPast() ? '' : $starts->diffForHumans(now(), ['syntax' => \Carbon\CarbonInterface::DIFF_ABSOLUTE, 'parts' => 2])), 'is_appointment_time' => (int) $now,
        ]];
    }

    /** The app loads this picture without a token; the address is signed and stops working after half an hour. */
    public function prescription(DocAppointment $appointment)
    {
        abort_unless($appointment->prescription && Storage::disk('local')->exists($appointment->prescription), 404);

        return Storage::disk('local')->response($appointment->prescription, headers: ['Cache-Control' => 'private, no-store', 'X-Content-Type-Options' => 'nosniff']);
    }

    public function review(Request $r)
    {
        return $this->answer(function () use ($r) {
            $d = $r->validate(['doc_id' => 'required|integer', 'rating' => 'required|numeric|between:1,5', 'description' => 'nullable|string|max:1000']);
            $doctor = $this->open($d['doc_id']);
            abort_unless($doctor->appointments()->where('customer_id', $r->user()->id)->where('status', DocAppointment::COMPLETED)->exists(), 422, 'You can review a doctor after your visit');
            $doctor->reviews()->updateOrCreate(['user_id' => $r->user()->id], ['rating' => (int) round($d['rating']), 'description' => $d['description'] ?? '']);

            return ['success' => 1, 'register' => 'Thank you for your review'];
        });
    }

    // ---- The doctor's side. Whatever doctor_id is sent, it is about the signed-in doctor. ----

    public function doctorUpcoming(Request $r)
    {
        return $this->doctorList($r, false, fn () => '1');
    }

    /** The first page is compared with the number 1, the next ones with the text "1". */
    public function doctorPast(Request $r)
    {
        return $this->doctorList($r, true, fn ($page) => $page === 1 ? 1 : '1');
    }

    public function changeStatus(Request $r)
    {
        return $this->answer(function () use ($r) {
            $d = $r->validate(['app_id' => 'required|integer', 'status' => 'required|in:0,3,4,5', 'prescription' => 'nullable|file|mimes:jpg,jpeg,png,webp|max:8192']);
            $a = $this->me($r)->appointments()->confirmed()->findOrFail($d['app_id']);
            $to = (int) $d['status'];
            $from = in_array($to, [DocAppointment::ACCEPTED, DocAppointment::CANCELLED], true) ? [DocAppointment::NEW] : [DocAppointment::ACCEPTED];
            abort_if($from === [DocAppointment::ACCEPTED] && $a->date->isFuture(), 422, 'You can do this on the day of the appointment');
            $file = $to === DocAppointment::COMPLETED ? $r->file('prescription')?->store('doctor-prescriptions', 'local') : null;
            try {
                $this->desk->move($a, $from, $to, $file ? ['prescription' => $file] : []);
            } catch (\Throwable $e) {
                $file && Storage::disk('local')->delete($file);
                throw $e;
            }

            return ['success' => 1, 'msg' => 'Appointment updated'];
        }, 'msg');
    }

    public function myProfile(Request $r)
    {
        $d = $this->me($r)->loadAvg('reviews', 'rating');

        return ['success' => '1', 'register' => 'Profile', 'data' => ['email' => (string) $r->user()->email] + $this->profile($d) + ['is_approve' => 1, 'is_subscription' => 0, 'avgratting' => (int) round((float) $d->reviews_avg_rating)]];
    }

    /**
     * Two screens post here. The timetable screen sends time_json, and a place in a list as department_id,
     * so the speciality is only taken from the profile screen. E-mail and password are not changed here.
     */
    public function saveProfile(Request $r)
    {
        $answer = $this->answer(function () use ($r) {
            $me = $this->me($r);
            $d = $r->validate([
                'name' => 'required|string|max:120', 'consultation_fees' => 'nullable|numeric|between:0,100000', 'aboutus' => 'nullable|string|max:5000', 'working_time' => 'nullable|string|max:255',
                'address' => 'nullable|string|max:255', 'lat' => 'nullable|numeric|between:-90,90', 'lon' => 'nullable|numeric|between:-180,180', 'phoneno' => 'nullable|string|max:30',
                'services' => 'nullable|string|max:5000', 'healthcare' => 'nullable|string|max:5000', 'facebook_url' => 'nullable|string|max:255', 'twitter_url' => 'nullable|string|max:255',
                'department_id' => 'nullable|integer', 'time_json' => 'nullable|json|max:20000',
            ]);
            $times = $r->filled('time_json') ? $this->timetable($d['time_json']) : null;
            if ($r->hasFile('image')) {
                $r->validate(['image' => 'image|mimes:jpg,jpeg,png,webp|max:8192']);
            }
            $data = [
                'about' => $d['aboutus'] ?? '', 'services' => $d['services'] ?? '', 'healthcare' => $d['healthcare'] ?? '', 'working_time' => $d['working_time'] ?? '', 'address' => $d['address'] ?? '',
                'lat' => $d['lat'] ?? $me->lat, 'lon' => $d['lon'] ?? $me->lon, 'fee' => round((float) ($d['consultation_fees'] ?? $me->fee), 2), 'facebook_url' => $d['facebook_url'] ?? '', 'twitter_url' => $d['twitter_url'] ?? '',
            ];
            if ($times === null && DocSpeciality::whereKey($d['department_id'] ?? 0)->exists()) {
                $data['doc_speciality_id'] = (int) $d['department_id'];
            }
            if ($r->hasFile('image')) {
                $data['image'] = $r->file('image')->store('doctor', 'public');
            }
            DB::transaction(function () use ($r, $me, $d, $data, $times) {
                $me->update($data);
                $r->user()->update(['name' => $d['name']]);
                if ($times !== null) {
                    $me->schedules()->delete();
                    $me->schedules()->createMany($times);
                }
            });

            return ['success' => '1', 'register' => 'Profile saved'];
        });

        // The picture upload decodes the text itself, so it must not arrive as JSON.
        return response(json_encode($answer), 200, ['Content-Type' => 'text/plain; charset=UTF-8']);
    }

    public function schedule(Request $r)
    {
        $dates = fn ($m) => ['created_at' => (string) $m->created_at, 'updated_at' => (string) $m->updated_at];

        return ['success' => '1', 'register' => 'Timetable', 'data' => $this->me($r)->schedules->map(fn ($s) => [
            'id' => $s->id, 'doctor_id' => $r->user()->id, 'day_id' => $s->day, 'start_time' => $s->start_time, 'end_time' => $s->end_time, 'duration' => (string) $s->duration,
            'getslotls' => array_map(fn ($m) => ['id' => $s->id * 10000 + $m, 'schedule_id' => $s->id, 'slot' => AppointmentDesk::label($m)] + $dates($s), AppointmentDesk::cut($s->start_time, $s->end_time, $s->duration)),
        ] + $dates($s))];
    }

    public function holidays(Request $r)
    {
        $list = $this->me($r)->holidays->map(fn ($h) => $this->holiday($h));

        return ['success' => $list->isEmpty() ? '0' : '1', 'msg' => 'Holidays', 'data' => $list];
    }

    public function saveHoliday(Request $r)
    {
        return $this->answer(function () use ($r) {
            $d = $r->validate(['id' => 'nullable|integer', 'start_date' => 'required|date_format:Y-m-d', 'end_date' => 'required|date_format:Y-m-d|after_or_equal:start_date', 'description' => 'nullable|string|max:255']);
            $me = $this->me($r);
            $data = ['start_date' => $d['start_date'], 'end_date' => $d['end_date'], 'description' => $d['description'] ?? ''];
            if ($id = (int) ($d['id'] ?? 0)) {
                ($h = $me->holidays()->findOrFail($id))->update($data);
            } else {
                $h = $me->holidays()->create($data);
            }

            return ['success' => 1, 'msg' => 'Holiday saved'] + $this->holiday($h);
        }, 'msg');
    }

    public function deleteHoliday(Request $r)
    {
        $this->me($r)->holidays()->findOrFail((int) $r->query('id'))->delete();

        return ['success' => 1, 'msg' => 'Holiday removed'];
    }

    public function income(Request $r)
    {
        return $this->answer(function () use ($r) {
            $span = strtolower((string) $r->input('duration', 'today'));
            $dates = array_map(fn ($d) => $this->date(trim($d), true), explode(',', $span));
            [$from, $to] = match (true) {
                $span === 'today' => [today()->toDateString(), today()->toDateString()],
                $span === 'last 7 days' => [today()->subDays(6)->toDateString(), today()->toDateString()],
                $span === 'last 30 days' => [today()->subDays(29)->toDateString(), today()->toDateString()],
                count($dates) === 2 && $dates[0] && $dates[1] => $dates,
                default => abort(422, 'Please choose the dates again'),
            };
            $rows = $this->me($r)->appointments()->where('status', DocAppointment::COMPLETED)->whereBetween('date', [$from, $to])->toBase()
                ->selectRaw('date, sum(fee) total')->groupBy('date')->orderBy('date')->get();

            return ['success' => $rows->isEmpty() ? 0 : 1, 'register' => $rows->isEmpty() ? 'No income in this period' : 'Income', 'data' => [
                'income_record' => $rows->map(fn ($x) => ['date' => (string) $x->date, 'amount' => (int) round($x->total)]), 'total_income' => (int) round($rows->sum('total')),
            ]];
        });
    }

    /** Doctors do not pay for a plan here; the screen shows an empty list. */
    public function subscriptions()
    {
        return ['status' => '1', 'success' => '1', 'register' => 'No plans needed', 'data' => ['doctors_subscription' => []]];
    }

    // ---- Helpers ----

    private function person(): ?User
    {
        $u = $this->maybeUser();

        return $u?->is_active ? $u : null;
    }

    private function me(Request $r): DocDoctor
    {
        abort_unless($r->user()->type === 'doctor', 403, 'Only doctors can do this');

        return DocDoctor::for($r->user());
    }

    /** These screens show the message of a 200 answer and hang on anything else. */
    private function answer(callable $do, string $key = 'register')
    {
        try {
            return $do();
        } catch (ValidationException $e) {
            return ['success' => 0, $key => $e->validator->errors()->first()];
        } catch (HttpException $e) {
            if ($e->getStatusCode() === 403) {
                throw $e;
            }

            return ['success' => 0, $key => $e->getMessage()];
        }
    }

    private function doctors(): Builder
    {
        return DocDoctor::open()->with('user', 'speciality')->withAvg('reviews', 'rating')->withCount('reviews');
    }

    private function open(mixed $id): DocDoctor
    {
        return $this->doctors()->findOrFail((int) $id);
    }

    private function card(DocDoctor $d): array
    {
        return [
            'id' => $d->id, 'name' => $d->user->name, 'address' => $d->address, 'image' => Present::image($d->photo()),
            'department_id' => $d->doc_speciality_id, 'department_name' => $d->speciality->name, 'email' => '', 'phoneno' => (string) $d->user->phone,
        ];
    }

    private function profile(DocDoctor $d): array
    {
        return [
            'id' => $d->id, 'name' => $d->user->name, 'email' => '', 'aboutus' => (string) $d->about, 'working_time' => $d->working_time, 'address' => $d->address,
            'lat' => (string) $d->lat, 'lon' => (string) $d->lon, 'phoneno' => (string) $d->user->phone, 'services' => (string) $d->services, 'healthcare' => (string) $d->healthcare,
            'image' => Present::image($d->photo()), 'password' => '', 'facebook_url' => (string) $d->facebook_url, 'twitter_url' => (string) $d->twitter_url,
            'consultation_fees' => (string) $d->fee, 'department_name' => $d->speciality->name, 'created_at' => (string) $d->created_at, 'updated_at' => (string) $d->updated_at,
        ];
    }

    /** A date the calendar can offer: today up to a year ahead. */
    private function date(mixed $text, bool $any = false): ?string
    {
        if (! is_string($text) || ! preg_match('/^(\d{4})-(\d{2})-(\d{2})/', $text, $m) || ! checkdate((int) $m[2], (int) $m[3], (int) $m[1])) {
            return null;
        }
        $day = substr($m[0], 0, 10);

        return $any || ($day >= today()->toDateString() && $day <= today()->addYear()->toDateString()) ? $day : null;
    }

    /** One group per working period; a slot's number is made of the timetable row and its start minute. */
    private function slotGroups(DocDoctor $d, string $date): array
    {
        if (! $this->date($date) || $d->onHoliday($date)) {
            return [];
        }
        $this->releaseUnpaid($d);
        $busy = $this->desk->busy($d, $date);
        $groups = [];
        foreach ($d->schedules->where('day', \Carbon\Carbon::parse($date)->dayOfWeekIso - 1) as $s) {
            $slots = array_map(fn ($m) => ['id' => $s->id * 10000 + $m, 'name' => AppointmentDesk::label($m), 'is_book' => AppointmentDesk::taken($busy, $date, $m, $m + $s->duration) ? '1' : '0'], AppointmentDesk::cut($s->start_time, $s->end_time, $s->duration));
            if ($slots) {
                $groups[] = ['title' => AppointmentDesk::label(AppointmentDesk::minutes($s->start_time)).' - '.AppointmentDesk::label(AppointmentDesk::minutes($s->end_time)), 'slottime' => $slots];
            }
        }

        return $groups;
    }

    private function releaseUnpaid(DocDoctor $d): void
    {
        $d->appointments()->where('payment_type', 'online')->where('is_paid', false)->where('status', DocAppointment::NEW)->where('created_at', '<', now()->subMinutes(self::PAY_MINUTES))->get()
            ->each(fn ($a) => rescue(fn () => $this->desk->move($a, [DocAppointment::NEW], DocAppointment::CANCELLED), report: false));
    }

    /** {"timing": {"0": [{"start_time", "end_time", "duration"}], ...}}, 0 = Monday. */
    private function timetable(string $json): array
    {
        $rows = [];
        foreach ((array) (json_decode($json, true)['timing'] ?? []) as $day => $periods) {
            abort_unless(is_numeric($day) && $day >= 0 && $day <= 6 && is_array($periods) && count($periods) <= 10, 422, 'The timetable is not right');
            $ranges = [];
            foreach ($periods as $p) {
                $start = AppointmentDesk::minutes(is_array($p) ? (string) ($p['start_time'] ?? '') : '');
                $end = AppointmentDesk::minutes(is_array($p) ? (string) ($p['end_time'] ?? '') : '');
                $length = (int) preg_replace('/\D/', '', is_array($p) ? (string) ($p['duration'] ?? '') : '');
                abort_if($start === null || $end === null, 422, 'Please choose a start and an end time');
                abort_unless($length >= 5 && $length <= 240, 422, 'Please choose how long a visit takes');
                $ranges[] = [$start, $end];
                $rows[] = ['day' => (int) $day, 'start_time' => AppointmentDesk::clock($start), 'end_time' => AppointmentDesk::clock($end), 'duration' => $length];
            }
            abort_if(AppointmentDesk::clash($ranges), 422, 'Two times on the same day overlap, or end before they start');
        }

        return $rows;
    }

    private function split(Builder $q, bool $past): Builder
    {
        $today = today()->toDateString();
        $open = [DocAppointment::NEW, DocAppointment::ACCEPTED];
        $q->confirmed();

        return $past
            ? $q->where(fn ($w) => $w->where('date', '<', $today)->orWhereNotIn('status', $open))->orderByDesc('date')->orderByDesc('start_min')
            : $q->where('date', '>=', $today)->whereIn('status', $open)->orderBy('date')->orderBy('start_min');
    }

    private function doctorList(Request $r, bool $past, callable $yes): array
    {
        $list = $this->split($this->me($r)->appointments()->with('customer')->getQuery(), $past)->paginate(self::PER_PAGE);

        return ['success' => $list->isEmpty() ? 0 : $yes($list->currentPage()), 'register' => $list->isEmpty() ? 'No appointments yet' : 'Appointments', 'data' => Present::page($list, fn ($a) => [
            'id' => $a->id, 'date' => $a->date->format('Y-m-d'), 'slot' => $this->slot($a), 'phone' => $a->phone, 'status' => DocAppointment::NAMES[$a->status],
            'name' => $a->customer->name, 'image' => Present::image($a->customer->photo),
        ])];
    }

    private function holiday($h): array
    {
        return ['id' => $h->id, 'doctor_id' => $h->doc_doctor_id, 'start_date' => $h->start_date->format('Y-m-d'), 'end_date' => $h->end_date->format('Y-m-d'), 'description' => $h->description, 'created_at' => (string) $h->created_at, 'updated_at' => (string) $h->updated_at];
    }

    private function slot(DocAppointment $a): string
    {
        return AppointmentDesk::label($a->start_min);
    }

    private function signed(DocAppointment $a): string
    {
        return $a->id.'-'.substr(hash_hmac('sha256', "doctor-pay|{$a->id}", config('app.key')), 0, 40);
    }

    private function fromSigned(Request $r): DocAppointment
    {
        $id = (string) $r->query('id');
        $a = DocAppointment::with('doctor.user')->find((int) $id);
        abort_unless($a && hash_equals($this->signed($a), $id), 404, 'Not found');

        return $a;
    }

    private function payable(DocAppointment $a): bool
    {
        return $a->payment_type === 'online' && ! $a->is_paid && $a->status === DocAppointment::NEW && $a->created_at->gte(now()->subMinutes(self::PAY_MINUTES));
    }

    private function payView(DocAppointment $a, string $message)
    {
        return response()->view('apps.doctor-pay', ['appointment' => $a, 'message' => $message, 'open' => $this->payable($a), 'time' => $this->slot($a)])->header('Cache-Control', 'no-store')->header('Referrer-Policy', 'no-referrer');
    }
}
