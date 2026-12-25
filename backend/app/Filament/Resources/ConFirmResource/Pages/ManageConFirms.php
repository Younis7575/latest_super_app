<?php

namespace App\Filament\Resources\ConFirmResource\Pages;

use App\Filament\Resources\ConFirmResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageConFirms extends ManageRecords
{
    protected static string $resource = ConFirmResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
