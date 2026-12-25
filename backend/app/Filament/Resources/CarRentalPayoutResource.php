<?php

namespace App\Filament\Resources;

use App\Filament\Resources\CarRentalPayoutResource\Pages;
use App\Models\CarRentalPayout;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Actions\EditAction;
use Filament\Forms\Components\FileUpload;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

class CarRentalPayoutResource extends Resource
{
    protected static ?string $model = CarRentalPayout::class;

    protected static ?string $modelLabel = 'car owner payout';

    protected static ?string $pluralModelLabel = 'Owner payouts';

    protected static ?string $navigationLabel = 'Owner payouts';

    protected static string|UnitEnum|null $navigationGroup = 'Car rental';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedBanknotes;

    protected static ?int $navigationSort = 8;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            FileUpload::make('proof')->label('Proof of payment')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('carrental/proofs'),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('user.name')->label('Owner')->searchable(),
                TextColumn::make('amount')->numeric(2)->sortable(),
                TextColumn::make('method'),
                TextColumn::make('account_name'),
                TextColumn::make('account_number')->copyable(),
                TextColumn::make('bank_name'),
                TextColumn::make('ifsc_code')->label('Bank code'),
                TextColumn::make('upi_id')->label('UPI')->copyable(),
                TextColumn::make('paypal_id')->label('PayPal')->copyable(),
                TextColumn::make('status')->badge()->color(fn ($state) => ['pending' => 'warning', 'completed' => 'success', 'rejected' => 'danger'][$state] ?? 'gray'),
                TextColumn::make('created_at')->label('Asked')->since(),
            ])
            ->recordActions([
                EditAction::make()->label('Proof'),
                Action::make('paid')->label('Mark as paid')->color('success')->icon(Heroicon::OutlinedCheck)->requiresConfirmation()
                    ->visible(fn (CarRentalPayout $record) => $record->status === 'pending')
                    ->action(fn (CarRentalPayout $record) => CarRentalPayout::whereKey($record->id)->where('status', 'pending')->update(['status' => 'completed'])),
                Action::make('reject')->label('Reject')->color('danger')->icon(Heroicon::OutlinedXMark)->requiresConfirmation()->modalDescription('The money goes back to their earnings.')
                    ->visible(fn (CarRentalPayout $record) => $record->status === 'pending')
                    ->action(fn (CarRentalPayout $record) => CarRentalPayout::whereKey($record->id)->where('status', 'pending')->update(['status' => 'rejected'])),
            ]);
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageCarRentalPayouts::route('/')];
    }
}
