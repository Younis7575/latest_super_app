<?php

namespace App\Filament\Resources\FundraisingEventCategoryResource\Pages;

use App\Filament\Resources\FundraisingEventCategoryResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageFundraisingEventCategories extends ManageRecords
{
    protected static string $resource = FundraisingEventCategoryResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
