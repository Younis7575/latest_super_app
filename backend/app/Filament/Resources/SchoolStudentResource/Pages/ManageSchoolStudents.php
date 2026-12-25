<?php

namespace App\Filament\Resources\SchoolStudentResource\Pages;

use App\Filament\Resources\SchoolStudentResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageSchoolStudents extends ManageRecords
{
    protected static string $resource = SchoolStudentResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
