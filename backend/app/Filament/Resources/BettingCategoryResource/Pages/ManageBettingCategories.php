<?php

namespace App\Filament\Resources\BettingCategoryResource\Pages;

use App\Filament\Resources\BettingCategoryResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageBettingCategories extends ManageRecords
{
    protected static string $resource = BettingCategoryResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
