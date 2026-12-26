<?php

namespace App\Models;

use App\Support\PageDrafts;
use Illuminate\Database\Eloquent\Model;

class Page extends Model
{
    protected $guarded = [];

    /** What visitors may read: never the draft, and never the seeder's reminder to write the page. */
    public function text(): string
    {
        return $this->written()
            ? (string) str($this->body)->sanitizeHtml()
            : '<p>We are still writing this page. Please come back soon.</p>';
    }

    public function written(): bool
    {
        return filled($this->body) && $this->body !== PageDrafts::EMPTY;
    }

    public function publishDraft(): void
    {
        $this->update(['body' => $this->draft, 'draft' => null]);
    }
}
