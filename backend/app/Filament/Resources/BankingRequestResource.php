<?php

namespace App\Filament\Resources;

use App\Filament\Resources\BankingRequestResource\Pages;
use App\Models\BankingRequest;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use Symfony\Component\HttpKernel\Exception\HttpException;
use UnitEnum;

class BankingRequestResource extends Resource
{
    private const TYPES = ['deposit' => 'Deposit', 'withdrawal' => 'Withdrawal'];

    protected static ?string $model = BankingRequest::class;

    protected static ?string $modelLabel = 'request';

    protected static ?string $pluralModelLabel = 'Deposits and withdrawals';

    protected static ?string $navigationLabel = 'Deposits and withdrawals';

    protected static string|UnitEnum|null $navigationGroup = 'Banking';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedBuildingLibrary;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            Select::make('user_id')->label('Customer')->relationship('user', 'name', fn ($query) => $query->where('role', '!=', 'admin')->whereNull('deleted_at'))->searchable(['name', 'email', 'phone'])->required(),
            Select::make('type')->options(self::TYPES)->default('deposit')->required()->helperText('A withdrawal is taken from the wallet at once and returned if you reject it.'),
            TextInput::make('amount')->numeric()->minValue(1)->maxValue(1000000)->required(),
            TextInput::make('payment_method')->required()->maxLength(100)->default('Bank transfer'),
            TextInput::make('account')->label('Account or receipt number')->maxLength(255)->columnSpanFull(),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('id')->label('No.'),
                TextColumn::make('user.name')->label('Customer')->searchable(),
                TextColumn::make('type')->badge()->formatStateUsing(fn ($state) => self::TYPES[$state] ?? $state)->color('gray'),
                TextColumn::make('amount')->numeric(2)->sortable(),
                TextColumn::make('payment_method')->label('Way'),
                TextColumn::make('account')->label('Account or receipt')->copyable(),
                TextColumn::make('status')->badge()->color(fn ($state) => ['pending' => 'warning', 'approved' => 'success'][$state] ?? 'danger'),
                TextColumn::make('note')->wrap(),
                TextColumn::make('created_at')->label('Asked')->since(),
            ])
            ->filters([
                SelectFilter::make('type')->options(self::TYPES),
                SelectFilter::make('status')->options(['pending' => 'Pending', 'approved' => 'Approved', 'rejected' => 'Rejected']),
            ])
            ->recordActions([
                Action::make('approve')->color('success')->icon(Heroicon::OutlinedCheck)->requiresConfirmation()
                    ->modalDescription(fn (BankingRequest $record) => $record->type === 'deposit' ? 'The amount is added to the wallet.' : 'Pay the customer first. The amount has already left the wallet.')
                    ->visible(fn (BankingRequest $record) => $record->status === 'pending')
                    ->action(fn (BankingRequest $record) => self::decide($record, true)),
                Action::make('reject')->color('danger')->icon(Heroicon::OutlinedXMark)
                    ->modalDescription(fn (BankingRequest $record) => $record->type === 'deposit' ? 'Nothing is added to the wallet.' : 'The amount goes back to the wallet.')
                    ->schema([TextInput::make('note')->label('Reason (for your own records)')->maxLength(255)])
                    ->visible(fn (BankingRequest $record) => $record->status === 'pending')
                    ->action(fn (BankingRequest $record, array $data) => self::decide($record, false, $data['note'] ?? null)),
            ]);
    }

    private static function decide(BankingRequest $record, bool $approve, ?string $note = null): void
    {
        try {
            $record->review($approve, auth()->user(), $note);
            Notification::make()->title($approve ? 'Request approved' : 'Request rejected')->success()->send();
        } catch (HttpException $e) {
            Notification::make()->title($e->getMessage())->danger()->send();
        }
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageBankingRequests::route('/')];
    }
}
