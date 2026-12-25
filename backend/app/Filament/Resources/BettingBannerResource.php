<?php

namespace App\Filament\Resources;

use App\Filament\Resources\BettingBannerResource\Pages;
use App\Models\BettingBanner;
use BackedEnum;
use Filament\Actions\DeleteAction;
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

class BettingBannerResource extends Resource
{
    protected static ?string $model = BettingBanner::class;

    protected static ?string $modelLabel = 'slider picture';

    protected static ?string $pluralModelLabel = 'Slider pictures';

    protected static ?string $navigationLabel = 'Slider pictures';

    protected static string|UnitEnum|null $navigationGroup = 'Betting';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedPhoto;

    protected static ?int $navigationSort = 6;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('title')->required()->maxLength(200),
            FileUpload::make('image')->label('Picture (2:1)')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('betting')->required(),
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
            ->recordActions([EditAction::make(), DeleteAction::make()]);
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageBettingBanners::route('/')];
    }
}
