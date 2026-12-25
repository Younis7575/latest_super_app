<?php

namespace App\Filament\Resources\MusicSectionResource\Pages;

use App\Filament\Resources\MusicSectionResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageMusicSections extends ManageRecords
{
    protected static string $resource = MusicSectionResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
