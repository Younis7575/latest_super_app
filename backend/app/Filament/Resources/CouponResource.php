<?php

namespace App\Filament\Resources;

use App\Filament\Resources\CouponResource\Pages;
use App\Models\Coupon;
use BackedEnum;
use Filament\Actions\EditAction;
use Filament\Forms\Components\DatePicker;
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
use Filament\Tables\Table;
use UnitEnum;

class CouponResource extends Resource
{
    protected static ?string $model = Coupon::class;

    protected static ?string $modelLabel = 'coupon';

    protected static ?string $pluralModelLabel = 'Coupons';

    protected static ?string $navigationLabel = 'Coupons';

    protected static string|UnitEnum|null $navigationGroup = 'Marketing';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedReceiptPercent;

    protected static ?int $navigationSort = 8;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('code')->required()->alphaNum()->unique(ignoreRecord: true),
            TextInput::make('description'),
            TextInput::make('discount')->numeric()->minValue(0)->required(),
            Toggle::make('percentage')->label('Discount is a percentage')->default(false),
            Toggle::make('for_delivery')->label('Only for the delivery fee')->default(false),
            TextInput::make('min_order_amount')->numeric()->minValue(0),
            TextInput::make('max_coupon_amount')->numeric()->minValue(0)->label('Largest discount'),
            TextInput::make('times')->numeric()->minValue(0)->integer()->label('Uses per customer (empty = unlimited)'),
            DatePicker::make('expires_on')->required(),
            Select::make('vendor_type_id')->label('Only for mini app')->relationship('vendorType', 'name')->searchable()->preload(),
            Select::make('vendor_id')->label('Only for vendor')->relationship('vendor', 'name')->searchable()->preload(),
            FileUpload::make('photo')->label('Picture')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('uploads'),
            Toggle::make('is_active')->label('Active')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('code')->searchable()->sortable(),
                TextColumn::make('discount')->numeric(2)->sortable(),
                IconColumn::make('percentage')->boolean()->label('%'),
                TextColumn::make('expires_on')->date()->sortable(),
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
        return ['index' => Pages\ManageCoupons::route('/')];
    }
}
