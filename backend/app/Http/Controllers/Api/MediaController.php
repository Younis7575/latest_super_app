<?php

namespace App\Http\Controllers\Api;

use App\Models\Category;
use App\Models\Ebook;
use App\Models\Movie;
use App\Models\MovieTicket;
use App\Support\Present;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

/** Cinema tickets and e-books. */
class MediaController extends ApiController
{
    /** Category type numbers that are written into the app. */
    private const TYPES = [10 => 'ticket', 24 => 'ebook'];

    public function categories(int $type)
    {
        abort_unless(isset(self::TYPES[$type]), 404, 'Not found');
        $list = Category::where('is_active', true)->whereNull('parent_id')->whereHas('vendorType', fn ($q) => $q->where('slug', self::TYPES[$type]))->orderBy('sort')->get();

        return ['data' => $list->map(fn ($c) => [
            'id' => $c->id, 'name' => $c->name, 'is_active' => 1, 'vendor_type_id' => $c->vendor_type_id, 'main_slug' => self::TYPES[$type],
            'color' => (string) $c->color, 'in_order' => $c->sort, 'photo' => Present::image($c->photo),
        ])];
    }

    public function movies(?int $category = null)
    {
        $list = Movie::where('is_active', true)->with('cinemaRoom')->when($category, fn ($q) => $q->where('category_id', $category))->latest('id')->get();

        return ['data' => $list->map(fn ($m) => [
            'id' => $m->id, 'name' => $m->name, 'details' => (string) $m->details, 'duration' => $m->duration, 'image' => basename($m->image ?: 'none'),
            'categories_id' => $m->category_id, 'room' => $m->cinema_room_id, 'rooms' => ['id' => $m->cinema_room_id, 'name' => $m->cinemaRoom->name],
            'status' => '1', 'm_status' => '1', 'created_at' => $m->created_at->toISOString(), 'updated_at' => $m->updated_at->toISOString(), 'deleted_at' => null,
        ])];
    }

    /** One hall plan: rows A to E with 8 seats. The app asks for it without naming a film. */
    public function chairs()
    {
        return ['data' => array_map(fn ($s) => ['docId' => $s, 'seatNo' => $s, 'roomId' => '', 'fullness' => 0], self::seats())];
    }

    public function book(Request $r)
    {
        $d = $r->validate(['movie_id' => 'required|integer', 'session' => 'required|string|max:20', 'history' => 'required|string|max:60', 'chair' => 'required|string|max:400']);
        $movie = Movie::where('is_active', true)->findOrFail($d['movie_id']);
        $seats = array_values(array_unique(array_filter(array_map('trim', explode(',', $d['chair'])))));
        abort_if(! $seats || array_diff($seats, self::seats()), 422, 'Please choose your seats again');

        try {
            $ticket = DB::transaction(function () use ($r, $d, $movie, $seats) {
                $show = ['cinema_room_id' => $movie->cinema_room_id, 'session' => $d['session'], 'day' => $d['history']];
                $t = MovieTicket::create($show + ['user_id' => $r->user()->id, 'movie_id' => $movie->id]);
                $t->seats()->createMany(array_map(fn ($s) => $show + ['seat' => $s], $seats));

                return $t;
            });
        } catch (UniqueConstraintViolationException) {
            abort(400, 'One of these seats is already taken. Please choose another one.');
        }

        return $this->ok('Ticket booked', ['data' => [$this->ticket($ticket)]]);
    }

    public function tickets(Request $r)
    {
        return ['data' => MovieTicket::where('user_id', $r->user()->id)->with(['movie', 'cinemaRoom', 'seats'])->latest('id')->get()->map($this->ticket(...))];
    }

    public function ebooks(?int $category = null)
    {
        $list = Ebook::where('is_active', true)->when($category, fn ($q) => $q->where('category_id', $category))->latest('id')->get();

        return ['data' => $list->map(fn ($b) => [
            'id' => $b->id, 'name' => $b->name, 'author_name' => $b->author_name, 'description' => (string) $b->description, 'category_id' => $b->category_id,
            'poster' => basename($b->poster ?: 'none'), 'file_type' => $b->pdf ? 'pdf' : 'url', 'pdf' => $b->pdf ? url('storage/'.$b->pdf) : '',
            'url' => $b->url ?: ($b->pdf ? url('storage/'.$b->pdf) : ''), 'publish_date' => (string) $b->publish_date?->toDateString(),
        ])];
    }

    private static function seats(): array
    {
        return collect(range('A', 'E'))->crossJoin(range(1, 8))->map(fn ($x) => $x[0].$x[1])->all();
    }

    private function ticket(MovieTicket $t): array
    {
        return [
            'id' => $t->id, 'user_id' => $t->user_id, 'movie_id' => $t->movie_id, 'room_id' => $t->cinema_room_id, 'history' => $t->day,
            'session' => ['name' => $t->session], 'chair' => $t->seats->pluck('seat')->join(','), 'movie' => ['name' => $t->movie->name], 'room' => ['name' => $t->cinemaRoom->name],
        ];
    }
}
