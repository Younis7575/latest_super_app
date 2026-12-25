<?php

namespace App\Filament\Resources\DocSpecialityResource\Pages;

use App\Filament\Resources\DocSpecialityResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageDocSpecialities extends ManageRecords
{
    protected static string $resource = DocSpecialityResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
