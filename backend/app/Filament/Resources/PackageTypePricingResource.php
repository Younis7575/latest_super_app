<?php

namespace App\Filament\Resources;

use App\Filament\Resources\PackageTypePricingResource\Pages;
use App\Models\PackageTypePricing;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

class PackageTypePricingResource extends Resource
{
    protected static ?string $model = PackageTypePricing::class;

    protected static ?string $modelLabel = 'parcel price';

    protected static ?string $pluralModelLabel = 'Parcel prices';

    protected static ?string $navigationLabel = 'Parcel prices';

    protected static string|UnitEnum|null $navigationGroup = 'Transport';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedBanknotes;

    protected static ?int $navigationSort = 19;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            Select::make('vendor_id')->label('Vendor')->relationship('vendor', 'name')->searchable()->preload()->required(),
            Select::make('package_type_id')->label('Parcel type')->relationship('packageType', 'name')->searchable()->preload()->required(),
            TextInput::make('base_price')->numeric()->minValue(0)->required(),
            TextInput::make('size_price')->numeric()->minValue(0)->required(),
            TextInput::make('distance_price')->numeric()->minValue(0)->required(),
            Toggle::make('price_per_kg')->label('Size price is per kg')->default(true),
            Toggle::make('price_per_km')->label('Distance price is per km')->default(true),
            TextInput::make('max_booking_days')->numeric()->minValue(0)->integer()->default(7),
            Toggle::make('field_required')->label('Ask weight and size')->default(true),
            Toggle::make('auto_assignment')->label('Auto move to ready')->default(false),
            Toggle::make('is_active')->label('Active')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                TextColumn::make('vendor.name')->label('Vendor'),
                TextColumn::make('packageType.name')->label('Type'),
                TextColumn::make('base_price')->numeric(2)->sortable()->label('Base'),
                TextColumn::make('size_price')->numeric(2)->sortable()->label('Size'),
                IconColumn::make('price_per_kg')->boolean()->label('Per kg'),
                TextColumn::make('distance_price')->numeric(2)->sortable()->label('Distance'),
                IconColumn::make('price_per_km')->boolean()->label('Per km'),
                IconColumn::make('is_active')->boolean()->label('Active'),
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
        return ['index' => Pages\ManagePackageTypePricings::route('/')];
    }
}
