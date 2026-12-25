<?php

namespace Tests\Feature\Apps;

use App\Models\InteriorItem;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class InteriorTest extends TestCase
{
    use RefreshDatabase;

    protected bool $seed = true;

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('public');
    }

    public function test_the_app_gets_all_three_tabs(): void
    {
        $d = $this->getJson('/api/interior/home')->assertOk()->assertJsonCount(5, 'shops')->assertJsonCount(6, 'products')->assertJsonCount(9, 'rooms')->assertJsonCount(6, 'designs')->json();
        $this->assertSame('$79.99', $d['products'][0]['price']);
        $this->assertStringStartsWith('http', $d['shops'][0]['image']);
        $this->assertSame(['Dining Tables', 'Kitchen Cabinets'], array_column($d['rooms'][0]['sections'], 'name'));
        $this->assertCount(2, $d['rooms'][0]['sections'][0]['items']);
        $this->assertCount(4, $d['designs'][0]['items']);
    }

    public function test_switched_off_entries_are_hidden(): void
    {
        InteriorItem::where('name', 'Velvet Sofa')->update(['is_active' => false]);
        InteriorItem::where('name', 'Wooden Table')->update(['is_active' => false]);
        $d = $this->getJson('/api/interior/home')->assertOk()->assertJsonCount(5, 'products')->json();
        $this->assertSame(['Glass Table'], array_column($d['rooms'][0]['sections'][0]['items'], 'name'));
    }
}
