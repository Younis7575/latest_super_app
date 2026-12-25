<?php

namespace App\Filament\Resources;

use App\Filament\Resources\BikeBikeResource\Pages;
use App\Models\BikeBike;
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
use Filament\Tables\Columns\ImageColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Columns\ToggleColumn;
use Filament\Tables\Table;
use UnitEnum;

class BikeBikeResource extends Resource
{
    protected static ?string $model = BikeBike::class;

    protected static ?string $modelLabel = 'bike';

    protected static ?string $pluralModelLabel = 'Bikes';

    protected static ?string $navigationLabel = 'Bikes';

    protected static string|UnitEnum|null $navigationGroup = 'Bike';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedTruck;

    protected static ?int $navigationSort = 0;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('name')->required()->maxLength(100),
            Select::make('owner_id')->label('Owner')->relationship('owner', 'name')->searchable()->required(),
            TextInput::make('model')->maxLength(100),
            TextInput::make('type')->maxLength(50),
            TextInput::make('seats')->integer()->minValue(1)->maxValue(10)->default(1)->required(),
            TextInput::make('color')->maxLength(50),
            TextInput::make('buy_date')->label('Bought on')->maxLength(50),
            TextInput::make('number')->label('Plate or frame number')->maxLength(50),
            TextInput::make('rent_price')->label('Price per day')->helperText('Whole number')->integer()->minValue(1)->maxValue(1000000)->required(),
            TextInput::make('owner_name')->label('Owner name in the app')->maxLength(100),
            Textarea::make('details')->rows(3)->maxLength(2000)->columnSpanFull(),
            FileUpload::make('photo')->label('Picture')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('bikes'),
            Toggle::make('is_active')->label('Active')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                ImageColumn::make('photo')->label('')->disk('public')->square()->imageSize(40),
                TextColumn::make('name')->searchable()->sortable(),
                TextColumn::make('type'),
                TextColumn::make('owner.name')->label('Owner')->searchable(),
                TextColumn::make('rent_price')->label('Per day')->sortable(),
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
        return ['index' => Pages\ManageBikeBikes::route('/')];
    }
}
