<?php

namespace App\Filament\Resources\CarRentalBrandResource\Pages;

use App\Filament\Resources\CarRentalBrandResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageCarRentalBrands extends ManageRecords
{
    protected static string $resource = CarRentalBrandResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
