<?php

namespace App\Http\Controllers\Api\Apps;

use App\Http\Controllers\Api\ApiController;
use App\Models\ConAppointment;
use App\Models\ConFirm;
use App\Models\ConLawyer;
use App\Models\ConMainCategory;
use App\Models\ConPost;
use App\Models\ConReview;
use App\Models\ConSchedule;
use App\Models\Page;
use App\Services\AppointmentDesk;
use Carbon\Carbon;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\Request;
use Illuminate\Pagination\LengthAwarePaginator as Paginator;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;

/** The lawyer app (lib/consulting). Every answer is {data, success, message}; flags are numbers. */
class ConsultingController extends ApiController
{
    /** The history screens load their second page into another list, so they get everything at once. */
    private const HISTORY = 200;

    public function __construct(private AppointmentDesk $desk) {}

    // ---- Finding a lawyer ----

    public function lawyers(Request $r)
    {
        $slug = $r->input('lawyer_category');
        $list = $this->open()->when(is_string($slug) && $slug !== '', fn ($q) => $q->whereHas('categories', fn ($c) => $c->where('slug', $slug)))
            ->orderByDesc('is_featured')->orderBy('id')->paginate(self::PER_PAGE, page: $this->number($r));

        // This list adds the folder itself, so it gets the file name only.
        return $this->pages($list, fn ($l) => $this->lawyer($l, true));
    }

    public function featured(Request $r)
    {
        return $this->data($this->open()->where('is_featured', true)->orderBy('id')->limit($this->limit($r))->get()->map(fn ($l) => $this->lawyer($l)));
    }

    public function topRated(Request $r)
    {
        return $this->data($this->open()->orderByDesc('reviews_avg_rating')->orderBy('id')->limit($this->limit($r))->get()->map(fn ($l) => $this->lawyer($l)));
    }

    public function categories()
    {
        return $this->data(ConMainCategory::with('categories')->orderBy('id')->get()->map(fn ($m) => [
            'id' => $m->id, 'name' => $m->name, 'description' => '', 'slug' => Str::slug($m->name), 'is_active' => 1, 'is_featured' => 1, 'icon' => basename((string) $m->icon) ?: 'none.png', 'image' => null,
            'categories' => $m->categories->map(fn ($c) => $this->category($c)),
        ] + $this->dates($m)));
    }

    public function firms(Request $r)
    {
        $list = ConFirm::where('is_active', true)->with(['lawyers' => fn ($q) => $this->rated($q->open())])->orderByDesc('is_featured')->orderBy('id')->paginate(self::PER_PAGE, page: $this->number($r));

        return $this->pages($list, function (ConFirm $f) {
            $categories = $f->lawyers->flatMap->categories->unique('id')->values();

            return [
                'id' => $f->id, 'user_id' => null, 'country_id' => null, 'state_id' => null, 'city_id' => null, 'name' => $f->name, 'first_name' => $f->name, 'last_name' => '',
                'law_firm_name' => $f->name, 'law_firm_website' => $f->website, 'description' => (string) $f->description, 'address_line_1' => $f->address, 'address_line_2' => '',
                'user_name' => $f->slug, 'zip_code' => '', 'is_approved' => 1, 'approved_at' => (string) $f->created_at, 'is_active' => 1, 'is_featured' => (int) $f->is_featured, 'icon' => null,
                'image' => $f->image ? '/storage/'.$f->image : null, 'cover_image' => null, 'rating' => round((float) $f->lawyers->avg('reviews_avg_rating'), 1), 'booked_appointments' => 0,
                'law_firm_modules' => [], 'law_firm_settings' => null, 'law_firm_category_ids' => $categories->pluck('id'), 'law_firm_categories' => $categories->map(fn ($c) => $this->category($c)),
                'law_firm_lawyers' => $f->lawyers->map(fn ($l) => $this->lawyer($l)),
            ] + $this->dates($f);
        });
    }

    public function posts(Request $r)
    {
        $list = ConPost::where('is_active', true)->with('lawyer')->latest()->orderByDesc('id')->paginate(self::PER_PAGE, page: $this->number($r));

        return $this->pages($list, fn ($p) => [
            'id' => $p->id, 'lawyer_id' => $p->con_lawyer_id, 'lawyer_name' => $p->lawyer?->name() ?? 'Super App', 'law_firm_id' => null, 'law_firm_name' => '', 'tag_ids' => [], 'tags' => [],
            'blog_category_id' => null, 'blog_category_name' => '', 'name' => $p->name, 'description' => $p->description, 'slug' => Str::slug($p->name).'-'.$p->id, 'is_active' => 1, 'is_featured' => 0,
            'icon' => null, 'image' => $p->image ? '/storage/'.$p->image : '/img/placeholder.png', 'created_at' => $p->created_at->format('d M Y, H:i'), 'updated_at' => $p->updated_at->format('d M Y, H:i'),
        ]);
    }

    public function reviews(Request $r, string $name)
    {
        $list = $this->open()->where('user_name', $name)->firstOrFail()->reviews()->with('user')->latest()->paginate(self::PER_PAGE, page: $this->number($r));

        return $this->reviewPages($list);
    }

    public function firmReviews(Request $r, string $name)
    {
        $firm = ConFirm::where('is_active', true)->where('slug', $name)->firstOrFail();

        return $this->reviewPages(ConReview::whereHas('lawyer', fn ($l) => $l->open()->where('con_firm_id', $firm->id))->with('user')->latest()->paginate(self::PER_PAGE, page: $this->number($r)));
    }

    /** Podcasts and broadcasts are not offered; the tabs get an empty list. */
    public function none(Request $r)
    {
        return $this->pages(new Paginator([], 0, self::PER_PAGE, 1, ['path' => $r->url()]), fn ($x) => $x);
    }

    public function contentPage(string $slug)
    {
        $p = Page::where('slug', $slug)->firstOrFail();

        return $this->data(['id' => $p->id, 'name' => $p->title, 'heading' => $p->title, 'description' => (string) str((string) $p->body)->sanitizeHtml(), 'slug' => $p->slug, 'is_active' => 1, 'is_default' => 0, 'is_featured' => 0, 'icon' => null, 'image' => null] + $this->dates($p));
    }

    // ---- Booking ----

    public function types(string $name)
    {
        $has = $this->open()->where('user_name', $name)->firstOrFail()->schedules->pluck('type')->unique();

        return $this->data($has->values()->map(fn ($t) => $this->type($t)));
    }

    public function schedule(Request $r, string $name)
    {
        $r->validate(['appointment_type_id' => 'required|integer', 'date' => 'required|date']);
        $lawyer = $this->open()->where('user_name', $name)->firstOrFail();
        $date = Carbon::parse($r->query('date'))->toDateString();
        $type = (int) $r->query('appointment_type_id');
        $row = $lawyer->schedules->first(fn ($s) => $s->type === $type && ($type === ConSchedule::CHAT || $s->day === Carbon::parse($date)->dayOfWeekIso - 1));

        $busy = $this->desk->busy($lawyer, $date);

        return $this->data(['schedule' => $row ? $this->scheduleData($row, fn ($start, $end) => ! AppointmentDesk::taken($busy, $date, $start, $end)) : null]);
    }

    /** The fee comes from the lawyer's timetable and is taken from the customer's wallet. */
    public function book(Request $r)
    {
        $d = $r->validate([
            'lawyer_id' => 'required|integer', 'appointment_type_id' => ['required', Rule::in(array_keys(ConSchedule::TYPES))], 'question' => 'required|string|max:5000',
            'date' => 'required|date|after_or_equal:today|before:+1 year', 'appointment_schedule_id' => 'required_unless:appointment_type_id,3|nullable|integer',
        ]);
        $lawyer = $this->open()->findOrFail($d['lawyer_id']);
        abort_if($lawyer->user_id === $r->user()->id, 422, 'You cannot book yourself');
        $type = (int) $d['appointment_type_id'];
        $date = Carbon::parse($d['date'])->toDateString();
        $slot = (int) ($d['appointment_schedule_id'] ?? 0);
        $row = $lawyer->schedules->first(fn ($s) => $s->type === $type && ($type === ConSchedule::CHAT || ($s->id === intdiv($slot, 10000) && $s->day === Carbon::parse($date)->dayOfWeekIso - 1)));
        $data = ['customer_id' => $r->user()->id, 'type' => $type, 'question' => $d['question'], 'fee' => $row?->fee ?? 0];
        abort_unless($row && ($type === ConSchedule::CHAT || in_array($slot % 10000, AppointmentDesk::cut($row->start_time, $row->end_time, $row->duration), true)), 422, 'Please choose one of the times shown');

        // Time and money together: if the wallet is short, the time stays free.
        $a = DB::transaction(function () use ($lawyer, $type, $date, $slot, $row, $data) {
            $a = $type === ConSchedule::CHAT ? $lawyer->appointments()->create($data + ['date' => $date])->refresh()
                : $this->desk->reserve($lawyer, $date, $slot % 10000, $slot % 10000 + $row->duration, $data)->refresh();
            $this->desk->pay($a, "Appointment #{$a->id} with {$lawyer->name()}");

            return $a;
        });
        $out = $this->appointment($a);

        return $this->data(['lawyer_id' => (string) $out['lawyer_id'], 'appointment_type_id' => (string) $out['appointment_type_id']] + $out, 'Appointment booked');
    }

    public function customerHistory(Request $r)
    {
        return $this->history(ConAppointment::where('customer_id', $r->user()->id), $r);
    }

    // ---- The lawyer's side ----

    public function lawyerHistory(Request $r)
    {
        return $this->history(ConAppointment::where('con_lawyer_id', $this->me($r)->id), $r);
    }

    /** 2 accept, 3 reject (money back), 5 completed (money to the lawyer). */
    public function changeStatus(Request $r, int $id)
    {
        $to = (int) $r->validate(['appointment_status_code' => 'required|in:2,3,5'])['appointment_status_code'];
        $a = $this->me($r)->appointments()->findOrFail($id);
        abort_if($to === ConAppointment::COMPLETED && $a->date->copy()->addMinutes($a->start_min ?? 0)->isFuture(), 422, 'You can do this once the appointment has started');
        $this->desk->move($a, $to === ConAppointment::COMPLETED ? [ConAppointment::ACCEPTED] : [ConAppointment::NEW], $to);

        return $this->data($this->appointment($a), 'Appointment updated');
    }

    /** Only days that are set: the screen marks every day it receives as chosen. */
    public function mySchedules(Request $r)
    {
        $type = (int) $r->query('appointment_type_id', 1);
        $days = $this->me($r)->schedules->where('type', $type)->whereNotNull('day')->mapWithKeys(fn ($s) => [ConSchedule::DAYS[$s->day] => $this->scheduleData($s)]);

        return $this->data((object) $days->all());
    }

    /** The chosen days replace the timetable of that kind of appointment. Slots are cut here, the list from the phone is not used. */
    public function saveSchedules(Request $r)
    {
        $me = $this->me($r);
        $d = $r->validate([
            'appointment_type_id' => ['required', Rule::in(array_keys(ConSchedule::TYPES))], 'fee' => 'required|numeric|between:0,100000',
            'selected_days' => 'required_unless:appointment_type_id,3|array|max:14', 'selected_days.*' => ['string', Rule::in(ConSchedule::DAYS)],
            'start_time' => 'required_unless:appointment_type_id,3|nullable|string', 'end_time' => 'required_unless:appointment_type_id,3|nullable|string',
            'interval' => 'required_unless:appointment_type_id,3|nullable|integer|between:5,240',
        ]);
        $type = (int) $d['appointment_type_id'];
        $rows = [['type' => $type, 'fee' => round($d['fee'], 2)]];
        if ($type !== ConSchedule::CHAT) {
            [$start, $end] = [AppointmentDesk::minutes($d['start_time']), AppointmentDesk::minutes($d['end_time'])];
            abort_unless($start !== null && $end !== null && $end - $start >= $d['interval'], 422, 'The end time must be after the start time');
            $rows = array_map(fn ($day) => $rows[0] + ['day' => array_search($day, ConSchedule::DAYS, true), 'start_time' => AppointmentDesk::clock($start), 'end_time' => AppointmentDesk::clock($end), 'duration' => (int) $d['interval']], array_values(array_unique($d['selected_days'])));
        }
        DB::transaction(function () use ($me, $type, $rows) {
            $me->schedules()->where('type', $type)->delete();
            $me->schedules()->createMany($rows);
        });

        return $this->data([], 'Schedule saved');
    }

    public function account(Request $r)
    {
        return $this->data(['login_info' => $this->lawyer($this->open(false)->findOrFail($this->me($r)->id))]);
    }

    public function saveProfile(Request $r)
    {
        $me = $this->me($r);
        $d = $r->validate([
            'first_name' => 'required|string|max:120', 'last_name' => 'nullable|string|max:120',
            'user_name' => ['nullable', 'string', 'max:80', 'regex:/^[A-Za-z0-9_-]+$/', Rule::unique('con_lawyers', 'user_name')->ignore($me->id)],
            'description' => 'nullable|string|max:5000', 'address_line_1' => 'nullable|string|max:255', 'address_line_2' => 'nullable|string|max:255', 'zip_code' => 'nullable|string|max:20',
            'image' => 'nullable|image|mimes:jpg,jpeg,png,webp|max:8192',
        ]);
        $data = ['first_name' => $d['first_name'], 'last_name' => $d['last_name'] ?? '', 'description' => $d['description'] ?? '', 'address_line_1' => $d['address_line_1'] ?? '', 'address_line_2' => $d['address_line_2'] ?? '', 'zip_code' => $d['zip_code'] ?? ''];
        if (filled($d['user_name'] ?? null)) {
            $data['user_name'] = $d['user_name'];
        }
        if ($r->hasFile('image')) {
            $data['image'] = $r->file('image')->store('lawyer-image', 'public');
        }
        $me->update($data);
        $r->user()->update(['name' => $me->name()]);

        return $this->data($this->lawyer($this->open(false)->findOrFail($me->id)), 'Profile saved');
    }

    // ---- Pictures at the addresses the app builds itself ----

    public function picture(string $file, string $folder)
    {
        $disk = Storage::disk('public');
        $path = $folder.'/'.basename($file);

        return $disk->exists($path) ? $disk->response($path, headers: ['Cache-Control' => 'public, max-age=86400']) : response()->file(public_path('img/placeholder.png'));
    }

    // ---- Helpers ----

    private function me(Request $r): ConLawyer
    {
        abort_unless($r->user()->type === 'lawyer', 403, 'Only lawyers can do this');

        return ConLawyer::for($r->user());
    }

    private function open(bool $onlyOpen = true): Builder
    {
        return $this->rated(ConLawyer::query()->when($onlyOpen, fn ($q) => $q->open()));
    }

    private function rated($q)
    {
        return $q->with('categories', 'user')->withAvg('reviews', 'rating');
    }

    /** The next page is asked for with a POST, so the number may be in the body. */
    private function number(Request $r): int
    {
        return max(1, (int) $r->input('page', 1));
    }

    private function limit(Request $r): int
    {
        return min(50, max(1, (int) $r->query('limit', 10)));
    }

    private function data(mixed $data, string $message = 'Done')
    {
        return response()->json(['data' => $data, 'success' => true, 'message' => $message]);
    }

    private function pages(LengthAwarePaginator $p, callable $map)
    {
        $a = $p->through($map)->toArray();
        // The app posts to `path` for the next page, so the filter has to stay in it.
        $slug = request()->query('lawyer_category');

        return $this->data([
            'data' => $a['data'],
            'links' => ['first' => $a['first_page_url'], 'last' => $a['last_page_url'], 'prev' => $a['prev_page_url'], 'next' => $a['next_page_url']],
            'meta' => ['path' => $a['path'].(is_string($slug) ? '?'.http_build_query(['lawyer_category' => $slug]) : ''),
                'links' => array_map(fn ($l) => ['url' => $l['url'], 'label' => (string) $l['label'], 'active' => $l['active']], $a['links'])] + collect($a)->only(['current_page', 'from', 'last_page', 'per_page', 'to', 'total'])->all(),
        ]);
    }

    private function reviewPages(LengthAwarePaginator $list)
    {
        return $this->pages($list, fn ($v) => ['id' => $v->id, 'rating' => $v->rating, 'experience' => $v->rating, 'communication' => $v->rating, 'service' => $v->rating, 'comment' => (string) $v->comment, 'is_active' => 1, 'customer' => ['name' => $v->user->name, 'image' => null]] + $this->dates($v));
    }

    private function dates($m): array
    {
        return ['created_at' => (string) $m->created_at, 'updated_at' => (string) $m->updated_at];
    }

    private function category($c): array
    {
        return ['id' => $c->id, 'name' => $c->name, 'description' => '', 'slug' => $c->slug, 'is_active' => 1, 'is_featured' => 0, 'icon' => null, 'image' => null] + $this->dates($c);
    }

    private function photo(?string $path): ?string
    {
        return $path ? '/storage/'.$path : null;
    }

    private function lawyer(ConLawyer $l, bool $fileOnly = false): array
    {
        $links = ['facebook_url', 'twitter_url', 'youtube_url', 'tiktok_url', 'linkedin_url', 'whatsapp_url', 'snapchat_url', 'instagram_url', 'pinterest_url', 'youtube_playlist_link', 'youtube_channel_link', 'instagram_profile_link', 'instagram_access_token', 'calendly_link'];

        return [
            'id' => $l->id, 'user_id' => $l->user_id, 'country_id' => null, 'state_id' => null, 'city_id' => null, 'name' => $l->name(), 'first_name' => $l->first_name, 'last_name' => $l->last_name,
            'description' => (string) $l->description, 'address_line_1' => $l->address_line_1, 'address_line_2' => $l->address_line_2, 'user_name' => $l->user_name, 'zip_code' => $l->zip_code,
            'is_approved' => 1, 'approved_at' => (string) $l->created_at, 'is_active' => (int) $l->is_active, 'is_online' => 0, 'is_featured' => (int) $l->is_featured, 'icon' => null,
            'image' => $fileOnly && $l->image ? basename($l->image) : $this->photo($l->image), 'cover_image' => null, 'rating' => round((float) $l->reviews_avg_rating, 1),
            'lawyer_settings' => array_fill_keys($links, ''), 'lawyer_category_ids' => $l->categories->pluck('id'), 'lawyer_categories' => $l->categories->map(fn ($c) => $this->category($c)),
        ] + $this->dates($l);
    }

    private function type(int $t): array
    {
        $kind = [1 => 'video', 2 => 'audio', 3 => 'chat'][$t];

        return ['id' => $t, 'display_name' => ConSchedule::TYPES[$t], 'description' => '', 'type' => $kind, 'is_schedule_required' => (int) ($t !== ConSchedule::CHAT), 'is_paid' => 1, 'is_active' => 1, 'created_at' => '', 'updated_at' => ''];
    }

    /** A slot's number is made of the timetable row and its start minute. */
    private function scheduleData(ConSchedule $s, ?callable $free = null): array
    {
        $slots = $s->day === null ? [] : array_map(fn ($m) => [
            'id' => $s->id * 10000 + $m, 'schedule_id' => $s->id, 'start_time' => AppointmentDesk::label($m), 'end_time' => AppointmentDesk::label($m + $s->duration), 'is_active' => (int) (! $free || $free($m, $m + $s->duration)),
        ] + $this->dates($s), AppointmentDesk::cut($s->start_time, $s->end_time, $s->duration));

        return [
            'id' => $s->id, 'lawyer_id' => $s->con_lawyer_id, 'law_firm_id' => null, 'appointment_type_id' => $s->type, 'fee' => $s->fee, 'day' => $s->day === null ? '' : ConSchedule::DAYS[$s->day], 'is_holiday' => 0,
            'start_time' => (string) $s->start_time, 'end_time' => (string) $s->end_time, 'slot_duration' => (int) $s->duration, 'type' => $this->type($s->type)['type'], 'appointment_type' => $this->type($s->type),
            // A taken time is left out: the booking screen has no way to show that it is taken.
            'schedule_slots' => $free ? array_values(array_filter($slots, fn ($x) => $x['is_active'])) : $slots,
        ] + $this->dates($s);
    }

    private function history(Builder $q, Request $r)
    {
        return $this->pages($q->with('customer', 'lawyer')->orderByDesc('date')->orderByDesc('id')->paginate(self::HISTORY, page: $this->number($r)), fn ($a) => $this->appointment($a));
    }

    private function appointment(ConAppointment $a): array
    {
        return [
            'id' => $a->id, 'customer_id' => $a->customer_id, 'customer_name' => $a->customer->name, 'customer_image' => $this->photo($a->customer->photo),
            'appointment_status_name' => ConAppointment::NAMES[$a->status], 'appointment_type_name' => ConSchedule::TYPES[$a->type], 'is_schedule_required' => (int) ($a->type !== ConSchedule::CHAT),
            'lawyer_id' => $a->con_lawyer_id, 'lawyer_name' => $a->lawyer->name(), 'lawyer_image' => $this->photo($a->lawyer->image), 'law_firm_id' => null, 'law_firm_name' => null, 'law_firm_image' => null,
            'date' => $a->date->format('Y-m-d'), 'start_time' => $a->start_min === null ? '' : AppointmentDesk::label($a->start_min), 'end_time' => $a->end_min === null ? '' : AppointmentDesk::label($a->end_min),
            'fee' => $a->fee, 'is_paid' => (int) $a->is_paid, 'appointment_type_id' => $a->type, 'question' => (string) $a->question, 'attachment_url' => null, 'appointment_status_code' => $a->status, 'messages' => [],
        ] + $this->dates($a);
    }
}
