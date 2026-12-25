<?php

namespace App\Filament\Resources\SchoolSlotResource\Pages;

use App\Filament\Resources\SchoolSlotResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageSchoolSlots extends ManageRecords
{
    protected static string $resource = SchoolSlotResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
