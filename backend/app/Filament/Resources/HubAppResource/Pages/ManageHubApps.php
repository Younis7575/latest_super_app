<?php

namespace App\Filament\Resources\HubAppResource\Pages;

use App\Filament\Resources\HubAppResource;
use App\Models\HubApp;
use App\Models\VendorType;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;
use Illuminate\Support\Facades\DB;

class ManageHubApps extends ManageRecords
{
    protected static string $resource = HubAppResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()->label('New app')->using(fn (array $data) => DB::transaction(function () use ($data) {
            $type = VendorType::create(['name' => $data['name'], 'slug' => $data['slug'], 'color' => $data['color'], 'description' => $data['line'] ?? '', 'logo' => $data['logo'] ?? null, 'sort' => VendorType::max('sort') + 1]);

            return HubApp::create(['vendor_type_id' => $type->id, 'config' => array_filter($data['config'] ?? [], fn ($v) => $v !== null && $v !== [])] + array_intersect_key($data, array_flip(['kind', 'style', 'accent', 'dark', 'tagline'])));
        }))];
    }
}
