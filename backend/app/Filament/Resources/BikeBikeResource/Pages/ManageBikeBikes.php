<?php

namespace App\Filament\Resources\BikeBikeResource\Pages;

use App\Filament\Resources\BikeBikeResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageBikeBikes extends ManageRecords
{
    protected static string $resource = BikeBikeResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
