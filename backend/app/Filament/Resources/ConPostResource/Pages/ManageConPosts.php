<?php

namespace App\Filament\Resources\ConPostResource\Pages;

use App\Filament\Resources\ConPostResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageConPosts extends ManageRecords
{
    protected static string $resource = ConPostResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
