<?php

namespace App\Filament\Resources\BettingNewsResource\Pages;

use App\Filament\Resources\BettingNewsResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageBettingNews extends ManageRecords
{
    protected static string $resource = BettingNewsResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
