<?php

namespace App\Http\Controllers\Api\Apps;

use App\Http\Controllers\Controller;
use App\Models\InteriorItem;
use App\Models\Setting;

class InteriorController extends Controller
{
    /** All three tabs in one answer; the lists are short and only the admin changes them. */
    public function home()
    {
        $all = InteriorItem::where('is_active', true)->whereNull('parent_id')->with('children')->orderBy('sort')->orderBy('id')->get()->groupBy('kind');
        $list = fn (string $kind) => $all->get($kind, collect());

        return response()->json([
            'shops' => $list('shop')->map($this->item(...))->values(),
            'products' => $list('product')->map($this->item(...))->values(),
            'rooms' => $list('room')->map(fn ($r) => $this->item($r) + [
                'specifications' => (string) $r->specifications,
                'sections' => $r->children->groupBy(fn ($c) => $c->section ?: $r->name)->map(fn ($items, $name) => ['name' => (string) $name, 'items' => $items->map($this->item(...))->values()])->values(),
            ])->values(),
            'designs' => $list('design')->map(fn ($d) => $this->item($d) + ['items' => $d->children->map($this->item(...))->values()])->values(),
        ]);
    }

    private function item(InteriorItem $i): array
    {
        return [
            'name' => $i->name, 'description' => (string) $i->description, 'image' => asset($i->photo ? 'storage/'.$i->photo : 'img/placeholder.png'),
            'price' => $i->price === null ? '' : Setting::get('currency', '$').number_format($i->price, 2),
        ];
    }
}
