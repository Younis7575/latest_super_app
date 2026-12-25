<?php

namespace App\Filament\Resources\CarRentalFacilityResource\Pages;

use App\Filament\Resources\CarRentalFacilityResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageCarRentalFacilities extends ManageRecords
{
    protected static string $resource = CarRentalFacilityResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
