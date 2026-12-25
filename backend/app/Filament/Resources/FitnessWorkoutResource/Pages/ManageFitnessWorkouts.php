<?php

namespace App\Filament\Resources\FitnessWorkoutResource\Pages;

use App\Filament\Resources\FitnessWorkoutResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageFitnessWorkouts extends ManageRecords
{
    protected static string $resource = FitnessWorkoutResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
