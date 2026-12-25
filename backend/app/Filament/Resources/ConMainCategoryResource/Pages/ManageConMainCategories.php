<?php

namespace App\Filament\Resources\ConMainCategoryResource\Pages;

use App\Filament\Resources\ConMainCategoryResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageConMainCategories extends ManageRecords
{
    protected static string $resource = ConMainCategoryResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
