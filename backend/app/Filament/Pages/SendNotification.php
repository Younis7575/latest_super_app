<?php

namespace App\Filament\Pages;

use App\Models\User;
use App\Services\Firebase;
use Filament\Actions\Action;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Notifications\Notification;
use Filament\Pages\Page;

/** Push message from the office to everybody, one role, or one person. */
class SendNotification extends Page
{
    protected static string|\BackedEnum|null $navigationIcon = 'heroicon-o-bell-alert';

    protected static string|\UnitEnum|null $navigationGroup = 'Marketing';

    protected static ?string $title = 'Push notifications';

    protected string $view = 'filament.pages.send-notification';

    public function ready(): bool
    {
        return app(Firebase::class)->enabled();
    }

    protected function getHeaderActions(): array
    {
        return [
            Action::make('send')->label('Send a notification')->icon('heroicon-o-paper-airplane')->disabled(fn () => ! $this->ready())
                ->modalDescription('It goes to the phones at once and cannot be taken back.')->modalSubmitActionLabel('Send')
                ->schema([
                    // These are topics of the app. It puts everybody in "client" too, so there is no group of customers only.
                    Select::make('to')->label('Send to')->options(['all' => 'Everybody', 'driver' => 'Drivers', 'manager' => 'Vendors', 'user' => 'One person'])->default('all')->required()->live(),
                    Select::make('user_id')->label('Person')->visible(fn ($get) => $get('to') === 'user')->required()->searchable()
                        ->getSearchResultsUsing(fn (string $search) => User::where('role', '!=', 'admin')->where(fn ($q) => $q->where('name', 'like', "%{$search}%")->orWhere('phone', 'like', "%{$search}%")->orWhere('email', 'like', "%{$search}%"))->limit(20)->pluck('name', 'id')->all())
                        ->getOptionLabelUsing(fn ($value) => User::find($value)?->name),
                    TextInput::make('title')->required()->maxLength(100),
                    Textarea::make('body')->label('Message')->required()->maxLength(500)->rows(4),
                ])
                ->action(function (array $data) {
                    $sent = app(Firebase::class)->notifyTopic((string) ($data['to'] === 'user' ? $data['user_id'] : $data['to']), $data['title'], $data['body']);
                    $sent ? Notification::make()->success()->title('Notification sent')->send()
                        : Notification::make()->danger()->title('Firebase did not accept it')->body('The reason is in storage/logs/laravel.log')->send();
                }),
        ];
    }
}
