<?php

namespace App\Filament\Resources;

use App\Filament\Resources\BettingLeagueResource\Pages;
use App\Models\BettingLeague;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Columns\ToggleColumn;
use Filament\Tables\Table;
use UnitEnum;

class BettingLeagueResource extends Resource
{
    protected static ?string $model = BettingLeague::class;

    protected static ?string $modelLabel = 'league';

    protected static ?string $pluralModelLabel = 'Leagues';

    protected static ?string $navigationLabel = 'Leagues';

    protected static string|UnitEnum|null $navigationGroup = 'Betting';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedFlag;

    protected static ?int $navigationSort = 4;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('name')->required()->maxLength(200),
            Select::make('betting_category_id')->label('Sport')->relationship('category', 'name')->preload()->required(),
            Toggle::make('is_active')->label('Active')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('name')->searchable()->sortable(),
                TextColumn::make('category.name')->label('Sport'),
                TextColumn::make('matches_count')->label('Matches')->counts('matches'),
                ToggleColumn::make('is_active')->label('Active'),
            ])
            ->recordActions([EditAction::make(), DeleteAction::make()->visible(fn (BettingLeague $record) => ! $record->matches()->exists())]);
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageBettingLeagues::route('/')];
    }
}
