<?php

use App\Http\Controllers\Api\Apps\ConsultingController as Consulting;
use Illuminate\Support\Facades\Route;

// Public pictures at the addresses the lawyer app builds itself, outside /api.
$name = '[A-Za-z0-9_-]+(\.[A-Za-z0-9]+)?';

Route::get('assets/uploads/lawyers/main_categories/image/{file}', [Consulting::class, 'picture'])->where('file', $name)->defaults('folder', 'lawyer-category');
// One firm list feeds two screens: one puts this folder in front of the address, the other uses the address alone.
Route::get('assets/uploads/Law_firm/image/{file}', [Consulting::class, 'picture'])->where('file', '(.*/)?'.$name)->defaults('folder', 'law-firm');
