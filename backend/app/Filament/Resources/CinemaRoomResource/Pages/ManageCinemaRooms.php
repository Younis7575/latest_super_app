<?php

namespace App\Filament\Resources\CinemaRoomResource\Pages;

use App\Filament\Resources\CinemaRoomResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageCinemaRooms extends ManageRecords
{
    protected static string $resource = CinemaRoomResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
