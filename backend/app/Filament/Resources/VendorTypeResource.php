<?php

namespace App\Filament\Resources;

use App\Filament\Resources\VendorTypeResource\Pages;
use App\Models\VendorType;
use BackedEnum;
use Filament\Actions\EditAction;
use Filament\Forms\Components\ColorPicker;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\ImageColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Columns\ToggleColumn;
use Filament\Tables\Table;
use UnitEnum;

class VendorTypeResource extends Resource
{
    protected static ?string $model = VendorType::class;

    protected static ?string $modelLabel = 'mini app';

    protected static ?string $pluralModelLabel = 'Mini apps';

    protected static ?string $navigationLabel = 'Mini apps';

    protected static string|UnitEnum|null $navigationGroup = 'Home screen';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedSquares2x2;

    protected static ?int $navigationSort = 0;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('name')->required()->maxLength(255),
            TextInput::make('description')->maxLength(255),
            ColorPicker::make('color'),
            TextInput::make('sort')->numeric()->minValue(0)->label('Position on home')->integer()->default(0),
            Toggle::make('is_active')->label('Show in the app')->default(true),
            Toggle::make('has_banners')->label('Show banners inside')->default(false),
            FileUpload::make('logo')->label('Icon')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('uploads'),
            TextInput::make('slug')->label('Opens (fixed by the app)')->disabled()->dehydrated(false),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->reorderable('sort')->defaultSort('sort')->paginated([100])
            ->columns([
                ImageColumn::make('logo')->label('')->disk('public')->square()->imageSize(40),
                TextColumn::make('name')->searchable()->sortable(),
                TextColumn::make('slug')->label('Opens'),
                TextColumn::make('sort')->label('Position')->sortable(),
                ToggleColumn::make('is_active')->label('In the app'),
            ])
            ->filters([])
            ->recordActions([EditAction::make()
            ]);
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageVendorTypes::route('/')];
    }
}
