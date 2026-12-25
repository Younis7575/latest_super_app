<?php

namespace App\Filament\Resources;

use App\Filament\Resources\CarRentalBookingResource\Pages;
use App\Models\CarRentalBooking;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

class CarRentalBookingResource extends Resource
{
    protected static ?string $model = CarRentalBooking::class;

    protected static ?string $modelLabel = 'car booking';

    protected static ?string $pluralModelLabel = 'Car bookings';

    protected static ?string $navigationLabel = 'Car bookings';

    protected static string|UnitEnum|null $navigationGroup = 'Car rental';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedCalendarDays;

    protected static ?int $navigationSort = 1;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('id')->label('No.')->sortable(),
                TextColumn::make('car.title')->label('Car')->searchable(),
                TextColumn::make('user.name')->label('Customer')->searchable(),
                TextColumn::make('pickup_at')->label('Pick-up')->dateTime()->sortable(),
                TextColumn::make('return_at')->label('Return')->dateTime(),
                TextColumn::make('wallet_amount')->label('From wallet')->numeric(2),
                TextColumn::make('due_amount')->label('At pick-up')->numeric(2),
                TextColumn::make('status')->badge()->color(fn ($state) => ['Pending' => 'warning', 'Pick_up' => 'info', 'Drop' => 'info', 'Completed' => 'success', 'Cancelled' => 'danger'][$state] ?? 'gray'),
                TextColumn::make('rating'),
            ])
            ->recordActions([
                Action::make('complete')->label('Completed')->color('success')->icon(Heroicon::OutlinedCheck)->requiresConfirmation()
                    ->visible(fn (CarRentalBooking $record) => $record->status === 'Drop')
                    ->action(fn (CarRentalBooking $record) => $record->advance('Drop', 'Completed')),
                Action::make('cancel')->label('Cancel')->color('danger')->icon(Heroicon::OutlinedXMark)->requiresConfirmation()->modalDescription('Money paid from the wallet goes back to the customer.')
                    ->visible(fn (CarRentalBooking $record) => $record->status === 'Pending')
                    ->action(fn (CarRentalBooking $record) => $record->cancel('Cancelled by the administrator')),
            ]);
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageCarRentalBookings::route('/')];
    }
}
