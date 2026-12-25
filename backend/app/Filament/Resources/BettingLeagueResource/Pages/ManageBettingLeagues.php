<?php

namespace App\Filament\Resources\BettingLeagueResource\Pages;

use App\Filament\Resources\BettingLeagueResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageBettingLeagues extends ManageRecords
{
    protected static string $resource = BettingLeagueResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
