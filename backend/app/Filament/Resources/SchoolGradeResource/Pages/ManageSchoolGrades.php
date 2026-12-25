<?php

namespace App\Filament\Resources\SchoolGradeResource\Pages;

use App\Filament\Resources\SchoolGradeResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageSchoolGrades extends ManageRecords
{
    protected static string $resource = SchoolGradeResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
