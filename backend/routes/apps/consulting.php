<?php

use App\Http\Controllers\Api\Apps\ConsultingController as Consulting;
use Illuminate\Support\Facades\Route;

// Lists: the app opens the first page and posts for the next ones.
Route::match(['get', 'post'], 'filter_lawyers', [Consulting::class, 'lawyers']);
Route::match(['get', 'post'], 'filter_law_firms', [Consulting::class, 'firms']);
Route::match(['get', 'post'], 'filter_posts', [Consulting::class, 'posts']);
Route::match(['get', 'post'], 'filter_lawyer_reviews/{name}', [Consulting::class, 'reviews']);
Route::match(['get', 'post'], 'filter_law_firm_reviews/{name}', [Consulting::class, 'firmReviews']);
Route::match(['get', 'post'], 'filter_lawyer_podcasts/{name}', [Consulting::class, 'none']);
Route::match(['get', 'post'], 'filter_lawyer_broadcasts/{name}', [Consulting::class, 'none']);
Route::get('featured_lawyers', [Consulting::class, 'featured']);
Route::get('top_rated_lawyers', [Consulting::class, 'topRated']);
Route::get('lawyer_main_categories_with_childrens', [Consulting::class, 'categories']);
Route::get('company_page/{slug}', [Consulting::class, 'contentPage']);
Route::get('lawyers/profile/{name}/appointment_types', [Consulting::class, 'types']);
Route::get('lawyers/profile/{name}/book_appointment', [Consulting::class, 'schedule']);

Route::middleware(['auth:sanctum', 'active'])->group(function () {
    Route::post('customers/book_appointment', [Consulting::class, 'book'])->middleware('throttle:20,1');
    Route::match(['get', 'post'], 'customers/get_filter_appointment_logs', [Consulting::class, 'customerHistory']);

    // The lawyer's side. "customers/update_general_info" is how the app calls the lawyer's own profile.
    Route::match(['get', 'post'], 'lawyers/get_filter_appointment_logs', [Consulting::class, 'lawyerHistory']);
    Route::post('lawyers/update_appointment_status/{id}', [Consulting::class, 'changeStatus'])->whereNumber('id');
    Route::get('lawyers/api_appointment_schedules', [Consulting::class, 'mySchedules']);
    Route::post('lawyers/save_appointment_schedules', [Consulting::class, 'saveSchedules']);
    Route::post('customers/update_general_info', [Consulting::class, 'saveProfile']);
    Route::get('auth/user', [Consulting::class, 'account']);
});
