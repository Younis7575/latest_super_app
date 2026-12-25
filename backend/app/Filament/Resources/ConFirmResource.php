<?php

namespace App\Filament\Resources;

use App\Filament\Resources\ConFirmResource\Pages;
use App\Models\ConFirm;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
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

class ConFirmResource extends Resource
{
    protected static ?string $model = ConFirm::class;

    protected static ?string $modelLabel = 'law firm';

    protected static ?string $pluralModelLabel = 'Law firms';

    protected static ?string $navigationLabel = 'Law firms';

    protected static string|UnitEnum|null $navigationGroup = 'Consulting';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedBuildingLibrary;

    protected static ?int $navigationSort = 2;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('name')->required()->maxLength(255),
            TextInput::make('slug')->required()->maxLength(255)->alphaDash()->unique(ignoreRecord: true)->helperText('Used in the address, e.g. city-law'),
            TextInput::make('website')->url()->maxLength(255),
            TextInput::make('address')->maxLength(255)->dehydrateStateUsing(fn ($state) => (string) $state),
            Textarea::make('description')->rows(3)->columnSpanFull(),
            FileUpload::make('image')->label('Logo')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('law-firm'),
            Toggle::make('is_featured')->label('Featured'),
            Toggle::make('is_active')->label('Shown in the app')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                ImageColumn::make('image')->label('')->disk('public')->square()->imageSize(40),
                TextColumn::make('name')->searchable()->sortable(),
                TextColumn::make('lawyers_count')->label('Lawyers')->counts('lawyers'),
                ToggleColumn::make('is_featured')->label('Featured'),
                ToggleColumn::make('is_active')->label('Shown'),
            ])
            ->recordActions([
                EditAction::make(),
                DeleteAction::make(),
            ]);
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageConFirms::route('/')];
    }
}
