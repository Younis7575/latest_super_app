<?php

namespace App\Filament\Resources\ConLawyerResource\Pages;

use App\Filament\Resources\ConLawyerResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageConLawyers extends ManageRecords
{
    protected static string $resource = ConLawyerResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
