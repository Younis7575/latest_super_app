<?php

namespace App\Filament\Resources\CarRentalCityResource\Pages;

use App\Filament\Resources\CarRentalCityResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageCarRentalCities extends ManageRecords
{
    protected static string $resource = CarRentalCityResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
