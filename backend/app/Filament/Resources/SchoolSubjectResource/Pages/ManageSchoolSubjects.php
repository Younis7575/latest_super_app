<?php

namespace App\Filament\Resources\SchoolSubjectResource\Pages;

use App\Filament\Resources\SchoolSubjectResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageSchoolSubjects extends ManageRecords
{
    protected static string $resource = SchoolSubjectResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
