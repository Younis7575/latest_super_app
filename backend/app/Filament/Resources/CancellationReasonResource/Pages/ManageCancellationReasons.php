<?php

namespace App\Filament\Resources\CancellationReasonResource\Pages;

use App\Filament\Resources\CancellationReasonResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageCancellationReasons extends ManageRecords
{
    protected static string $resource = CancellationReasonResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
