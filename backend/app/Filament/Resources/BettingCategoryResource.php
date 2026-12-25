<?php

namespace App\Filament\Resources;

use App\Filament\Resources\BettingCategoryResource\Pages;
use App\Models\BettingCategory;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Columns\ToggleColumn;
use Filament\Tables\Table;
use UnitEnum;

class BettingCategoryResource extends Resource
{
    protected static ?string $model = BettingCategory::class;

    protected static ?string $modelLabel = 'sport';

    protected static ?string $pluralModelLabel = 'Sports';

    protected static ?string $navigationLabel = 'Sports';

    protected static string|UnitEnum|null $navigationGroup = 'Betting';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedSquares2x2;

    protected static ?int $navigationSort = 3;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('name')->required()->maxLength(200),
            Toggle::make('is_active')->label('Active')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('name')->searchable()->sortable(),
                TextColumn::make('leagues_count')->label('Leagues')->counts('leagues'),
                ToggleColumn::make('is_active')->label('Active'),
            ])
            ->recordActions([EditAction::make(), DeleteAction::make()->visible(fn (BettingCategory $record) => ! $record->leagues()->exists())]);
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageBettingCategories::route('/')];
    }
}
