<?php

use App\Http\Controllers\Api\Apps\CarRentalController as Cars;
use Illuminate\Support\Facades\Route;

/*
 * Carlink and vehicle rental (lib/bike_rental). The names come from lib/carlink/utils/config.dart and
 * lib/bike_rental/utils/config.dart; where the two differ, both names lead to the same action.
 * Who is asking is checked in the controller, because these screens need status 200 even for "please sign in".
 */
foreach ([
    'home_data.php' => 'home', 'citylist.php' => 'cities', 'car-types' => 'types', 'cartype.php' => 'types', 'car-brands' => 'brands', 'carbrand.php' => 'brands',
    'facilitylist.php' => 'facilities', 'car_info.php' => 'show', 'ratelist.php' => 'reviews', 'brandwisecar.php' => 'byBrand', 'typewisecar.php' => 'byType',
    'view_all_feature.php' => 'featured', 'view_all_popular.php' => 'popular', 'book_range.php' => 'bookedDates', 'pagelist.php' => 'pages', 'faq.php' => 'faqs', 'paymentgateway.php' => 'paymentMethods',
    // The customer. The braces are really in Carlink's addresses, so {userId} below is just a word.
    'user/{userId}/favorites' => 'toggleFavourite', 'u_fav.php' => 'toggleFavourite', 'get-favourite-cars' => 'favourites', 'u_fav_car.php' => 'favourites',
    'u_couponlist.php' => 'coupons', 'u_check_coupon.php' => 'checkCoupon', 'book_now.php' => 'book', 'book_history.php' => 'myBookings', // Carlink books at bike/rent, see bike.php
    'get-car-booking-details' => 'myBooking', 'book_details.php' => 'myBooking', 'otp_verify.php' => 'verifyOtp', 'pickup.php' => 'pickup', 'drop.php' => 'drop', 'cancel.php' => 'cancel', 'u_rate_update.php' => 'rate',
    // The owner. Carlink adds a car at rental/add-bike, see bike.php
    'u_dashboard.php' => 'dashboard', 'get-car-list' => 'myCars', 'my_car_list.php' => 'myCars', 'add_car.php' => 'saveCar', 'updateBike/{id}' => 'saveCar', 'update_car.php' => 'saveCar',
    'upload-car-gallery' => 'saveGallery', 'add_gallery.php' => 'saveGallery', 'edit_gallery.php' => 'saveGallery', 'gallery_list.php' => 'gallery',
    'bike/rentedbyme/{id}' => 'ownerBookings', 'my_book_history.php' => 'ownerBookings', 'my_book_details.php' => 'ownerBooking', 'complete_book.php' => 'complete',
    'payout_list.php' => 'payouts', 'request_withdraw.php' => 'requestPayout',
    // The account.
    'u_notification_list.php' => 'notices', 'wallet_report.php' => 'wallet', 'wallet_up.php' => 'topUp', 'referdata.php' => 'referral', 'profile_edit.php' => 'saveProfile', 'pro_image.php' => 'profilePhoto', 'acc_delete.php' => 'deleteAccount',
] as $path => $action) {
    Route::post($path, [Cars::class, $action]);
}
Route::post('citywisecar.php', [Cars::class, 'explore']);
