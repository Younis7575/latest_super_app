<?php

namespace App\Filament\Resources;

use App\Filament\Resources\UserResource\Pages;
use App\Models\User;
use App\Services\WalletService;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Actions\EditAction;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Columns\ToggleColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Filters\TernaryFilter;
use Filament\Tables\Table;
use Symfony\Component\HttpKernel\Exception\HttpException;
use UnitEnum;

class UserResource extends Resource
{
    public const ROLES = ['client' => 'Customer', 'driver' => 'Driver', 'manager' => 'Vendor', 'admin' => 'Admin'];

    protected static ?string $model = User::class;

    protected static string|UnitEnum|null $navigationGroup = 'People';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedUsers;

    protected static ?string $recordTitleAttribute = 'name';

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('name')->required()->maxLength(255),
            TextInput::make('email')->email()->required()->unique(ignoreRecord: true),
            TextInput::make('phone')->unique(ignoreRecord: true)->regex('/^\+\d{6,15}$/')->placeholder('+923001234567'),
            TextInput::make('password')->password()->revealable()->minLength(8)->required(fn (string $operation) => $operation === 'create')
                ->dehydrated(fn ($state) => filled($state))->helperText(fn (string $operation) => $operation === 'edit' ? 'Leave empty to keep the current one' : null),
            Select::make('role')->options(self::ROLES)->required()->default('client')->live()->disabled(fn (?User $record) => $record?->is(auth()->user())),
            Select::make('vendor_id')->label('Runs shop')->relationship('vendor', 'name')->searchable()->preload()->visible(fn ($get) => $get('role') === 'manager')->required(fn ($get) => $get('role') === 'manager'),
            Select::make('driver_type')->options(['regular' => 'Deliveries', 'taxi' => 'Rides'])->visible(fn ($get) => $get('role') === 'driver')->required(fn ($get) => $get('role') === 'driver'),
            FileUpload::make('photo')->image()->disk('public')->visibility('public')->directory('users'),
            Toggle::make('is_active')->label('Can sign in')->default(true)->disabled(fn (?User $record) => $record?->is(auth()->user())),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('name')->searchable()->sortable(),
                TextColumn::make('email')->searchable(),
                TextColumn::make('phone')->searchable(),
                TextColumn::make('role')->badge()->formatStateUsing(fn ($state) => self::ROLES[$state] ?? $state),
                TextColumn::make('type')->label('Works as')->badge()->formatStateUsing(fn ($state) => ucfirst($state)),
                TextColumn::make('vendor.name')->label('Shop'),
                TextColumn::make('wallet.balance')->label('Wallet')->numeric(2),
                IconColumn::make('is_online')->label('Online')->boolean(),
                ToggleColumn::make('is_active')->label('Can sign in')->disabled(fn (User $record) => $record->is(auth()->user())),
                TextColumn::make('created_at')->label('Joined')->date()->sortable(),
            ])
            ->filters([SelectFilter::make('role')->options(self::ROLES), SelectFilter::make('type')->label('Works as')->options(['doctor' => 'Doctor', 'lawyer' => 'Lawyer']), TernaryFilter::make('is_active')->label('Can sign in')])
            ->recordActions([
                EditAction::make(),
                Action::make('wallet')->label('Wallet')->icon(Heroicon::OutlinedWallet)->visible(fn (User $record) => $record->role !== 'admin')
                    ->schema([
                        Select::make('way')->label('What to do')->options(['credit' => 'Add money', 'debit' => 'Take money out'])->required()->default('credit'),
                        TextInput::make('amount')->numeric()->minValue(0.01)->required(),
                        TextInput::make('reason')->required()->default('Added by admin')->maxLength(200),
                    ])
                    ->action(function (User $record, array $data, WalletService $wallet) {
                        try {
                            $wallet->{$data['way'] === 'debit' ? 'debit' : 'credit'}($record, round((float) $data['amount'], 2), $data['reason']);
                            Notification::make()->title('Wallet updated')->success()->send();
                        } catch (HttpException $e) {
                            Notification::make()->title($e->getMessage())->danger()->send();
                        }
                    }),
            ]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageUsers::route('/')];
    }
}
