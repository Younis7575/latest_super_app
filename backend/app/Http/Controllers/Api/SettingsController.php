<?php

namespace App\Http\Controllers\Api;

use App\Models\CancellationReason;
use App\Models\CarMake;
use App\Models\CarModel;
use App\Models\ContactMessage;
use App\Models\Faq;
use App\Models\Onboarding;
use App\Models\Setting;
use App\Models\VehicleType;
use App\Models\VendorType;
use App\Support\Present;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class SettingsController extends ApiController
{
    /** `strings` and `colors` drive most switches in the app; see lib/constants/app_*.dart. */
    public function settings()
    {
        $s = fn (string $k, mixed $d = '') => (string) Setting::get($k, $d);
        $on = fn (string $k, string $d = '1') => $s($k, $d) === '1';
        $primary = $s('color_primary', '#343434');
        $accent = $s('color_accent', '#FF11DA');

        return [
            'strings' => [
                'app_name' => $s('app_name', 'Super App'),
                'company_name' => $s('company_name', 'Super App'),
                'google_maps_key' => $s('google_maps_key'),
                'fcm_key' => '',
                'currency' => $s('currency', '$'),
                'country_code' => $s('country_code', 'PK'),
                'enble_otp' => $s('otp_gateway') === 'sms' ? '1' : '0',
                'enableOTPLogin' => $s('enable_otp_login', '0'),
                'otpGateway' => $s('otp_gateway') === 'sms' ? 'sms' : 'none',
                'enableProofOfDelivery' => $s('proof_of_delivery', '1'),
                'orderVerificationType' => $s('order_verification_type', 'code'),
                'enableDriverWallet' => $s('driver_wallet', '0'),
                'enableChat' => $s('enable_chat', '1'),
                'partnersCanRegister' => $s('partners_can_register', '1'),
                'enableEmailLogin' => true,
                'enableProfileUpdate' => true,
                'enableGoogleDistance' => '0',
                'enableSingleVendor' => '0',
                'isSingleVendorMode' => '0',
                'enabledVendorType' => (object) [],
                'enableMultipleVendorOrder' => $on('multi_vendor_order'),
                'enableReferSystem' => $s('enable_refer', '1'),
                'referAmount' => $s('refer_amount', '0'),
                'enableOrderTracking' => $s('order_tracking', '1'),
                'enableFatchByLocation' => $on('fetch_by_location', '0'),
                'showVendorTypeImageOnly' => $s('home_image_only', '0'),
                'enableUploadPrescription' => $s('upload_prescription', '1'),
                'enableParcelVendorByLocation' => '0',
                'enableParcelMultipleStops' => $s('parcel_multiple_stops', '1'),
                'maxParcelStops' => $s('parcel_max_stops', '3'),
                'what3wordsApiKey' => '',
                'androidDownloadLink' => $s('android_link'),
                'iosDownloadLink' => $s('ios_link'),
                'bannerHeight' => $s('banner_height', '150'),
                'emergencyContact' => $s('emergency_contact', '911'),
                'autoassignmentsystem' => 0,
                'driverSearchRadius' => $s('driver_search_radius', '10'),
                'maxDriverOrderAtOnce' => $s('max_driver_orders', '1'),
                'distanceCoverLocationUpdate' => '10',
                'timePassLocationUpdate' => '10',
                'alertDuration' => $s('alert_duration', '20'),
                'enableDriverTypeSwitch' => $s('driver_type_switch', '0'),
                'show_cart' => true,
                'auth' => ['googleLogin' => $on('google_login', '0'), 'appleLogin' => $on('apple_login', '0'), 'facebbokLogin' => $on('facebook_login', '0'), 'qrcodeLogin' => false],
                'taxi' => [
                    'canScheduleTaxiOrder' => $s('taxi_schedule', '0'),
                    'taxiMaxScheduleDays' => '2',
                    'drivingSpeed' => $s('driving_speed', '30'),
                    'showTaxiPickupInfo' => true,
                    'showTaxiDropoffInfo' => true,
                ] + (filled($s('taxi_booking_code')) ? ['requestBookingCode' => $s('taxi_booking_code')] : []),
                'finance' => [
                    'allowWallet' => $s('allow_wallet', '1'),
                    'allowWalletTransfer' => $s('wallet_transfer', '1'),
                    'enableLoyalty' => $s('enable_loyalty', '1'),
                    'point_to_amount' => $s('point_to_amount', '0.01'),
                    'amount_to_point' => $s('amount_to_point', '1'),
                    'delivery' => ['collectDeliveryCash' => '0'],
                ],
                'map' => ['useGoogleOnApp' => filled($s('google_maps_key')) ? '1' : '0'],
                'page' => ['settings' => [
                    'vendorDocumentCount' => '2', 'driverDocumentCount' => '2',
                    'vendorDocumentInstructions' => $s('vendor_documents', 'Business licence and owner ID'),
                    'driverDocumentInstructions' => $s('driver_documents', 'Driving licence and vehicle papers'),
                ]],
                'ui' => [
                    'showVendorPhone' => '1',
                    'categorySize' => ['w' => '60', 'h' => '60', 'row' => '4', 'text' => ['size' => '12']],
                    'chat' => ['canVendorChat' => '1', 'canCustomerChat' => '1', 'canDriverChat' => '1', 'canVendorChatSupportMedia' => true, 'canCustomerChatSupportMedia' => true, 'canDriverChatSupportMedia' => true],
                    'call' => ['canCustomerVendorCall' => '1', 'canCustomerDriverCall' => '1'],
                    'google' => ['searchByCountry' => false, 'searchByCountries' => ''],
                    'home' => [
                        'showBannerOnHomeScreen' => $on('home_banner'),
                        'showWalletOnHomeScreen' => $on('home_wallet'),
                        'bannerPosition' => $s('home_banner_position', 'top'),
                        'vendortypeListStyle' => $s('home_list_style', 'gridview'),
                        'vendortypePerRow' => $s('home_per_row', '2'),
                        'homeViewStyle' => $s('home_view_style', '1'),
                    ],
                ],
                'file_limit' => ['prescription' => ['file_limit' => 2, 'file_size_limit' => 2048]],
                'dynamic_link' => ['prefix' => $s('dynamic_link_prefix'), 'android' => 'com.superapp.creativeitpark', 'ios' => 'com.superapp.creativeitpark'],
                'upgrade' => ['customer' => ['android' => $s('android_build', '0'), 'ios' => $s('ios_build', '0'), 'force' => $s('force_upgrade', '0')]],
            ],
            'colors' => [
                'accentColor' => $accent, 'primaryColor' => $primary, 'primaryColorDark' => $s('color_primary_dark', '#1F1F1F'),
                'onboarding1Color' => '#000000', 'onboarding2Color' => '#000000', 'onboarding3Color' => '#000000',
                'onboardingIndicatorDotColor' => '#5A5A5A', 'onboardingIndicatorActiveDotColor' => $accent,
                'openColor' => '#1E8E4E', 'closeColor' => '#D32F2F', 'deliveryColor' => '#B26A00', 'pickupColor' => '#1565C0', 'ratingColor' => '#F5A623',
                'pendingColor' => '#0D6EFD', 'preparingColor' => '#B26A00', 'enrouteColor' => '#1E8E4E', 'readyColor' => '#1565C0',
                'failedColor' => '#D32F2F', 'cancelledColor' => '#D32F2F', 'deliveredColor' => '#1E8E4E', 'successfulColor' => '#1E8E4E',
            ],
        ];
    }

    public function onboarding(Request $r)
    {
        return Onboarding::where('is_active', true)->where('type', $r->query('type', 'customer'))->orderBy('sort')->get()
            ->map(fn ($o) => ['id' => $o->id, 'title' => $o->title, 'description' => (string) $o->description, 'photo' => Present::image($o->photo)]);
    }

    public function faqs(Request $r)
    {
        return Faq::where('is_active', true)->where('type', $r->query('type', 'customer'))->get()
            ->map(fn ($f) => ['id' => $f->id, 'title' => $f->title, 'body' => $f->body] + Present::dates($f));
    }

    public function vendorTypes()
    {
        return VendorType::where('is_active', true)->withExists('hub as is_hub')->orderBy('sort')->orderBy('id')->get()->map(fn ($t) => Present::vendorType($t));
    }

    public function vehicleTypes()
    {
        return VehicleType::where('is_active', true)->get()->map(fn ($t) => Present::vehicleType($t));
    }

    public function carMakes()
    {
        return CarMake::orderBy('name')->get(['id', 'name']);
    }

    public function carModels(Request $r)
    {
        return CarModel::when($r->query('car_make_id'), fn ($q, $id) => $q->where('car_make_id', $id))->orderBy('name')->get(['id', 'name', 'car_make_id']);
    }

    public function cancellationReasons(Request $r)
    {
        return CancellationReason::where('is_active', true)->where('type', $r->query('type') === 'taxi' ? 'taxi' : 'order')->get(['id', 'reason']);
    }

    /** The contact form. The app signs its request; a visitor of the website gives a name and an address. */
    public function contact(Request $r)
    {
        $u = $this->maybeUser() ?? Auth::guard('site')->user();
        $must = $u ? 'nullable' : 'required';
        $d = $r->validate([
            'message' => 'required|string|min:5|max:5000', 'name' => "{$must}|string|max:255", 'email' => "{$must}|email|max:255",
            'phone' => 'nullable|string|max:30', 'source' => 'nullable|in:website,app,lawyer',
        ]);
        // Nobody sees this field; only programs that fill in every field write into it.
        if (! $r->filled('homepage')) {
            ContactMessage::create([
                'user_id' => $u?->id, 'name' => $u?->name ?? $d['name'], 'email' => $u?->email ?? $d['email'], 'phone' => $u?->phone ?? $d['phone'] ?? null,
                'message' => $d['message'], 'source' => $d['source'] ?? 'website',
            ]);
        }

        return $this->ok('Thank you. We have received your message.', ['success' => true]);
    }
}
