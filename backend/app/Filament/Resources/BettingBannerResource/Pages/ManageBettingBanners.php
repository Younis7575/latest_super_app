<?php

namespace App\Filament\Resources\BettingBannerResource\Pages;

use App\Filament\Resources\BettingBannerResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageBettingBanners extends ManageRecords
{
    protected static string $resource = BettingBannerResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
