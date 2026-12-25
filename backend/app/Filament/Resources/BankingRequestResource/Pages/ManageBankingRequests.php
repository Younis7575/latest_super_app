<?php

namespace App\Filament\Resources\BankingRequestResource\Pages;

use App\Filament\Resources\BankingRequestResource;
use App\Models\BankingRequest;
use App\Models\User;
use Filament\Actions\CreateAction;
use Filament\Notifications\Notification;
use Filament\Resources\Pages\ManageRecords;
use Symfony\Component\HttpKernel\Exception\HttpException;

class ManageBankingRequests extends ManageRecords
{
    protected static string $resource = BankingRequestResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()->using(function (array $data, CreateAction $action) {
            try {
                return BankingRequest::open(User::findOrFail($data['user_id']), $data['type'], (float) $data['amount'], $data['payment_method'], $data['account'] ?? null);
            } catch (HttpException $e) {
                Notification::make()->title($e->getMessage())->danger()->send();
                $action->halt();
            }
        })];
    }
}
