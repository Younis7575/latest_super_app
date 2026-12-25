<?php

namespace App\Filament\Resources\SchoolSliderResource\Pages;

use App\Filament\Resources\SchoolSliderResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageSchoolSliders extends ManageRecords
{
    protected static string $resource = SchoolSliderResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
