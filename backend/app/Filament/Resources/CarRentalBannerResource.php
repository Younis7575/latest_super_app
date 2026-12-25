<?php

namespace App\Filament\Resources;

use App\Filament\Resources\CarRentalBannerResource\Pages;
use App\Models\CarRentalBanner;
use BackedEnum;
use Filament\Actions\EditAction;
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

class CarRentalBannerResource extends Resource
{
    protected static ?string $model = CarRentalBanner::class;

    protected static ?string $modelLabel = 'car banner';

    protected static ?string $pluralModelLabel = 'Car banners';

    protected static ?string $navigationLabel = 'Car banners';

    protected static string|UnitEnum|null $navigationGroup = 'Car rental';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedPhoto;

    protected static ?int $navigationSort = 5;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('title')->required()->maxLength(100),
            FileUpload::make('image')->label('Picture')->image()->required()->disk('public')->visibility('public')->maxSize(8192)->directory('carrental/admin'),
            Toggle::make('is_active')->label('Active')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                ImageColumn::make('image')->label('')->disk('public')->square()->imageSize(40),
                TextColumn::make('title')->searchable()->sortable(),
                ToggleColumn::make('is_active')->label('Active'),
            ])
            ->recordActions([EditAction::make()]);
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageCarRentalBanners::route('/')];
    }
}
