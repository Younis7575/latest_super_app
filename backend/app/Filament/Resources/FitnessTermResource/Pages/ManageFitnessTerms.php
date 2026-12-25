<?php

namespace App\Filament\Resources\FitnessTermResource\Pages;

use App\Filament\Resources\FitnessTermResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageFitnessTerms extends ManageRecords
{
    protected static string $resource = FitnessTermResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
