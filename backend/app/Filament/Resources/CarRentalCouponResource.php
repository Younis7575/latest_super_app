<?php

namespace App\Filament\Resources;

use App\Filament\Resources\CarRentalCouponResource\Pages;
use App\Models\CarRentalCoupon;
use BackedEnum;
use Filament\Actions\EditAction;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\FileUpload;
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

class CarRentalCouponResource extends Resource
{
    protected static ?string $model = CarRentalCoupon::class;

    protected static ?string $modelLabel = 'car coupon';

    protected static ?string $pluralModelLabel = 'Car coupons';

    protected static ?string $navigationLabel = 'Car coupons';

    protected static string|UnitEnum|null $navigationGroup = 'Car rental';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedTicket;

    protected static ?int $navigationSort = 7;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('code')->required()->maxLength(50)->unique(ignoreRecord: true),
            TextInput::make('title')->required()->maxLength(100),
            TextInput::make('subtitle')->maxLength(100),
            TextInput::make('amount')->label('Discount (an amount, not percent)')->numeric()->minValue(1)->maxValue(1000000)->required(),
            TextInput::make('min_amount')->label('Smallest booking')->integer()->minValue(0)->maxValue(1000000)->default(0)->required(),
            DatePicker::make('expires_on')->label('Last day')->required(),
            Textarea::make('description')->rows(3)->maxLength(2000)->columnSpanFull(),
            FileUpload::make('image')->label('Picture')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('carrental/admin'),
            Toggle::make('is_active')->label('Active')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                ImageColumn::make('image')->label('')->disk('public')->square()->imageSize(40),
                TextColumn::make('code')->searchable(),
                TextColumn::make('title'),
                TextColumn::make('amount')->numeric(2),
                TextColumn::make('expires_on')->label('Last day')->date()->sortable(),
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
        return ['index' => Pages\ManageCarRentalCoupons::route('/')];
    }
}
