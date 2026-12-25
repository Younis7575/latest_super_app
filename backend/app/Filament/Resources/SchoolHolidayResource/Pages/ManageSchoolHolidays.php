<?php

namespace App\Filament\Resources\SchoolHolidayResource\Pages;

use App\Filament\Resources\SchoolHolidayResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageSchoolHolidays extends ManageRecords
{
    protected static string $resource = SchoolHolidayResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
