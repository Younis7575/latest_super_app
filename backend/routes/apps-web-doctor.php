<?php

use App\Http\Controllers\Api\Apps\DoctorController as Doctor;
use Illuminate\Support\Facades\Route;

// Public pictures at the addresses the doctor app builds itself, outside /api.
$name = '[A-Za-z0-9_-]+(\.[A-Za-z0-9]+)?';

Route::get('public/upload/services/{file}', [Doctor::class, 'picture'])->where('file', $name)->defaults('folder', 'doctor-speciality');
// The "all nearby doctors" screen puts this folder in front of a complete address.
Route::get('assets/uploads/doctor/{file}', [Doctor::class, 'picture'])->where('file', 'https?:.*/'.$name);
