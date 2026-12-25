<?php

namespace App\Filament\Resources\SchoolTeacherResource\Pages;

use App\Filament\Resources\SchoolTeacherResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageSchoolTeachers extends ManageRecords
{
    protected static string $resource = SchoolTeacherResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
