<?php

namespace App\Filament\Resources\FitnessDietResource\Pages;

use App\Filament\Resources\FitnessDietResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageFitnessDiets extends ManageRecords
{
    protected static string $resource = FitnessDietResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
