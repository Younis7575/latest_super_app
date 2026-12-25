<?php

namespace App\Filament\Resources;

use App\Filament\Resources\ConMainCategoryResource\Pages;
use App\Models\ConMainCategory;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Repeater;
use Filament\Forms\Components\TextInput;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\ImageColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

class ConMainCategoryResource extends Resource
{
    protected static ?string $model = ConMainCategory::class;

    protected static ?string $modelLabel = 'area of law';

    protected static ?string $pluralModelLabel = 'Areas of law';

    protected static ?string $navigationLabel = 'Areas of law';

    protected static string|UnitEnum|null $navigationGroup = 'Consulting';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedScale;

    protected static ?int $navigationSort = 0;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('name')->required()->maxLength(255),
            FileUpload::make('icon')->label('Icon')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('lawyer-category')->helperText('A PNG with a clear background: the app colours it.'),
            Repeater::make('categories')->relationship()->columnSpanFull()->columns(2)->defaultItems(0)->reorderable(false)->schema([
                TextInput::make('name')->required()->maxLength(255),
                TextInput::make('slug')->required()->maxLength(255)->alphaDash()->unique(ignoreRecord: true)->helperText('Used in the address, e.g. family-law'),
            ]),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                ImageColumn::make('icon')->label('')->disk('public')->imageSize(40),
                TextColumn::make('name')->searchable(),
                TextColumn::make('categories.name')->label('Categories')->badge(),
            ])
            ->recordActions([
                EditAction::make(),
                // The home screen of the app always draws four.
                DeleteAction::make()->visible(fn () => ConMainCategory::count() > 4),
            ]);
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageConMainCategories::route('/')];
    }
}
