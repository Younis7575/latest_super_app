<?php

namespace App\Filament\Resources;

use App\Filament\Resources\BannerResource\Pages;
use App\Models\Banner;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Select;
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

class BannerResource extends Resource
{
    protected static ?string $model = Banner::class;

    protected static ?string $modelLabel = 'banner';

    protected static ?string $pluralModelLabel = 'Banners';

    protected static ?string $navigationLabel = 'Banners';

    protected static string|UnitEnum|null $navigationGroup = 'Home screen';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedPhoto;

    protected static ?int $navigationSort = 1;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('name')->required()->maxLength(255),
            TextInput::make('link')->url(),
            Select::make('vendor_type_id')->label('Mini app')->relationship('vendorType', 'name')->searchable()->preload(),
            Select::make('vendor_id')->label('Opens shop')->relationship('vendor', 'name')->searchable()->preload(),
            Select::make('category_id')->label('Opens category')->relationship('category', 'name')->searchable()->preload(),
            TextInput::make('sort')->numeric()->minValue(0)->integer()->default(0),
            FileUpload::make('photo')->label('Picture')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('uploads')->required(),
            Toggle::make('featured')->label('Show on the home screen')->default(true),
            Toggle::make('is_active')->label('Active')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->reorderable('sort')->defaultSort('sort')
            ->columns([
                ImageColumn::make('photo')->label('')->disk('public')->square()->imageSize(40),
                TextColumn::make('name')->searchable()->sortable(),
                TextColumn::make('vendorType.name')->label('Mini app'),
                ToggleColumn::make('featured')->label('Home'),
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
        return ['index' => Pages\ManageBanners::route('/')];
    }
}
