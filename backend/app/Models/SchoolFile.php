<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\MorphTo;
use Illuminate\Support\Facades\Storage;

/** Study material, or what a student handed in. Files are private; videos and thumbnails are played by the phone directly. */
class SchoolFile extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return ['type' => 'integer'];
    }

    public const TYPES = [1 => 'File', 2 => 'YouTube link', 3 => 'Video file'];

    protected static function booted(): void
    {
        static::deleted(function (self $f) {
            $f->path && Storage::disk($f->disk())->delete($f->path);
            $f->thumbnail && Storage::disk('public')->delete($f->thumbnail);
        });
    }

    public function owner(): MorphTo
    {
        return $this->morphTo();
    }

    public function disk(): string
    {
        return $this->type === 3 ? 'public' : 'local';
    }

    public function visibleTo(SchoolStudent $s): bool
    {
        $o = $this->owner instanceof SchoolTopic ? $this->owner->lesson : $this->owner;

        return match (true) {
            $o instanceof SchoolSubmission => $o->student_id === $s->id,
            $o instanceof SchoolLesson, $o instanceof SchoolAssignment => $o->class_id === $s->class_id && in_array($o->subject_id, $s->subjectIds()),
            $o instanceof SchoolAnnouncement => $o->is_active && in_array($o->class_id, [null, $s->class_id]) && ($o->subject_id === null || in_array($o->subject_id, $s->subjectIds())),
            default => false,
        };
    }
}
