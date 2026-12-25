<?php

use App\Http\Controllers\Api\Apps\SchoolController as School;
use App\Http\Controllers\Api\Apps\SchoolExamController as Exam;
use Illuminate\Support\Facades\Route;

Route::prefix('school')->group(function () {
    Route::get('sliders', [School::class, 'sliders']);
    Route::get('holidays', [School::class, 'holidays']);
    Route::get('settings', [School::class, 'settings']);

    Route::middleware(['auth:sanctum', 'active'])->group(function () {
        Route::get('files/{file}', [School::class, 'file'])->whereNumber('file');
        Route::post('change-password', [School::class, 'changePassword'])->middleware('throttle:10,1,school-password');

        Route::prefix('student')->group(function () {
            Route::get('get-profile-data', [School::class, 'profile']);
            Route::get('parent-details', [School::class, 'parents']);
            Route::get('subjects', [School::class, 'subjects']);
            Route::get('class-subjects', [School::class, 'classSubjects']);
            Route::get('timetable', [School::class, 'timetable']);
            Route::get('lessons', [School::class, 'lessons']);
            Route::get('lesson-topics', [School::class, 'topics']);
            Route::get('attendance', [School::class, 'attendance']);
            Route::get('announcements', [School::class, 'announcements']);
            Route::get('assignments', [School::class, 'assignments']);
            Route::get('get-assignments-report', [School::class, 'assignmentReport']);
            Route::get('get-exam-list', [Exam::class, 'exams']);
            Route::get('get-exam-details', [Exam::class, 'examPapers']);
            Route::get('exam-marks', [Exam::class, 'marks']);
            Route::get('get-online-exam-list', [Exam::class, 'onlineExams']);
            Route::get('get-online-exam-result-list', [Exam::class, 'results']);
            Route::get('get-online-exam-result', [Exam::class, 'result']);
            Route::get('get-online-exam-report', [Exam::class, 'report']);

            Route::middleware('throttle:30,1,school')->group(function () {
                Route::post('select-subjects', [School::class, 'selectSubjects']);
                Route::post('submit-assignment', [School::class, 'submitAssignment']);
                Route::post('delete-assignment-submission', [School::class, 'deleteSubmission']);
                Route::post('submit-online-exam-answers', [Exam::class, 'submitAnswers']);
            });
            // Slow enough that an exam key cannot be guessed.
            Route::get('get-online-exam-questions', [Exam::class, 'questions'])->middleware('throttle:10,1,school-key');
        });
    });
});
