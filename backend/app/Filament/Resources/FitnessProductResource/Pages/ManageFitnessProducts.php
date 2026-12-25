<?php

namespace App\Filament\Resources\FitnessProductResource\Pages;

use App\Filament\Resources\FitnessProductResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageFitnessProducts extends ManageRecords
{
    protected static string $resource = FitnessProductResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
