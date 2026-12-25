<?php

namespace App\Filament\Resources\FitnessExerciseResource\Pages;

use App\Filament\Resources\FitnessExerciseResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageFitnessExercises extends ManageRecords
{
    protected static string $resource = FitnessExerciseResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
