<?php

namespace App\Filament\Resources;

use App\Filament\Resources\HubGroupResource\Pages;
use App\Models\HubApp;
use App\Models\HubGroup;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use UnitEnum;

class HubGroupResource extends Resource
{
    protected static ?string $model = HubGroup::class;

    protected static ?string $modelLabel = 'category';

    protected static ?string $pluralModelLabel = 'Categories';

    protected static ?string $navigationLabel = 'Categories';

    protected static string|UnitEnum|null $navigationGroup = 'Apps 40-75';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedTag;

    protected static ?int $navigationSort = 2;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            Select::make('hub_app_id')->label('App')->options(HubItemResource::apps())->searchable()->required()->disabledOn('edit'),
            TextInput::make('name')->required()->maxLength(120),
            TextInput::make('sort')->label('Order')->integer()->minValue(0)->default(0)->required(),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table->modifyQueryUsing(fn ($query) => $query->with('app.vendorType')->withCount('items'))->defaultSort('id')
            ->columns([
                TextColumn::make('name')->searchable()->sortable(),
                TextColumn::make('app.vendorType.name')->label('App')->badge(),
                TextColumn::make('items_count')->label('Entries'),
                TextColumn::make('sort')->label('Order')->sortable(),
            ])
            ->filters([SelectFilter::make('hub_app_id')->label('App')->options(fn () => HubItemResource::apps())->searchable()])
            ->recordActions([EditAction::make(), DeleteAction::make()->modalDescription('The entries stay, without a category.')]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageHubCategories::route('/')];
    }
}
