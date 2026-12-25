<?php

namespace App\Filament\Resources;

use App\Filament\Resources\BikeRentalResource\Pages;
use App\Models\BikeRental;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

class BikeRentalResource extends Resource
{
    protected static ?string $model = BikeRental::class;

    protected static ?string $modelLabel = 'bike rental';

    protected static ?string $pluralModelLabel = 'Bike rentals';

    protected static ?string $navigationLabel = 'Bike rentals';

    protected static string|UnitEnum|null $navigationGroup = 'Bike';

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
                TextColumn::make('bike.name')->label('Bike')->searchable(),
                TextColumn::make('user.name')->label('Customer')->searchable(),
                TextColumn::make('starts_on')->label('From')->date()->sortable(),
                TextColumn::make('ends_on')->label('To')->date(),
                TextColumn::make('total')->label('To pay at pick-up'),
                TextColumn::make('status')->badge()->color(fn ($state) => ['booked' => 'warning', 'completed' => 'success', 'cancelled' => 'danger'][$state] ?? 'gray'),
            ])
            ->recordActions([
                Action::make('complete')->label('Completed')->color('success')->icon(Heroicon::OutlinedCheck)->requiresConfirmation()
                    ->visible(fn (BikeRental $record) => $record->status === 'booked')
                    ->action(fn (BikeRental $record) => $record->update(['status' => 'completed'])),
                Action::make('cancel')->label('Cancel')->color('danger')->icon(Heroicon::OutlinedXMark)->requiresConfirmation()
                    ->visible(fn (BikeRental $record) => $record->status === 'booked')
                    ->action(fn (BikeRental $record) => $record->update(['status' => 'cancelled'])),
            ]);
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageBikeRentals::route('/')];
    }
}
