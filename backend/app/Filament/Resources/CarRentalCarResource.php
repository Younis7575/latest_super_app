<?php

namespace App\Filament\Resources;

use App\Filament\Resources\CarRentalCarResource\Pages;
use App\Models\CarRentalCar;
use BackedEnum;
use App\Models\CarRentalFacility;
use Filament\Actions\EditAction;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\ImageColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Columns\ToggleColumn;
use Filament\Tables\Table;
use UnitEnum;

class CarRentalCarResource extends Resource
{
    protected static ?string $model = CarRentalCar::class;

    protected static ?string $modelLabel = 'rental car';

    protected static ?string $pluralModelLabel = 'Cars';

    protected static ?string $navigationLabel = 'Cars';

    protected static string|UnitEnum|null $navigationGroup = 'Car rental';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedTruck;

    protected static ?int $navigationSort = 0;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('title')->required()->maxLength(100),
            TextInput::make('number')->label('Plate')->required()->maxLength(50),
            Select::make('owner_id')->label('Owner')->relationship('owner', 'name')->searchable()->required(),
            Select::make('city_id')->label('City')->relationship('city', 'title')->preload()->required(),
            Select::make('type_id')->label('Type')->relationship('type', 'title')->preload()->required(),
            Select::make('brand_id')->label('Brand')->relationship('brand', 'title')->preload()->required(),
            TextInput::make('price')->label('Price without driver')->numeric()->minValue(1)->maxValue(1000000)->required(),
            TextInput::make('price_with_driver')->helperText('0 = not offered with a driver')->numeric()->minValue(0)->maxValue(1000000)->default(0)->required(),
            Toggle::make('per_hour')->label('Price is per hour (off = per day)'),
            TextInput::make('min_hours')->label('Shortest booking, hours')->integer()->minValue(1)->maxValue(720)->default(1)->required(),
            TextInput::make('seats')->integer()->minValue(1)->maxValue(100)->default(5)->required(),
            Select::make('fuel')->options(['Petrol', 'Diesel', 'Electric', 'CNG', 'Petrol and CNG'])->default(0)->required(),
            TextInput::make('engine_hp')->label('Engine, hp')->maxLength(20),
            TextInput::make('total_km')->label('Driven, km')->maxLength(20),
            TextInput::make('driver_name')->maxLength(100),
            TextInput::make('driver_mobile')->maxLength(30),
            Select::make('facility_ids')->label('Facilities')->multiple()->options(fn () => CarRentalFacility::pluck('title', 'id')),
            TextInput::make('address')->label('Pick-up address')->required()->maxLength(255),
            TextInput::make('lat')->label('Latitude')->numeric()->minValue(-90)->maxValue(90)->required(),
            TextInput::make('lng')->label('Longitude')->numeric()->minValue(-180)->maxValue(180)->required(),
            Textarea::make('description')->rows(3)->maxLength(3000)->columnSpanFull(),
            FileUpload::make('images')->label('Pictures')->image()->multiple()->maxFiles(10)->required()->disk('public')->visibility('public')->maxSize(8192)->directory('carrental/cars'),
            FileUpload::make('gallery')->label('Gallery')->image()->multiple()->maxFiles(10)->disk('public')->visibility('public')->maxSize(8192)->directory('carrental/cars'),
            Toggle::make('has_ac')->label('Air conditioning')->default(true),
            Toggle::make('is_automatic')->label('Automatic gear'),
            Toggle::make('is_published')->label('Published')->default(true),
            Toggle::make('is_featured')->label('Featured'),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                ImageColumn::make('images')->label('')->disk('public')->square()->imageSize(40)->limit(1),
                TextColumn::make('title')->searchable()->sortable(),
                TextColumn::make('number')->label('Plate')->searchable(),
                TextColumn::make('owner.name')->label('Owner')->searchable(),
                TextColumn::make('city.title')->label('City'),
                TextColumn::make('price')->numeric(2)->sortable(),
                ToggleColumn::make('is_published')->label('Published'),
                ToggleColumn::make('is_featured')->label('Featured'),
            ])
            ->recordActions([EditAction::make()]);
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageCarRentalCars::route('/')];
    }
}
