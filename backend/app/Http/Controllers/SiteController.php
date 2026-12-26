<?php

namespace App\Http\Controllers;

use App\Models\Page;
use App\Models\VendorType;

/** The public website: an overview of the project. Nothing can be ordered here and nobody signs in. */
class SiteController extends Controller
{
    public function home()
    {
        return view('site.home', ['types' => VendorType::where('is_active', true)->orderBy('sort')->orderBy('id')->get()]);
    }

    /** The app opens the same pages in its web view ("bare": without the menu of the website). */
    public function page(string $slug, bool $bare = false)
    {
        return view('page', ['page' => Page::where('slug', $slug)->firstOrFail(), 'bare' => $bare, 'form' => in_array($slug, ['contact', 'support'], true)]);
    }
}
