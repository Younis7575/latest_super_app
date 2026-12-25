<?php

namespace App\Filament\Resources\SchoolTextResource\Pages;

use App\Filament\Resources\SchoolTextResource;
use Filament\Resources\Pages\ManageRecords;

class ManageSchoolTexts extends ManageRecords
{
    protected static string $resource = SchoolTextResource::class;

    protected function getHeaderActions(): array
    {
        return [];
    }
}
