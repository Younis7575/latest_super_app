<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/** What one user did with a post: like, down (vote), repost, save or hide. */
class FeedMark extends Model
{
    public $timestamps = false;

    protected $fillable = ['feed_post_id', 'user_id', 'kind'];
}
