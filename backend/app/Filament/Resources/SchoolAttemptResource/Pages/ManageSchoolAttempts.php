<?php

namespace App\Filament\Resources\SchoolAttemptResource\Pages;

use App\Filament\Resources\SchoolAttemptResource;
use Filament\Resources\Pages\ManageRecords;

class ManageSchoolAttempts extends ManageRecords
{
    protected static string $resource = SchoolAttemptResource::class;

    protected function getHeaderActions(): array
    {
        return [];
    }
}
