<?php

namespace App\Filament\Resources\EbookResource\Pages;

use App\Filament\Resources\EbookResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageEbooks extends ManageRecords
{
    protected static string $resource = EbookResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
