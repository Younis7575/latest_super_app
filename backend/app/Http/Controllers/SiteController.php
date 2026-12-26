<?php

namespace App\Http\Controllers;

use App\Models\Page;
use App\Models\VendorType;

/** The public website: an overview of the project. Nothing can be ordered here and nobody signs in. */
class SiteController extends Controller
{
    /** The apps by subject, in the order of the page. An app that is in no list is shown under "More". */
    private const GROUPS = [
        'shopping' => ['Shopping and food', 'Restaurants, groceries, medicine and fashion, brought to the door.', ['food', 'fashion', 'commerce', 'grocery_shop', 'grocery', 'deals', 'auctions', 'second_hand', 'pharmacy', 'pharmacy_store']],
        'rides' => ['Rides and delivery', 'Get somewhere, rent something with wheels, or send a parcel.', ['carlink', 'taxi', 'car_rental', 'bike', 'parking', 'ev_charging', 'vehicle_rental', 'courier', 'parcel', 'home_delivery']],
        'travel' => ['Travel and going out', 'Rooms, flights, guided trips, cinema seats and events.', ['hotel', 'flights', 'tours', 'events', 'booking', 'ticket']],
        'health' => ['Health', 'Doctors, tests at home, exercise and a private place for records.', ['wellness', 'doctor', 'fitness', 'lab_tests', 'health_records']],
        'money' => ['Money', 'One wallet to save, send, pay bills and give.', ['digital_wallet', 'money_transfer', 'bills', 'fundraising', 'mobile_banking']],
        'home' => ['Home and services', 'Good people for repairs and advice, and ideas for every room.', ['home_services', 'real_estate', 'interior_planner', 'service', 'interior_design', 'consulting']],
        'learning' => ['Learning and work', 'School, courses, languages and the next job.', ['courses', 'language_lessons', 'school', 'jobs', 'language']],
        'fun' => ['Watch, listen and play', 'Films, music, radio, books and games.', ['radio', 'streaming', 'gaming', 'music', 'ebook', 'betting', 'astrology', 'banking', 'youtube', 'bike_rental']],
        'people' => ['People', 'Chat, call and share pictures and posts.', ['chat', 'social', 'video_call', 'slug1', 'social2', 'slug3', 'twitter', 'zoom']],
        'tools' => ['Everyday tools', 'Notes, tasks, files, translations and helpers for the day.', ['notes', 'ai_tools', 'tasks', 'translator', 'weather', 'cloud_storage', 'calendar', 'news', 'chatbot', 'e_school']],
    ];

    public function home()
    {
        $types = VendorType::where('is_active', true)->orderBy('sort')->orderBy('id')->get()->toBase()->keyBy('slug');
        $groups = collect(self::GROUPS)->map(fn ($g) => ['name' => $g[0], 'text' => $g[1], 'apps' => collect($g[2])->map(fn ($slug) => $types->get($slug))->filter()]);
        $groups['more'] = ['name' => 'More', 'text' => 'New in the app.', 'apps' => $types->except(collect(self::GROUPS)->flatMap(fn ($g) => $g[2])->all())];

        return view('site.home', ['count' => $types->count(), 'groups' => $groups->filter(fn ($g) => $g['apps']->isNotEmpty())]);
    }

    /** The app opens the same pages in its web view ("bare": without the menu of the website). */
    public function page(string $slug, bool $bare = false)
    {
        return view('page', ['page' => Page::where('slug', $slug)->firstOrFail(), 'bare' => $bare, 'form' => in_array($slug, ['contact', 'support'], true)]);
    }
}
