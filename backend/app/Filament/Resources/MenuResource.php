<?php

namespace App\Filament\Resources;

use App\Filament\Resources\MenuResource\Pages;
use App\Models\Menu;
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

class MenuResource extends Resource
{
    protected static ?string $model = Menu::class;

    protected static ?string $modelLabel = 'menu';

    protected static ?string $pluralModelLabel = 'Menus';

    protected static ?string $navigationLabel = 'Menus';

    protected static string|UnitEnum|null $navigationGroup = 'Catalog';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedBookOpen;

    protected static ?int $navigationSort = 7;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            Select::make('vendor_id')->label('Vendor')->relationship('vendor', 'name')->searchable()->preload()->required(),
            TextInput::make('name')->required()->maxLength(255),
            Select::make('products')->multiple()->relationship('products', 'name', fn ($query, $get) => $query->where('products.vendor_id', $get('vendor_id')))->preload(),
            Toggle::make('is_active')->label('Active')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                TextColumn::make('name')->searchable()->sortable(),
                TextColumn::make('vendor.name')->label('Vendor'),
                TextColumn::make('products_count')->label('Products')->counts('products'),
                ToggleColumn::make('is_active')->label('Active'),
            ])
            ->filters([])
            ->recordActions([EditAction::make(), DeleteAction::make()
            ]);
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageMenus::route('/')];
    }
}
