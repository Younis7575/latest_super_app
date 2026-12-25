<?php

namespace App\Filament\Resources\MusicSongResource\Pages;

use App\Filament\Resources\MusicSongResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageMusicSongs extends ManageRecords
{
    protected static string $resource = MusicSongResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
