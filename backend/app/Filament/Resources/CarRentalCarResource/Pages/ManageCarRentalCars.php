<?php

namespace App\Filament\Resources\CarRentalCarResource\Pages;

use App\Filament\Resources\CarRentalCarResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageCarRentalCars extends ManageRecords
{
    protected static string $resource = CarRentalCarResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
