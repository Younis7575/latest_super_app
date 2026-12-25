<?php

namespace App\Filament\Resources\BettingMatchResource\Pages;

use App\Filament\Resources\BettingMatchResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageBettingMatches extends ManageRecords
{
    protected static string $resource = BettingMatchResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
