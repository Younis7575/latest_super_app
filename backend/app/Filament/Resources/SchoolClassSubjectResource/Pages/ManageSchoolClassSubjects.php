<?php

namespace App\Filament\Resources\SchoolClassSubjectResource\Pages;

use App\Filament\Resources\SchoolClassSubjectResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageSchoolClassSubjects extends ManageRecords
{
    protected static string $resource = SchoolClassSubjectResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
