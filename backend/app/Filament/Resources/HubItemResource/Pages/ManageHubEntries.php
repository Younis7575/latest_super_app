<?php

namespace App\Filament\Resources\HubItemResource\Pages;

use App\Filament\Resources\HubItemResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageHubEntries extends ManageRecords
{
    protected static string $resource = HubItemResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
