<?php

namespace Database\Seeders;

use App\Models;
use App\Support\PageDrafts;
use Illuminate\Database\Seeder;

/** What the app cannot run without. Safe to run again: existing rows are left as they are. */
class CoreSeeder extends Seeder
{
    /** slug => name, colour, description. The slug picks the screen in navigation.service.dart, so it must not change. */
    public const APPS = [
        'commerce' => ['Mall', '#C2185B', 'Shop it all'],
        'food' => ['Eats', '#D84315', 'Hot meals'],
        'grocery' => ['Market', '#2E7D32', 'Daily needs'],
        'pharmacy' => ['MediDrop', '#00838F', 'Health store'],
        'booking' => ['Booking', '#5E35B1', 'Rooms and halls'],
        'service' => ['Assist', '#EF6C00', 'Home help'],
        'parcel' => ['SendIt', '#6D4C41', 'Send a parcel'],
        'taxi' => ['Ride', '#F9A825', 'Book a ride'],
        'betting' => ['Betting', '#1B5E20', 'Match bets'],
        'news' => ['News', '#37474F', 'World news'],
        // Several slugs do not match their name. That is how the app maps them.
        'banking' => ['Live TV', '#B71C1C', 'Watch live'],
        'consulting' => ['Consulting', '#4E342E', 'Talk to a lawyer'],
        'weather' => ['Weather', '#0277BD', 'Your city'],
        'fundraising' => ['Fundraising', '#AD1457', 'Help a cause'],
        'ticket' => ['Tickets', '#6A1B9A', 'Cinema seats'],
        'streaming' => ['Movies', '#880E4F', 'Films and series'],
        'ebook' => ['Ebook', '#3E2723', 'Read books'],
        'astrology' => ['Astrology', '#311B92', 'Daily stars'],
        'social' => ['Connectify', '#1565C0', 'Meet and share'],
        'e_school' => ['Search Engine', '#00695C', 'Search the web'],
        'twitter' => ['Twitter', '#0288D1', 'Short posts'],
        'language' => ['Learning', '#558B2F', 'Learn a language'],
        'youtube' => ['YouTube', '#C62828', 'Watch videos'],
        'slug1' => ['Reddit', '#E64A19', 'Join groups'],
        'slug3' => ['Hot or Not', '#D81B60', 'Meet people'],
        'chatbot' => ['Chatbot', '#455A64', 'Ask anything'],
        'social2' => ['Instagram', '#8E24AA', 'Photos and stories'],
        'bike_rental' => ['Podcast', '#4527A0', 'Listen in'],
        'music' => ['Music', '#AA00FF', 'Play songs'],
        'doctor' => ['Doctor', '#00897B', 'Book a doctor'],
        'mobile_banking' => ['Banking', '#0D47A1', 'Send money'],
        'fitness' => ['Fitness', '#BF360C', 'Diet and workout'],
        'calendar' => ['Calendar', '#1976D2', 'Plan your days'],
        'zoom' => ['Zoom', '#1E88E5', 'Video calls'],
        'interior_design' => ['Interior Design', '#795548', 'Home ideas'],
        'bike' => ['Bike', '#FF6F00', 'Rent a bike'],
        'vehicle_rental' => ['Bike Rental', '#00796B', 'Rent a vehicle'],
        'carlink' => ['Carlink', '#283593', 'Cars from owners'],
        'school' => ['E-School', '#2E7D32', 'Classes'],
    ];

    /** key => label, value, group, help */
    public const SETTINGS = [
        'app_name' => ['App name', 'Super App', 'General', null],
        'company_name' => ['Company name', 'Super App', 'General', null],
        'currency' => ['Currency symbol', '$', 'General', null],
        'currency_code' => ['Currency code', 'USD', 'General', null],
        'country_code' => ['Default country', 'PK', 'General', 'Two letters, for example PK'],
        'emergency_contact' => ['Emergency phone number', '15', 'General', null],
        'color_primary' => ['Main colour', '#343434', 'Look', null],
        'color_primary_dark' => ['Dark colour', '#1F1F1F', 'Look', null],
        'color_accent' => ['Accent colour', '#FF11DA', 'Look', null],
        'home_per_row' => ['Apps per row on home', '2', 'Look', null],
        'home_list_style' => ['Home list style', 'gridview', 'Look', 'gridview, listview or both'],
        'home_view_style' => ['Home layout', '1', 'Look', '1, 2 or 3'],
        'home_banner' => ['Show banners on home', '1', 'Look', '1 = yes, 0 = no'],
        'home_banner_position' => ['Banner position', 'top', 'Look', 'top or bottom'],
        'home_wallet' => ['Show wallet on home', '1', 'Look', '1 = yes, 0 = no'],
        'google_maps_key' => ['Google Maps key', '', 'Keys', 'Leave empty: maps, addresses and routes come from OpenStreetMap for free'],
        'firebase_project_number' => ['Google project number', '', 'Keys', 'Used to check Google sign-in'],
        'twilio_sid' => ['Twilio account SID', '', 'Keys', 'For SMS codes'],
        'twilio_token' => ['Twilio auth token', '', 'Keys', 'For SMS codes'],
        'twilio_from' => ['Twilio sender number', '', 'Keys', 'For example +12025550123'],
        'map_address_url' => ['Address server (Nominatim)', 'https://nominatim.openstreetmap.org', 'Maps', 'The public server allows one question a second; use your own or a paid one before launch'],
        'map_search_url' => ['Address suggestions server (Photon)', 'https://photon.komoot.io', 'Maps', 'The public server is for light use'],
        'map_route_url' => ['Route line server (OSRM)', 'https://router.project-osrm.org', 'Maps', 'The public server is for testing only; use your own or a paid one before launch'],
        'otp_gateway' => ['Phone code on sign-up', 'none', 'Sign-in', 'none or sms (sms needs the three Twilio keys)'],
        'enable_otp_login' => ['Sign in with a phone code', '0', 'Sign-in', '1 = yes, 0 = no'],
        'google_login' => ['Google sign-in', '0', 'Sign-in', 'Needs the Google project number'],
        'apple_login' => ['Apple sign-in', '0', 'Sign-in', 'Needs Sign in with Apple on the Apple developer account'],
        'partners_can_register' => ['Drivers and vendors can sign up', '1', 'Partners', '1 = yes, 0 = no'],
        'auto_approve_partners' => ['Approve new drivers and vendors at once', '1', 'Partners', '1 = they can sign in straight away, 0 = you approve each one'],
        'vendor_commission' => ['Commission for new vendors (%)', '10', 'Partners', null],
        'taxi_commission' => ['Commission on rides (%)', '10', 'Partners', null],
        'driver_delivery_share' => ['Driver share of the delivery fee (%)', '100', 'Partners', null],
        'auto_dispatch' => ['Find a driver automatically', '1', 'Partners', '1 = yes, 0 = no'],
        'max_driver_orders' => ['Orders per driver at once', '1', 'Partners', null],
        'driver_type_switch' => ['Drivers can switch between rides and deliveries', '0', 'Partners', '1 = yes, 0 = no'],
        'driving_speed' => ['Average driving speed (km/h)', '30', 'Rides', 'Used to estimate the fare'],
        'multi_vendor_order' => ['Order from several shops at once', '1', 'Orders', '1 = yes, 0 = no'],
        'upload_prescription' => ['Prescription upload', '1', 'Orders', '1 = yes, 0 = no'],
        'parcel_max_stops' => ['Extra stops for a parcel', '3', 'Orders', null],
        'allow_wallet' => ['Wallet', '1', 'Wallet and points', '1 = on, 0 = off'],
        'wallet_transfer' => ['Wallet transfer', '1', 'Wallet and points', '1 = on, 0 = off'],
        'enable_loyalty' => ['Loyalty points', '1', 'Wallet and points', '1 = on, 0 = off'],
        'amount_to_point' => ['Points for 1 unit of money', '1', 'Wallet and points', null],
        'point_to_amount' => ['Money for 1 point', '0.01', 'Wallet and points', null],
        'enable_refer' => ['Invite a friend', '1', 'Wallet and points', '1 = on, 0 = off'],
        'refer_amount' => ['Reward for an invited friend\'s first order', '5', 'Wallet and points', null],
    ];

    public function run(): void
    {
        foreach (self::SETTINGS as $key => [$label, $value, $group, $help]) {
            Models\Setting::firstOrCreate(['key' => $key], compact('label', 'value', 'group', 'help'));
        }
        $i = 0;
        foreach (self::APPS as $slug => [$name, $color, $description]) {
            Models\VendorType::firstOrCreate(['slug' => $slug], [
                'name' => $name, 'color' => $color, 'description' => $description, 'logo' => 'demo/'.Art::name("app-{$slug}"),
                'sort' => ++$i, 'has_banners' => in_array($slug, ['commerce', 'food', 'grocery', 'pharmacy', 'booking', 'service'], true),
            ]);
        }
        foreach ([['Cash on delivery', 'cash', true, 'Pay when you receive it', 'pay-cash'], ['Wallet', 'wallet', false, 'Pay from your wallet balance', 'pay-wallet']] as [$name, $slug, $cash, $text, $photo]) {
            Models\PaymentMethod::firstOrCreate(['slug' => $slug], ['name' => $name, 'is_cash' => $cash, 'instruction' => $text, 'photo' => 'demo/'.Art::name($photo)]);
        }
        foreach (['order' => ['Ordered by mistake', 'Taking too long', 'Want to change my order', 'custom'], 'taxi' => ['Driver is too far', 'Changed my plans', 'Wrong pickup location', 'custom']] as $type => $reasons) {
            foreach ($reasons as $reason) {
                Models\CancellationReason::firstOrCreate(compact('type', 'reason'));
            }
        }
        foreach ([['Everything in one app', 'Shopping, food, rides and much more.', 'on-shop'], ['Rides and deliveries', 'Book a ride or send a parcel in a few taps.', 'on-ride'], ['Pay your way', 'Pay with cash or your wallet.', 'on-pay']] as $n => [$title, $description, $photo]) {
            foreach (['customer', 'driver', 'vendor'] as $type) {
                Models\Onboarding::firstOrCreate(compact('title', 'type'), ['description' => $description, 'photo' => 'demo/'.Art::name($photo), 'sort' => $n]);
            }
        }
        $drafts = PageDrafts::all(Models\Setting::get('app_name', 'Super App'));
        foreach (['privacy' => 'Privacy policy', 'terms' => 'Terms and conditions', 'contact' => 'Contact us', 'support' => 'Support'] as $slug => $title) {
            Models\Page::firstOrCreate(['slug' => $slug], ['title' => $title, 'body' => PageDrafts::EMPTY, 'draft' => $drafts[$slug]]);
        }
        Models\Page::firstOrCreate(['slug' => 'about'], ['title' => 'About us', 'body' => '<p>One app for shops, food, rides, doctors, lawyers and many more services.</p>']);
        foreach ([['Mini', 'mini', 2, 0.6, 0.10, 3, 'veh-mini'], ['Sedan', 'sedan', 3, 0.9, 0.15, 5, 'veh-sedan'], ['Bike', 'bike', 1, 0.3, 0.05, 1.5, 'veh-bike']] as [$name, $slug, $base, $km, $min, $least, $photo]) {
            Models\VehicleType::firstOrCreate(['slug' => $slug], ['name' => $name, 'base_fare' => $base, 'distance_fare' => $km, 'time_fare' => $min, 'min_fare' => $least, 'photo' => 'demo/'.Art::name($photo)]);
        }
        foreach (['Toyota' => ['Corolla', 'Yaris', 'Prius'], 'Honda' => ['Civic', 'City', 'CD 70'], 'Suzuki' => ['Alto', 'Cultus', 'Swift'], 'Hyundai' => ['Elantra', 'Tucson']] as $make => $models) {
            $m = Models\CarMake::firstOrCreate(['name' => $make]);
            foreach ($models as $name) {
                $m->carModels()->firstOrCreate(['name' => $name]);
            }
        }
        foreach ([['Documents', 'Letters and papers', 'pkg-doc'], ['Small box', 'Up to 5 kg', 'pkg-small'], ['Large box', 'Up to 30 kg', 'pkg-large']] as [$name, $description, $photo]) {
            Models\PackageType::firstOrCreate(['name' => $name], ['description' => $description, 'photo' => 'demo/'.Art::name($photo)]);
        }
    }
}
