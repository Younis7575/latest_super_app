<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/** The names, links and pages the app shows, by key. */
class SchoolText extends Model
{
    protected $guarded = [];

    /** Pages are written with an editor, everything else is one line. */
    public function isPage(): bool
    {
        return in_array($this->key, ['online_exam_rules', 'about_us', 'contact_us', 'privacy_policy', 'terms_condition']);
    }

    public static function get(string $key): string
    {
        return (string) self::where('key', $key)->value('value');
    }
}
