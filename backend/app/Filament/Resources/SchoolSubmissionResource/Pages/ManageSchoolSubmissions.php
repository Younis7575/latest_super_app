<?php

namespace App\Filament\Resources\SchoolSubmissionResource\Pages;

use App\Filament\Resources\SchoolSubmissionResource;
use Filament\Resources\Pages\ManageRecords;

class ManageSchoolSubmissions extends ManageRecords
{
    protected static string $resource = SchoolSubmissionResource::class;

    protected function getHeaderActions(): array
    {
        return [];
    }
}
