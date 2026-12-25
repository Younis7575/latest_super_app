<?php

namespace App\Filament\Resources;

use App\Filament\Resources\FundraisingEventCategoryResource\Pages;
use App\Models\FundraisingEventCategory;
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

class FundraisingEventCategoryResource extends Resource
{
    protected static ?string $model = FundraisingEventCategory::class;

    protected static ?string $modelLabel = 'event category';

    protected static ?string $pluralModelLabel = 'Event categories';

    protected static ?string $navigationLabel = 'Event categories';

    protected static string|UnitEnum|null $navigationGroup = 'Fundraising';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedTag;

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
                TextColumn::make('events_count')->label('Events')->counts('events'),
                ToggleColumn::make('is_active')->label('Active'),
            ])
            ->recordActions([EditAction::make(), DeleteAction::make()->visible(fn (FundraisingEventCategory $record) => ! $record->events()->exists())]);
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageFundraisingEventCategories::route('/')];
    }
}
