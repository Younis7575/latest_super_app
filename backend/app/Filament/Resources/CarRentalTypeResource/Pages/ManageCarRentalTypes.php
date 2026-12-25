<?php

namespace App\Filament\Resources\CarRentalTypeResource\Pages;

use App\Filament\Resources\CarRentalTypeResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageCarRentalTypes extends ManageRecords
{
    protected static string $resource = CarRentalTypeResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
