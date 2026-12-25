<?php

namespace App\Filament\Resources\BettingQuestionResource\Pages;

use App\Filament\Resources\BettingQuestionResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageBettingQuestions extends ManageRecords
{
    protected static string $resource = BettingQuestionResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
