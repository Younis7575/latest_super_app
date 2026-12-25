<?php

namespace App\Filament\Resources\SchoolExamResource\Pages;

use App\Filament\Resources\SchoolExamResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageSchoolExams extends ManageRecords
{
    protected static string $resource = SchoolExamResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
