<?php

namespace Database\Seeders\Apps;

use App\Models\InteriorItem;
use Database\Seeders\Art;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Storage;

/** The entries the app used to carry in its own code, with pictures of our own. */
class InteriorSeeder extends Seeder
{
    public function run(): void
    {
        if (InteriorItem::exists()) {
            return;
        }
        foreach ([
            ['Elegant Interiors', 'Discover furniture that matches your lifestyle.', 'sofa'], ['Dream Creations', 'Bringing your imagination to life with custom designs.', 'art'],
            ['Modern Living', 'Explore our exclusive modern furniture collection.', 'chair'], ['Outdoor Oasis', 'Perfect furniture for your outdoor spaces.', 'garden'], ['Vintage Vibes', 'Classic and vintage-inspired furniture.', 'shop'],
        ] as [$name, $text, $art]) {
            $this->add('shop', $name, $art, ['description' => $text]);
        }
        foreach ([
            ['Vegan Leather Chair', 79.99, 'This vegan leather chair is crafted with eco-friendly materials for a comfortable and stylish seating experience.', 'chair'],
            ['Borrego Small Round Table', 59.99, 'A small and versatile round table, made with sustainable wood.', 'table'],
            ['Velvet Sofa', 399.99, 'Luxurious velvet sofa in a chic design, perfect for elevating any living room.', 'sofa'],
            ['Modern Desk Lamp', 29.99, 'A sleek and modern desk lamp with adjustable brightness, ideal for any workspace.', 'lamp'],
            ['Glass Coffee Table', 149.99, 'Elegant glass coffee table with a minimalist frame.', 'table'],
            ['Scandinavian Shelf', 89.99, 'Stylish wooden shelf inspired by Scandinavian design.', 'shelf'],
        ] as [$name, $price, $text, $art]) {
            $this->add('product', $name, $art, ['description' => $text, 'price' => $price]);
        }
        foreach ([
            ['Dining & Kitchen', 'kitchen', 'Stylish and functional spaces for dining and culinary experiences.', ['Dining Tables' => [['Wooden Table', 'table'], ['Glass Table', 'table']], 'Kitchen Cabinets' => [['White Cabinet', 'kitchen'], ['Dark Wood Cabinet', 'shelf']]]],
            ['Storage & Modular', 'shelf', 'Smart storage solutions to maximize space and reduce clutter.', ['Shelves' => [['Wall Shelf', 'shelf'], ['Corner Shelf', 'shelf']]]],
            ['Bedroom', 'bed', 'Calm rooms to rest in.', ['Beds' => [['Double Bed', 'bed'], ['Single Bed', 'bed']], 'Lighting' => [['Bedside Lamp', 'lamp']]]],
            ['Home Office', 'desk', 'A place to work with focus.', ['Desks' => [['Writing Desk', 'desk'], ['Desk Lamp', 'lamp']]]],
            ['Outdoor', 'garden', 'Furniture for terrace and garden.', ['Seating' => [['Garden Bench', 'garden']]]],
            ['Entryway/Foyer', 'door', 'A warm first impression.', ['Storage' => [['Shoe Rack', 'shelf']]]],
            ["Kids' Room/Nursery", 'kids', 'Playful and safe rooms.', ['Beds' => [['Kids Bed', 'bed']]]],
            ['Bathroom', 'bath', 'Clean and relaxing.', ['Baths' => [['Bathtub', 'bath']]]],
            ['Home Gym', 'gym', 'A dedicated space for fitness and wellness at home.', ['Equipment' => [['Weights Set', 'gym']]]],
        ] as [$name, $art, $text, $sections]) {
            $room = $this->add('room', $name, $art, ['description' => $text]);
            foreach ($sections as $section => $items) {
                foreach ($items as [$item, $picture]) {
                    $this->add('room_item', $item, $picture, ['parent_id' => $room->id, 'section' => $section]);
                }
            }
        }
        foreach (['Room Decoration', 'Living Room Decoration', 'Bedroom Decoration', 'Kitchen Decoration', 'Office Decoration', 'Outdoor Decoration'] as $name) {
            $group = $this->add('design', $name, null);
            foreach ([['Wall Art', 'art'], ['Lighting Fixtures', 'lamp'], ['Curtains & Blinds', 'curtain'], ['Furniture Accents', 'chair']] as [$item, $art]) {
                $this->add('design_item', $item, $art, ['parent_id' => $group->id]);
            }
        }
    }

    private function add(string $kind, string $name, ?string $art, array $more = []): InteriorItem
    {
        if ($art && ! Storage::disk('public')->exists($path = 'interior/demo/'.Art::name("int-{$art}"))) {
            Storage::disk('public')->put($path, Art::read("int-{$art}"));
        }

        return InteriorItem::create(['kind' => $kind, 'name' => $name, 'photo' => $art ? 'interior/demo/'.Art::name("int-{$art}") : null] + $more);
    }
}
