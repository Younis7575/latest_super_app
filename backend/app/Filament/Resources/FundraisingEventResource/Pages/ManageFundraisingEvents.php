<?php

namespace App\Filament\Resources\FundraisingEventResource\Pages;

use App\Filament\Resources\FundraisingEventResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageFundraisingEvents extends ManageRecords
{
    protected static string $resource = FundraisingEventResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
