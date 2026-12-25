<?php

namespace App\Filament\Resources;

use App\Filament\Resources\MusicSectionResource\Pages;
use App\Models\MusicSection;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Columns\ToggleColumn;
use Filament\Tables\Table;
use UnitEnum;

class MusicSectionResource extends Resource
{
    protected static ?string $model = MusicSection::class;

    protected static ?string $modelLabel = 'section';

    protected static ?string $pluralModelLabel = 'Music home sections';

    protected static ?string $navigationLabel = 'Music home sections';

    protected static string|UnitEnum|null $navigationGroup = 'Media and social';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedQueueList;

    protected static ?int $navigationSort = 8;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('title')->required()->maxLength(200),
            TextInput::make('short_title')->label('Line below the title')->maxLength(200),
            Select::make('layout')->options(MusicSection::LAYOUTS)->default('list_view')->required(),
            TextInput::make('sort')->label('Order')->integer()->minValue(0)->default(0)->required(),
            Select::make('songs')->relationship('songs', 'title')->multiple()->preload()->columnSpanFull(),
            Toggle::make('is_active')->label('Active')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                TextColumn::make('title')->searchable(),
                TextColumn::make('layout')->badge()->formatStateUsing(fn (string $state) => MusicSection::LAYOUTS[$state] ?? $state),
                TextColumn::make('songs_count')->label('Songs')->counts('songs'),
                TextColumn::make('sort')->label('Order')->sortable(),
                ToggleColumn::make('is_active')->label('Active'),
            ])
            ->recordActions([EditAction::make(), DeleteAction::make()]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageMusicSections::route('/')];
    }
}
