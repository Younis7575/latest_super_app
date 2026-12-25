<?php

namespace App\Filament\Resources\SchoolAssignmentResource\Pages;

use App\Filament\Resources\SchoolAssignmentResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageSchoolAssignments extends ManageRecords
{
    protected static string $resource = SchoolAssignmentResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
