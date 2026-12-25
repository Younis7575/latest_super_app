<?php

namespace App\Filament\Resources\CarRentalBannerResource\Pages;

use App\Filament\Resources\CarRentalBannerResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageCarRentalBanners extends ManageRecords
{
    protected static string $resource = CarRentalBannerResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
