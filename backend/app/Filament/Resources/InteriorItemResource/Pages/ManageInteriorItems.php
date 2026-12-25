<?php

namespace App\Filament\Resources\InteriorItemResource\Pages;

use App\Filament\Resources\InteriorItemResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageInteriorItems extends ManageRecords
{
    protected static string $resource = InteriorItemResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
