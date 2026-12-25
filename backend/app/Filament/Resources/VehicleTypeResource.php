<?php

namespace App\Filament\Resources;

use App\Filament\Resources\VehicleTypeResource\Pages;
use App\Models\VehicleType;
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

class VehicleTypeResource extends Resource
{
    protected static ?string $model = VehicleType::class;

    protected static ?string $modelLabel = 'vehicle type';

    protected static ?string $pluralModelLabel = 'Vehicle types';

    protected static ?string $navigationLabel = 'Vehicle types';

    protected static string|UnitEnum|null $navigationGroup = 'Transport';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedTruck;

    protected static ?int $navigationSort = 15;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('name')->required()->maxLength(255),
            TextInput::make('slug')->required()->alphaDash()->unique(ignoreRecord: true),
            TextInput::make('base_fare')->numeric()->minValue(0)->required(),
            TextInput::make('distance_fare')->numeric()->minValue(0)->required()->label('Fare per km'),
            TextInput::make('time_fare')->numeric()->minValue(0)->required()->label('Fare per minute'),
            TextInput::make('min_fare')->numeric()->minValue(0)->required()->label('Smallest fare'),
            FileUpload::make('photo')->label('Picture')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('uploads'),
            Toggle::make('is_active')->label('Active')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                ImageColumn::make('photo')->label('')->disk('public')->square()->imageSize(40),
                TextColumn::make('name'),
                TextColumn::make('base_fare')->numeric(2)->sortable()->label('Base'),
                TextColumn::make('distance_fare')->numeric(2)->sortable()->label('Per km'),
                TextColumn::make('time_fare')->numeric(2)->sortable()->label('Per minute'),
                TextColumn::make('min_fare')->numeric(2)->sortable()->label('Smallest'),
                ToggleColumn::make('is_active')->label('Active'),
            ])
            ->filters([])
            ->recordActions([EditAction::make()
            ]);
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageVehicleTypes::route('/')];
    }
}
