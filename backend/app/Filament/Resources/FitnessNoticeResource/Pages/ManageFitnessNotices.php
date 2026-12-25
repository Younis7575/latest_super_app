<?php

namespace App\Filament\Resources\FitnessNoticeResource\Pages;

use App\Filament\Resources\FitnessNoticeResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageFitnessNotices extends ManageRecords
{
    protected static string $resource = FitnessNoticeResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
