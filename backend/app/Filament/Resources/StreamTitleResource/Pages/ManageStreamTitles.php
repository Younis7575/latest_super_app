<?php

namespace App\Filament\Resources\StreamTitleResource\Pages;

use App\Filament\Resources\StreamTitleResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageStreamTitles extends ManageRecords
{
    protected static string $resource = StreamTitleResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
