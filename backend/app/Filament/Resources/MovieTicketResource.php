<?php

namespace App\Filament\Resources;

use App\Filament\Resources\MovieTicketResource\Pages;
use App\Models\MovieTicket;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

class MovieTicketResource extends Resource
{
    protected static ?string $model = MovieTicket::class;

    protected static ?string $modelLabel = 'ticket';

    protected static ?string $pluralModelLabel = 'Cinema tickets';

    protected static ?string $navigationLabel = 'Cinema tickets';

    protected static string|UnitEnum|null $navigationGroup = 'Media and social';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedTicket;

    protected static ?int $navigationSort = 2;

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
                TextColumn::make('user.name')->label('Customer')->searchable(),
                TextColumn::make('movie.name')->label('Film')->searchable(),
                TextColumn::make('cinemaRoom.name')->label('Hall'),
                TextColumn::make('day'),
                TextColumn::make('session')->label('Time'),
                TextColumn::make('seats.seat')->label('Seats')->badge(),
                TextColumn::make('created_at')->label('Booked')->since(),
            ])
            ->recordActions([DeleteAction::make()]);
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageMovieTickets::route('/')];
    }
}
