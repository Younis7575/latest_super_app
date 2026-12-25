<?php

use App\Http\Controllers\Api\Apps\DoctorController as Doctor;
use Illuminate\Support\Facades\Route;

// Finding a doctor. The home screen adds your own appointments when a token is sent.
Route::get('data_list', [Doctor::class, 'home']);
Route::get('getspeciality', [Doctor::class, 'specialities']);
Route::get('getlistofdoctorbyspecialty', [Doctor::class, 'bySpeciality']);
Route::get('nearbydoctor', [Doctor::class, 'nearby']);
Route::get('searchdoctor', [Doctor::class, 'search']);
Route::get('viewdoctor', [Doctor::class, 'show']);
Route::get('reviewlistbydoctor', [Doctor::class, 'reviews']);
Route::get('checkholiday', [Doctor::class, 'checkHoliday']);
Route::get('getslot', [Doctor::class, 'slots']);
Route::get('about', [Doctor::class, 'about']);
Route::get('public/upload/doctors/{file}', [Doctor::class, 'picture'])->where('file', '[A-Za-z0-9_-]+(\.[A-Za-z0-9]+)?');

// Answers "please sign in" itself, in the form the booking screen understands.
Route::post('bookappointment', [Doctor::class, 'book'])->middleware('throttle:20,1');

// Web view pages. The app has one address per card company; all of them pay from the wallet.
foreach (['paystack-payment', 'rave-payment', 'paytm-payment', 'braintree_payment', 'pay_razorpay', 'stripe-payment'] as $path) {
    Route::get($path, [Doctor::class, 'payPage'])->middleware('throttle:60,1');
    Route::post($path, [Doctor::class, 'pay'])->middleware('throttle:20,1');
}
Route::get('payment_success', [Doctor::class, 'payResult'])->defaults('paid', true);
Route::get('payment_failed', [Doctor::class, 'payResult'])->defaults('paid', false);
Route::get('doctor/prescription/{appointment}', [Doctor::class, 'prescription'])->middleware('signed')->whereNumber('appointment')->name('doctor.prescription');

Route::middleware(['auth:sanctum', 'active'])->group(function () {
    Route::get('userspastappointment', [Doctor::class, 'customerList'])->defaults('past', true);
    Route::get('usersuappointment', [Doctor::class, 'customerList'])->defaults('past', false);
    Route::get('appointmentdetail', [Doctor::class, 'detail']);
    Route::post('addreview', [Doctor::class, 'review'])->middleware('throttle:20,1');

    Route::get('doctoruappointment', [Doctor::class, 'doctorUpcoming']);
    Route::get('doctorpastappointment', [Doctor::class, 'doctorPast']);
    Route::post('appointmentstatuschange', [Doctor::class, 'changeStatus']);
    Route::get('doctordetail', [Doctor::class, 'myProfile']);
    Route::post('doctoreditprofile', [Doctor::class, 'saveProfile']);
    Route::get('getdoctorschedule', [Doctor::class, 'schedule']);
    Route::get('getholiday', [Doctor::class, 'holidays']);
    Route::post('saveholiday', [Doctor::class, 'saveHoliday']);
    Route::get('deleteholiday', [Doctor::class, 'deleteHoliday']);
    Route::post('income_report', [Doctor::class, 'income']);
    Route::get('doctor_subscription_list', [Doctor::class, 'subscriptions']);
});
