<?php

namespace App\Filament\Resources\DocDoctorResource\Pages;

use App\Filament\Resources\DocDoctorResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageDocDoctors extends ManageRecords
{
    protected static string $resource = DocDoctorResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
