<?php

namespace App\Filament\Resources;

use App\Filament\Resources\MovieResource\Pages;
use App\Models\Movie;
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

class MovieResource extends Resource
{
    protected static ?string $model = Movie::class;

    protected static ?string $modelLabel = 'film';

    protected static ?string $pluralModelLabel = 'Films';

    protected static ?string $navigationLabel = 'Films';

    protected static string|UnitEnum|null $navigationGroup = 'Media and social';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedFilm;

    protected static ?int $navigationSort = 0;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('name')->required()->maxLength(255),
            Select::make('category_id')->label('Category')->relationship('category', 'name', fn ($query) => $query->whereHas('vendorType', fn ($t) => $t->where('slug', 'ticket')))->preload()->required(),
            Select::make('cinema_room_id')->label('Hall')->relationship('cinemaRoom', 'name')->preload()->required(),
            TextInput::make('duration')->placeholder('1h 45m'),
            Textarea::make('details')->rows(3)->columnSpanFull(),
            FileUpload::make('image')->label('Poster')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('movies'),
            Toggle::make('is_active')->label('Active')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                ImageColumn::make('image')->label('')->disk('public')->square()->imageSize(40),
                TextColumn::make('name')->searchable()->sortable(),
                TextColumn::make('category.name')->label('Category'),
                TextColumn::make('cinemaRoom.name')->label('Hall'),
                TextColumn::make('duration'),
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
        return ['index' => Pages\ManageMovies::route('/')];
    }
}
