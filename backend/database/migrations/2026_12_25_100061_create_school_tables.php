<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/** The E-School mini app: one school, its classes and what their students see. */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('school_years', function (Blueprint $t) {
            $t->id();
            $t->string('name');
            $t->date('start_date');
            $t->date('end_date');
            $t->boolean('is_current')->default(false);
            $t->timestamps();
        });
        Schema::create('school_classes', function (Blueprint $t) {
            $t->id();
            $t->string('name');
            $t->string('section')->nullable();
            $t->string('medium')->default('English');
            $t->string('shift')->nullable();
            $t->time('shift_start')->nullable();
            $t->time('shift_end')->nullable();
            $t->boolean('is_open')->default(false)->comment('new students are put here');
            $t->timestamps();
        });
        Schema::create('school_teachers', function (Blueprint $t) {
            $t->id();
            $t->string('first_name');
            $t->string('last_name')->nullable();
            $t->string('email')->nullable();
            $t->string('mobile')->nullable();
            $t->timestamps();
        });
        Schema::create('school_subjects', function (Blueprint $t) {
            $t->id();
            $t->string('name');
            $t->string('code')->nullable();
            $t->string('color', 7)->default('#3f7cc4');
            $t->string('image')->nullable();
            $t->enum('type', ['Theory', 'Practical'])->default('Theory');
            $t->timestamps();
        });
        Schema::create('school_elective_groups', function (Blueprint $t) {
            $t->id();
            $t->foreignId('class_id')->constrained('school_classes')->cascadeOnDelete();
            $t->string('name');
            $t->unsignedTinyInteger('selectable')->default(1);
            $t->timestamps();
        });
        Schema::create('school_class_subjects', function (Blueprint $t) {
            $t->id();
            $t->foreignId('class_id')->constrained('school_classes')->cascadeOnDelete();
            $t->foreignId('subject_id')->constrained('school_subjects')->cascadeOnDelete();
            $t->foreignId('teacher_id')->nullable()->constrained('school_teachers')->nullOnDelete();
            $t->foreignId('elective_group_id')->nullable()->comment('empty = everybody has it')->constrained('school_elective_groups')->cascadeOnDelete();
            $t->timestamps();
            $t->unique(['class_id', 'subject_id']);
        });
        Schema::create('school_students', function (Blueprint $t) {
            $t->id();
            $t->foreignId('user_id')->unique()->constrained()->cascadeOnDelete();
            $t->foreignId('class_id')->constrained('school_classes')->restrictOnDelete();
            $t->string('admission_no')->nullable()->unique();
            $t->unsignedInteger('roll_number')->default(0);
            $t->string('first_name');
            $t->string('last_name')->nullable();
            $t->string('image')->nullable();
            $t->date('dob')->nullable();
            $t->string('mobile')->nullable();
            $t->string('current_address', 500)->nullable();
            $t->string('permanent_address', 500)->nullable();
            $t->string('category')->nullable();
            $t->string('caste')->nullable();
            $t->string('religion')->nullable();
            $t->string('blood_group', 10)->nullable();
            $t->string('height', 20)->nullable();
            $t->string('weight', 20)->nullable();
            $t->date('admission_date')->nullable();
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('school_guardians', function (Blueprint $t) {
            $t->id();
            $t->foreignId('student_id')->constrained('school_students')->cascadeOnDelete();
            $t->enum('relation', ['mother', 'father', 'guardian']);
            $t->string('first_name');
            $t->string('last_name')->nullable();
            $t->string('occupation')->nullable();
            $t->string('email')->nullable();
            $t->string('mobile')->nullable();
            $t->string('image')->nullable();
            $t->date('dob')->nullable();
            $t->string('current_address', 500)->nullable();
            $t->string('permanent_address', 500)->nullable();
            $t->timestamps();
            $t->unique(['student_id', 'relation']);
        });
        Schema::create('school_student_subjects', function (Blueprint $t) {
            $t->foreignId('student_id')->constrained('school_students')->cascadeOnDelete();
            $t->foreignId('class_subject_id')->constrained('school_class_subjects')->cascadeOnDelete();
            $t->primary(['student_id', 'class_subject_id']);
        });
        Schema::create('school_slots', function (Blueprint $t) {
            $t->id();
            $t->foreignId('class_id')->constrained('school_classes')->cascadeOnDelete();
            $t->foreignId('class_subject_id')->constrained('school_class_subjects')->cascadeOnDelete();
            $t->unsignedTinyInteger('day')->comment('1 = Monday');
            $t->time('start_time');
            $t->time('end_time');
            $t->timestamps();
        });
        Schema::create('school_lessons', function (Blueprint $t) {
            $t->id();
            $t->foreignId('class_id')->constrained('school_classes')->cascadeOnDelete();
            $t->foreignId('subject_id')->constrained('school_subjects')->cascadeOnDelete();
            $t->string('name');
            $t->text('description')->nullable();
            $t->unsignedInteger('sort')->default(0);
            $t->timestamps();
        });
        Schema::create('school_topics', function (Blueprint $t) {
            $t->id();
            $t->foreignId('lesson_id')->constrained('school_lessons')->cascadeOnDelete();
            $t->string('name');
            $t->text('description')->nullable();
            $t->unsignedInteger('sort')->default(0);
            $t->timestamps();
        });
        Schema::create('school_files', function (Blueprint $t) {
            $t->id();
            $t->morphs('owner');
            $t->unsignedTinyInteger('type')->default(1)->comment('1 file, 2 YouTube link, 3 video file');
            $t->string('name');
            $t->string('path')->nullable();
            $t->string('url', 500)->nullable();
            $t->string('thumbnail')->nullable();
            $t->timestamps();
        });
        Schema::create('school_attendances', function (Blueprint $t) {
            $t->id();
            $t->foreignId('student_id')->constrained('school_students')->cascadeOnDelete();
            $t->date('date');
            $t->boolean('is_present')->default(true);
            $t->string('remark')->nullable();
            $t->timestamps();
            $t->unique(['student_id', 'date']);
        });
        Schema::create('school_holidays', function (Blueprint $t) {
            $t->id();
            $t->date('date');
            $t->string('title');
            $t->text('description')->nullable();
            $t->timestamps();
        });
        Schema::create('school_sliders', function (Blueprint $t) {
            $t->id();
            $t->string('image');
            $t->unsignedInteger('sort')->default(0);
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('school_announcements', function (Blueprint $t) {
            $t->id();
            $t->foreignId('class_id')->nullable()->comment('empty = the whole school')->constrained('school_classes')->cascadeOnDelete();
            $t->foreignId('subject_id')->nullable()->comment('empty = notice board')->constrained('school_subjects')->cascadeOnDelete();
            $t->string('title');
            $t->text('description')->nullable();
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('school_assignments', function (Blueprint $t) {
            $t->id();
            $t->foreignId('class_id')->constrained('school_classes')->cascadeOnDelete();
            $t->foreignId('subject_id')->constrained('school_subjects')->cascadeOnDelete();
            $t->string('name');
            $t->text('instructions')->nullable();
            $t->dateTime('due_at');
            $t->unsignedInteger('points')->default(0);
            $t->boolean('resubmission')->default(false);
            $t->unsignedInteger('extra_days')->default(0);
            $t->timestamps();
        });
        Schema::create('school_submissions', function (Blueprint $t) {
            $t->id();
            $t->foreignId('assignment_id')->constrained('school_assignments')->cascadeOnDelete();
            $t->foreignId('student_id')->constrained('school_students')->cascadeOnDelete();
            $t->unsignedTinyInteger('status')->default(0)->comment('0 in review, 1 accepted, 2 rejected, 3 handed in again');
            $t->unsignedInteger('points')->default(0);
            $t->text('feedback')->nullable();
            $t->timestamps();
            $t->unique(['assignment_id', 'student_id']);
        });
        Schema::create('school_grades', function (Blueprint $t) {
            $t->id();
            $t->string('name', 10);
            $t->unsignedTinyInteger('from');
            $t->timestamps();
        });
        Schema::create('school_exams', function (Blueprint $t) {
            $t->id();
            $t->foreignId('class_id')->constrained('school_classes')->cascadeOnDelete();
            $t->foreignId('year_id')->constrained('school_years')->restrictOnDelete();
            $t->string('name');
            $t->text('description')->nullable();
            $t->boolean('is_published')->default(false)->comment('students may see their marks');
            $t->timestamps();
        });
        Schema::create('school_exam_papers', function (Blueprint $t) {
            $t->id();
            $t->foreignId('exam_id')->constrained('school_exams')->cascadeOnDelete();
            $t->foreignId('subject_id')->constrained('school_subjects')->cascadeOnDelete();
            $t->date('date');
            $t->time('start_time');
            $t->time('end_time');
            $t->unsignedInteger('total_marks')->default(100);
            $t->unsignedInteger('passing_marks')->default(40);
            $t->timestamps();
            $t->unique(['exam_id', 'subject_id']);
        });
        Schema::create('school_exam_marks', function (Blueprint $t) {
            $t->id();
            $t->foreignId('paper_id')->constrained('school_exam_papers')->cascadeOnDelete();
            $t->foreignId('student_id')->constrained('school_students')->cascadeOnDelete();
            $t->unsignedInteger('marks');
            $t->timestamps();
            $t->unique(['paper_id', 'student_id']);
        });
        Schema::create('school_online_exams', function (Blueprint $t) {
            $t->id();
            $t->foreignId('class_id')->constrained('school_classes')->cascadeOnDelete();
            $t->foreignId('subject_id')->constrained('school_subjects')->cascadeOnDelete();
            $t->string('title');
            $t->unsignedInteger('exam_key');
            $t->unsignedInteger('duration')->comment('minutes');
            $t->dateTime('start_at');
            $t->dateTime('end_at');
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('school_questions', function (Blueprint $t) {
            $t->id();
            $t->foreignId('online_exam_id')->constrained('school_online_exams')->cascadeOnDelete();
            $t->text('question');
            $t->boolean('is_math')->default(false);
            $t->string('image')->nullable();
            $t->string('note')->nullable();
            $t->unsignedInteger('marks')->default(1);
            $t->unsignedInteger('sort')->default(0);
            $t->timestamps();
        });
        Schema::create('school_options', function (Blueprint $t) {
            $t->id();
            $t->foreignId('question_id')->constrained('school_questions')->cascadeOnDelete();
            $t->text('text');
            $t->boolean('is_correct')->default(false);
            $t->timestamps();
        });
        Schema::create('school_attempts', function (Blueprint $t) {
            $t->id();
            $t->foreignId('online_exam_id')->constrained('school_online_exams')->cascadeOnDelete();
            $t->foreignId('student_id')->constrained('school_students')->cascadeOnDelete();
            $t->dateTime('started_at');
            $t->dateTime('submitted_at')->nullable();
            $t->unsignedInteger('marks')->default(0);
            $t->unsignedInteger('total_marks')->default(0);
            $t->json('answers')->nullable()->comment('question id => marks, chosen option ids');
            $t->timestamps();
            $t->unique(['online_exam_id', 'student_id']);
        });
        Schema::create('school_texts', function (Blueprint $t) {
            $t->id();
            $t->string('key')->unique();
            $t->string('label');
            $t->longText('value')->nullable();
            $t->timestamps();
        });
    }

    public function down(): void
    {
        foreach (['texts', 'attempts', 'options', 'questions', 'online_exams', 'exam_marks', 'exam_papers', 'exams', 'grades', 'submissions', 'assignments', 'announcements', 'sliders', 'holidays', 'attendances', 'files', 'topics', 'lessons', 'slots', 'student_subjects', 'guardians', 'students', 'class_subjects', 'elective_groups', 'subjects', 'teachers', 'classes', 'years'] as $t) {
            Schema::dropIfExists('school_'.$t);
        }
    }
};
