<?php

namespace App\Filament\Resources;

use App\Filament\Resources\VehicleResource\Pages;
use App\Models\Vehicle;
use BackedEnum;
use Filament\Actions\EditAction;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Columns\ToggleColumn;
use Filament\Tables\Filters\TernaryFilter;
use Filament\Tables\Table;
use UnitEnum;

class VehicleResource extends Resource
{
    protected static ?string $model = Vehicle::class;

    protected static ?string $modelLabel = 'vehicle';

    protected static ?string $pluralModelLabel = 'Vehicles';

    protected static ?string $navigationLabel = 'Vehicles';

    protected static string|UnitEnum|null $navigationGroup = 'Transport';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedTruck;

    protected static ?int $navigationSort = 16;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            Select::make('driver_id')->label('Driver')->relationship('driver', 'name', fn ($query) => $query->where('role', 'driver'))->searchable()->preload()->required(),
            Select::make('car_model_id')->label('Model')->relationship('carModel', 'name')->searchable()->preload()->required(),
            Select::make('vehicle_type_id')->label('Vehicle type')->relationship('vehicleType', 'name')->searchable()->preload()->required(),
            TextInput::make('reg_no')->required()->label('Number plate'),
            TextInput::make('color')->required(),
            FileUpload::make('photo')->label('Picture')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('uploads'),
            Toggle::make('verified')->label('Approved')->default(true),
            Toggle::make('is_active')->label('In use')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                TextColumn::make('reg_no')->label('Number plate')->searchable(),
                TextColumn::make('driver.name')->label('Driver')->searchable(),
                TextColumn::make('carModel.name')->label('Model'),
                TextColumn::make('vehicleType.name')->label('Type'),
                ToggleColumn::make('verified')->label('Approved'),
                IconColumn::make('is_active')->boolean()->label('In use'),
            ])
            ->filters([TernaryFilter::make('verified')->label('Approved')])
            ->recordActions([EditAction::make()
            ]);
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageVehicles::route('/')];
    }
}
