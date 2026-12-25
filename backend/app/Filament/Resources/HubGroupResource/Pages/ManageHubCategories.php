<?php

namespace App\Filament\Resources\HubGroupResource\Pages;

use App\Filament\Resources\HubGroupResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageHubCategories extends ManageRecords
{
    protected static string $resource = HubGroupResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
