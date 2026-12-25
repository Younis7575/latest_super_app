<?php

namespace App\Filament\Resources\PackageTypePricingResource\Pages;

use App\Filament\Resources\PackageTypePricingResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManagePackageTypePricings extends ManageRecords
{
    protected static string $resource = PackageTypePricingResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
