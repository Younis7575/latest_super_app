<?php

namespace App\Filament\Resources;

use App\Filament\Resources\SchoolSliderResource\Pages;
use App\Models\SchoolSlider;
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

class SchoolSliderResource extends Resource
{
    protected static ?string $model = SchoolSlider::class;

    protected static ?string $modelLabel = 'picture';

    protected static ?string $pluralModelLabel = 'Pictures on the first page';

    protected static ?string $navigationLabel = 'Pictures on the first page';

    protected static string|UnitEnum|null $navigationGroup = 'School';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedPhoto;

    protected static ?int $navigationSort = 17;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            FileUpload::make('image')->label('Picture')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('school')->required()->columnSpanFull(),
            TextInput::make('sort')->label('Order')->integer()->minValue(0)->default(0)->required(),
            Toggle::make('is_active')->label('Active')->default(true)->inline(false),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('sort')
            ->columns([
                ImageColumn::make('image')->disk('public')->imageWidth(160),
                TextColumn::make('sort')->label('Order'),
                ToggleColumn::make('is_active')->label('Active'),
            ])
            ->filters([])
            ->recordActions([
                EditAction::make(), DeleteAction::make(),
            ]);
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageSchoolSliders::route('/')];
    }
}
