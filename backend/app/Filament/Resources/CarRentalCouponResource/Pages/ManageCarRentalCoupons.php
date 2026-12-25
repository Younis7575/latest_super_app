<?php

namespace App\Filament\Resources\CarRentalCouponResource\Pages;

use App\Filament\Resources\CarRentalCouponResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageCarRentalCoupons extends ManageRecords
{
    protected static string $resource = CarRentalCouponResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
