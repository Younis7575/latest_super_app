<?php

namespace Tests\Feature\Apps;

use App\Models\CarRentalBooking;
use App\Models\CarRentalCar;
use App\Models\CarRentalCoupon;
use App\Models\CarRentalPayout;
use App\Models\Setting;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class CarlinkTest extends TestCase
{
    use RefreshDatabase;

    protected bool $seed = true;

    private const CUSTOMER = 'customer@superapp.test';

    private const OWNER = 'driver@gmail.com';

    private const OTHER = 'vendor@superapp.test';

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('public');
        cache()->flush();
    }

    public function call($method, $uri, $parameters = [], $cookies = [], $files = [], $server = [], $content = null)
    {
        $this->app['auth']->forgetGuards();

        return parent::call($method, $uri, $parameters, $cookies, $files, $server, $content);
    }

    private function as(string $email): static
    {
        return $this->withToken(User::where('email', $email)->first()->createToken('t')->plainTextToken);
    }

    /** These screens need status 200 for everything; the envelope holds the result. */
    private function yes(string $path, array $body = [])
    {
        return $this->postJson("/api/{$path}", $body)->assertOk()->assertJsonPath('ResponseMsg', fn ($m) => is_string($m))->assertJsonPath('Result', 'true')->assertJsonPath('ResponseCode', '200');
    }

    private function no(string $path, array $body, string $code)
    {
        return $this->postJson("/api/{$path}", $body)->assertOk()->assertJsonPath('Result', 'false')->assertJsonPath('ResponseCode', $code);
    }

    private function balance(string $email): float
    {
        return (float) User::where('email', $email)->first()->wallet->balance;
    }

    private function car(string $title = 'City Hatch'): CarRentalCar
    {
        return CarRentalCar::where('title', $title)->first();
    }

    /** What review_summery.dart sends; its amounts are made up on purpose. */
    private function trip(array $more = [], int $from = 3, int $to = 4): array
    {
        return $more + [
            'uid' => '1', 'car_id' => (string) $this->car()->id, 'car_price' => '1', 'price_type' => 'days', 'pickup_date' => today()->addDays($from)->toDateString(), 'pickup_time' => '9:5:0',
            'return_date' => today()->addDays($to)->toDateString(), 'return_time' => '10:0:0', 'cou_id' => '5', 'cou_amt' => '0', 'wall_amt' => '0', 'total_day_or_hr' => '1', 'subtotal' => '1',
            'tax_per' => '0', 'tax_amt' => '0', 'o_total' => '0', 'p_method_id' => '1', 'transaction_id' => '0', 'type_id' => '1', 'brand_id' => '1', 'book_type' => 'Without', 'city_id' => '1',
        ];
    }

    private function newCar(array $more = []): array
    {
        $car = $this->car();

        return $more + [
            'uid' => '1', 'car_number' => 'ABC-1', 'car_status' => '1', 'car_rating' => '5', 'total_seat' => '4', 'car_ac' => '1', 'car_title' => 'Mine', 'driver_name' => 'D', 'driver_mobile' => '+92 300', 'car_gear' => '1',
            'car_facility' => implode(',', $car->facility_ids), 'car_type' => (string) $car->type_id, 'car_brand' => (string) $car->brand_id, 'car_available' => '', 'car_rent_price' => '30', 'car_rent_price_driver' => '45',
            'engine_hp' => '90', 'price_type' => '0', 'fuel_type' => '4', 'car_desc' => 'Nice', 'pick_address' => 'Lahore', 'pick_lat' => '31.5', 'pick_lng' => '74.3', 'total_km' => '100', 'min_hrs' => '1', 'size' => '1',
        ];
    }

    private function send(string $path, array $body)
    {
        return $this->post("/api/{$path}", $body, ['Accept' => 'application/json'])->assertOk();
    }

    public function test_both_apps_open_with_text_values(): void
    {
        $h = $this->yes('home_data.php', ['uid' => '0', 'lats' => '31.52', 'longs' => '74.35', 'cityid' => '0'])->assertJsonPath('is_block', '0')->assertJsonPath('tax', '0')->assertJsonPath('show_add_car', '0')
            ->assertJsonCount(3, 'FeatureCar')->assertJsonCount(5, 'Recommend_car')->assertJsonCount(2, 'banner')->json();
        foreach ($h['FeatureCar'][0] as $k => $v) {
            $this->assertIsString($v, $k);
        }
        $this->assertIsArray($h['Recommend_car'][0]['car_img']);
        $this->assertStringStartsWith('storage/', $h['banner'][0]['img']);
        $this->yes('home_data.php', ['uid' => '0', 'cityid' => (string) $this->car('Family SUV')->city_id])->assertJsonCount(1, 'Recommend_car');
        foreach (['car-types' => 'cartypelist', 'cartype.php' => 'cartypelist', 'car-brands' => 'carbrandlist', 'carbrand.php' => 'carbrandlist', 'citylist.php' => 'citylist', 'facilitylist.php' => 'facilitylist', 'pagelist.php' => 'pagelist',
            'faq.php' => 'FaqData', 'paymentgateway.php' => 'paymentdata', 'u_couponlist.php' => 'couponlist', 'view_all_feature.php' => 'FeatureCar', 'view_all_popular.php' => 'Recommend_car', 'citywisecar.php' => 'FeatureCar'] as $path => $key) {
            $this->assertNotEmpty($this->yes($path)->json($key), $path);
        }
        $car = $this->car();
        $this->yes('typewisecar.php', ['type_id' => (string) $car->type_id])->assertJsonCount(2, 'FeatureCar');
        $this->yes('brandwisecar.php', ['brand_id' => (string) $car->brand_id])->assertJsonCount(2, 'FeatureCar');
        $i = $this->yes('car_info.php', ['uid' => '0', 'car_id' => (string) $car->id])->assertJsonPath('carinfo.IS_FAVOURITE', 0)->json();
        $this->assertSame(substr_count($i['carinfo']['car_facility'], ','), substr_count($i['carinfo']['facility_img'], ','));
        $this->assertCount(2, $i['carinfo']['car_img']);
        $this->no('car_info.php', ['car_id' => '99999'], '404');
    }

    public function test_guests_see_nothing_private(): void
    {
        foreach (['book_history.php' => 'book_history', 'my_book_history.php' => 'book_history', 'bike/rentedbyme/%7Bid%7D' => 'book_history', 'get-favourite-cars' => 'FeatureCar', 'get-car-list' => 'mycarlist', 'wallet_report.php' => 'Walletitem', 'payout_list.php' => 'Payoutlist', 'u_notification_list.php' => 'NotificationData'] as $path => $key) {
            $this->yes($path, ['uid' => '1'])->assertJsonCount(0, $key);
        }
        foreach (['bike/rent' => $this->trip(), 'book_now.php' => $this->trip(), 'rental/add-bike' => $this->newCar(), 'add_car.php' => $this->newCar(), 'u_dashboard.php' => ['uid' => '1'], 'profile_edit.php' => ['name' => 'x'], 'cancel.php' => ['book_id' => '1'], 'request_withdraw.php' => ['amt' => '10'], 'u_fav.php' => ['car_id' => '1']] as $path => $body) {
            $this->no($path, $body, '401');
        }
    }

    public function test_booking_uses_server_prices_and_blocks_overlaps(): void
    {
        $this->as(self::CUSTOMER);
        $this->yes('bike/rent', $this->trip(['wall_amt' => '20']));
        $b = CarRentalBooking::first();
        $this->assertEquals([2, 50, 50, 20, 30], [$b->units, $b->subtotal, $b->due_amount + $b->wallet_amount, $b->wallet_amount, $b->due_amount]);
        $this->assertEquals(180, $this->balance(self::CUSTOMER));
        $this->yes('book_range.php', ['car_id' => $b->car_id])->assertJsonCount(1, 'bookeddate');

        $this->as(self::OTHER)->no('book_now.php', $this->trip([], 4, 6), '409');
        $this->no('book_now.php', $this->trip([], 1, 9), '409');
        $this->yes('book_now.php', $this->trip([], 5, 6));
        $this->no('book_now.php', $this->trip([], 9, 8), '422');
        $this->no('book_now.php', $this->trip([], -5, 8), '422');
        // More than the wallet holds: no booking and no money moved.
        $this->no('book_now.php', $this->trip(['wall_amt' => '9999', 'car_id' => (string) $this->car('Family SUV')->id], 10, 90), '400');
        $this->assertSame(2, CarRentalBooking::count());
        $this->as(self::OWNER)->no('book_now.php', $this->trip([], 20, 21), '400');
    }

    public function test_hourly_price_minimum_tax_and_driver(): void
    {
        Setting::where('key', 'car_rental_tax')->update(['value' => '10']);
        cache()->flush();
        $day = today()->addDays(3)->toDateString();
        $t = ['car_id' => (string) $this->car('Electric One')->id, 'price_type' => 'hr', 'return_date' => $day, 'pickup_time' => '10:0:0', 'book_type' => 'With'];
        $this->as(self::CUSTOMER)->no('book_now.php', $this->trip($t + ['return_time' => '11:0:0']), '400');
        $this->yes('book_now.php', $this->trip($t + ['return_time' => '13:30:0']));
        $b = CarRentalBooking::first();
        $this->assertEquals([3, 42, 4.2, 46.2], [$b->units, $b->subtotal, $b->tax, $b->due_amount]);
    }

    public function test_coupon_is_checked_and_used_once(): void
    {
        $id = (string) CarRentalCoupon::first()->id;
        $this->as(self::CUSTOMER)->yes('u_check_coupon.php', ['cid' => $id]);
        $this->no('book_now.php', $this->trip(['cou_id' => '999', 'cou_amt' => '5']), '400');
        $this->no('book_now.php', $this->trip(['cou_id' => $id, 'cou_amt' => '5'], 3, 3), '400'); // 25 is under the minimum of 30
        $this->yes('book_now.php', $this->trip(['cou_id' => $id, 'cou_amt' => '45', 'wall_amt' => '500']));
        $b = CarRentalBooking::first();
        $this->assertEquals([5, 45, 0], [$b->discount, $b->wallet_amount, $b->due_amount]);
        $this->yes('book_details.php', ['book_id' => $b->id])->assertJsonPath('book_details.0.transaction_id', '0')->assertJsonPath('book_details.0.o_total', '0')->assertJsonPath('book_details.0.wall_amt', '45');
        $this->no('book_now.php', $this->trip(['cou_id' => $id, 'cou_amt' => '5'], 10, 12), '400');
        $this->yes('u_couponlist.php')->assertJsonCount(0, 'couponlist');
    }

    public function test_cancel_refunds_once_and_only_your_own(): void
    {
        $this->as(self::CUSTOMER)->yes('book_now.php', $this->trip(['wall_amt' => '50']));
        $id = CarRentalBooking::value('id');
        $this->as(self::OTHER)->no('cancel.php', ['book_id' => $id, 'cancle_reason' => 'x'], '404');
        $this->no('get-car-booking-details', ['book_id' => $id], '404');
        $this->no('my_book_details.php', ['book_id' => $id], '404');
        $this->as(self::CUSTOMER)->yes('cancel.php', ['book_id' => $id, 'cancle_reason' => 'Plans changed']);
        $this->no('cancel.php', ['book_id' => $id], '400');
        $this->assertEquals(200, $this->balance(self::CUSTOMER));
        $this->yes('book_history.php', ['status' => 'Past'])->assertJsonCount(1, 'book_history');
        $this->yes('book_now.php', $this->trip());
    }

    public function test_a_whole_trip_and_the_owners_payout(): void
    {
        $photos = fn () => ['carint0' => UploadedFile::fake()->image('a.jpg'), 'carext0' => UploadedFile::fake()->image('b.jpg')];
        $this->as(self::CUSTOMER)->yes('book_now.php', $this->trip(['wall_amt' => '50']));
        $b = CarRentalBooking::first();
        $id = ['book_id' => (string) $b->id, 'uid' => '1'];
        $mine = $this->yes('get-car-booking-details', $id)->json('book_details.0');
        $this->assertStringNotContainsString('otp', implode(',', array_keys($mine)));
        $this->send('pickup.php', $id + $photos())->assertJsonPath('Result', 'false');
        $this->no('u_rate_update.php', $id + ['total_rate' => '5', 'rate_text' => 'Great'], '400');

        $otp = $this->as(self::OWNER)->yes('my_book_details.php', $id)->json('book_details.0');
        $this->as(self::CUSTOMER)->no('otp_verify.php', $id + ['status' => 'Pickup', 'otp' => $otp['pick_otp'] === '1111' ? '2222' : '1111'], '400');
        $this->yes('otp_verify.php', $id + ['status' => 'Pickup', 'otp' => $otp['pick_otp']]);
        $this->send('pickup.php', $id + ['carint0' => UploadedFile::fake()->create('a.php', 5), 'carext0' => UploadedFile::fake()->image('b.jpg')])->assertJsonPath('ResponseCode', '422');
        $this->send('pickup.php', $id + $photos())->assertJsonPath('Result', 'true');
        $this->no('cancel.php', $id, '400');
        $this->no('drop.php', $id, '400');
        $this->yes('otp_verify.php', $id + ['status' => 'Drop', 'otp' => $otp['drop_otp']]);
        $this->yes('drop.php', $id);
        $this->no('complete_book.php', $id, '404');
        $this->as(self::OWNER)->yes('complete_book.php', $id);
        $this->no('complete_book.php', $id, '400');

        $this->as(self::CUSTOMER)->no('u_rate_update.php', $id + ['total_rate' => '5', 'rate_text' => ''], '422');
        $this->yes('u_rate_update.php', $id + ['total_rate' => '4.0', 'rate_text' => 'Great']);
        $this->no('u_rate_update.php', $id + ['total_rate' => '1.0', 'rate_text' => 'Again'], '400');
        $this->yes('ratelist.php', ['car_id' => $b->car_id])->assertJsonPath('reviewdata.0.user_rate', '4');
        $this->yes('car_info.php', ['car_id' => $b->car_id])->assertJsonPath('carinfo.car_rating', '4.0');

        $d = $this->as(self::OWNER)->yes('u_dashboard.php')->assertJsonCount(6, 'report_data')->assertJsonPath('report_data.3.report_data', '50')->json('report_data');
        $this->assertIsString($d[5]['report_data']);
        $ask = ['r_type' => 'BANK Transfer', 'acc_number' => '1', 'bank_name' => 'B', 'acc_name' => 'N'];
        $this->no('request_withdraw.php', $ask + ['amt' => '60'], '400');
        $this->no('request_withdraw.php', $ask + ['amt' => '5'], '422');
        $this->yes('request_withdraw.php', $ask + ['amt' => '40']);
        $this->no('request_withdraw.php', $ask + ['amt' => '20'], '400');
        $this->yes('payout_list.php')->assertJsonPath('Payoutlist.0.amt', '40')->assertJsonPath('Payoutlist.0.status', 'pending');
        CarRentalPayout::first()->update(['status' => 'rejected']);
        $this->yes('u_dashboard.php')->assertJsonPath('report_data.3.report_data', '50');
    }

    public function test_codes_cannot_be_guessed(): void
    {
        $this->as(self::CUSTOMER)->yes('book_now.php', $this->trip());
        $b = CarRentalBooking::first();
        $b->update(['pickup_otp' => '1234']);
        foreach (range(1, 5) as $n) {
            $this->no('otp_verify.php', ['book_id' => $b->id, 'status' => 'Pickup', 'otp' => "000{$n}"], '400');
        }
        $this->no('otp_verify.php', ['book_id' => $b->id, 'status' => 'Pickup', 'otp' => '1234'], '429');
    }

    public function test_owners_manage_only_their_own_cars(): void
    {
        $this->as(self::CUSTOMER);
        $this->send('rental/add-bike', $this->newCar(['carphoto0' => UploadedFile::fake()->image('a.png')]))->assertJsonPath('Result', 'true');
        $this->send('add_car.php', $this->newCar())->assertJsonPath('ResponseCode', '422');
        $this->send('add_car.php', $this->newCar(['carphoto0' => UploadedFile::fake()->create('a.svg', 5, 'image/svg+xml')]))->assertJsonPath('ResponseCode', '422');
        $car = $this->car('Mine');
        $this->assertSame(User::where('email', self::CUSTOMER)->value('id'), $car->owner_id);
        $row = $this->yes('get-car-list')->assertJsonCount(1, 'mycarlist')->assertJsonPath('mycarlist.0.total_gallery', 0)->json('mycarlist.0');

        $foreign = ['record_id' => (string) $this->car()->id, 'imlist' => '0', 'carphoto0' => UploadedFile::fake()->image('a.png')];
        $this->send('updateBike/%7Bid%7D', $this->newCar($foreign))->assertJsonPath('ResponseCode', '404');
        // The old picture stays; one of somebody else's is not taken over.
        $this->send('updateBike/%7Bid%7D', $this->newCar(['car_title' => 'Mine 2', 'record_id' => $row['id'], 'imlist' => $row['car_img'].'$;storage/users/secret.png']))->assertJsonPath('Result', 'true');
        $this->assertSame($car->images, $car->fresh()->images);
        $this->send('update_car.php', $this->newCar(['record_id' => $row['id'], 'imlist' => '0', 'carphoto0' => UploadedFile::fake()->image('b.png')]))->assertJsonPath('Result', 'true');
        Storage::disk('public')->assertMissing($car->images[0]);

        $this->send('upload-car-gallery', ['car_id' => $row['id'], 'cargallery0' => UploadedFile::fake()->image('g.png')])->assertJsonPath('Result', 'true');
        $this->yes('gallery_list.php', ['car_id' => $row['id']])->assertJsonCount(1, 'gallerylist');
        $this->no('gallery_list.php', ['car_id' => (string) $this->car()->id], '404');
        $this->no('edit_gallery.php', ['car_id' => (string) $this->car()->id, 'imlist' => '0'], '404');

        // An admin manages every car.
        $admin = User::create(['name' => 'Boss', 'email' => 'boss@superapp.test', 'password' => 'long-password', 'role' => 'admin']);
        $this->withToken($admin->createToken('t')->plainTextToken)->yes('my_car_list.php')->assertJsonCount(6, 'mycarlist');
    }

    public function test_favourites_and_account(): void
    {
        $car = ['car_id' => (string) $this->car()->id];
        $this->as(self::CUSTOMER)->yes('user/%7BuserId%7D/favorites', $car);
        $this->yes('get-favourite-cars')->assertJsonCount(1, 'FeatureCar');
        $this->yes('car_info.php', $car)->assertJsonPath('carinfo.IS_FAVOURITE', 1);
        $this->yes('u_fav.php', $car);
        $this->yes('u_fav_car.php')->assertJsonCount(0, 'FeatureCar');

        $this->no('wallet_up.php', ['wallet' => '500'], '400')->assertJsonMissingPath('wallet');
        $this->assertEquals(200, $this->balance(self::CUSTOMER));
        $this->yes('wallet_report.php')->assertJsonPath('wallet', '200')->assertJsonPath('Walletitem.0.status', fn ($s) => in_array($s, ['Credit', 'Debit'], true));
        $this->yes('referdata.php')->assertJsonStructure(['code', 'signupcredit', 'refercredit']);

        $edit = ['name' => 'New Name', 'email' => self::CUSTOMER];
        $this->no('profile_edit.php', $edit + ['password' => 'wrong'], '400');
        $u = User::where('email', self::CUSTOMER)->first();
        $u->update(['password' => 'a-test-password']);
        $this->yes('profile_edit.php', $edit + ['password' => 'a-test-password'])->assertJsonPath('UserLogin.name', 'New Name')->assertJsonPath('UserLogin.password', '');
        $this->no('profile_edit.php', ['email' => self::OWNER, 'password' => 'a-test-password'] + $edit, '422');
        $this->no('pro_image.php', ['img' => base64_encode('<?php')], '422');
        $this->yes('pro_image.php', ['img' => base64_encode(UploadedFile::fake()->image('a.png')->getContent())]);
        $this->no('acc_delete.php', [], '400');
        $this->assertNull($u->fresh()->deleted_at);
    }
}
