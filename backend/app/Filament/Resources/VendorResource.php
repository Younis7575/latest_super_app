<?php

namespace App\Filament\Resources;

use App\Filament\Resources\VendorResource\Pages;
use App\Models\Vendor;
use BackedEnum;
use Filament\Actions\EditAction;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\ImageColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Columns\ToggleColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Filters\TernaryFilter;
use Filament\Tables\Table;
use UnitEnum;

class VendorResource extends Resource
{
    protected static ?string $model = Vendor::class;

    protected static ?string $modelLabel = 'vendor';

    protected static ?string $pluralModelLabel = 'Vendors';

    protected static ?string $navigationLabel = 'Vendors';

    protected static string|UnitEnum|null $navigationGroup = 'Catalog';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedBuildingStorefront;

    protected static ?int $navigationSort = 3;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            Select::make('vendor_type_id')->label('Mini app')->relationship('vendorType', 'name')->searchable()->preload()->required(),
            TextInput::make('name')->required()->maxLength(255),
            TextInput::make('phone'),
            TextInput::make('email')->email(),
            TextInput::make('address'),
            TextInput::make('latitude')->numeric(),
            TextInput::make('longitude')->numeric(),
            Textarea::make('description')->rows(3)->columnSpanFull(),
            FileUpload::make('logo')->label('Logo')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('uploads'),
            FileUpload::make('feature_image')->label('Cover picture')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('uploads'),
            TextInput::make('base_delivery_fee')->numeric()->minValue(0)->default(0)->required(),
            TextInput::make('delivery_fee')->numeric()->minValue(0)->default(0)->required(),
            Toggle::make('charge_per_km')->label('Delivery fee is per km')->default(false),
            TextInput::make('delivery_range')->numeric()->minValue(0)->suffix('km')->default(50)->required(),
            TextInput::make('tax')->numeric()->minValue(0)->suffix('%')->maxValue(100)->default(0)->required(),
            TextInput::make('commission')->numeric()->minValue(0)->suffix('%')->maxValue(100)->default(10)->required(),
            TextInput::make('min_order')->numeric()->minValue(0),
            TextInput::make('max_order')->numeric()->minValue(0),
            TextInput::make('prepare_time'),
            TextInput::make('delivery_time'),
            Select::make('categories')->multiple()->relationship('categories', 'name', fn ($query, $get) => $query->where('categories.vendor_type_id', $get('vendor_type_id')))->preload(),
            Toggle::make('pickup')->label('Pickup')->default(true),
            Toggle::make('delivery')->label('Delivery')->default(true),
            Toggle::make('allow_schedule_order')->label('Orders for later')->default(false),
            Toggle::make('is_open')->label('Open now')->default(true),
            Toggle::make('featured')->label('Featured')->default(false),
            Toggle::make('is_active')->label('Approved')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                ImageColumn::make('logo')->label('')->disk('public')->square()->imageSize(40),
                TextColumn::make('name')->searchable()->sortable(),
                TextColumn::make('vendorType.name')->label('Mini app')->badge(),
                TextColumn::make('phone'),
                IconColumn::make('is_open')->boolean()->label('Open'),
                ToggleColumn::make('is_active')->label('Approved'),
                TextColumn::make('created_at')->label('Joined')->date()->sortable(),
            ])
            ->filters([SelectFilter::make('vendor_type_id')->label('Mini app')->relationship('vendorType', 'name'), TernaryFilter::make('is_active')->label('Approved')])
            ->recordActions([EditAction::make()
            ]);
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageVendors::route('/')];
    }
}
