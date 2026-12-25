<?php

namespace App\Filament\Resources\FundraisingCampaignResource\Pages;

use App\Filament\Resources\FundraisingCampaignResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageFundraisingCampaigns extends ManageRecords
{
    protected static string $resource = FundraisingCampaignResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
