<?php

namespace App\Filament\Resources\SchoolLessonResource\Pages;

use App\Filament\Resources\SchoolLessonResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageSchoolLessons extends ManageRecords
{
    protected static string $resource = SchoolLessonResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
