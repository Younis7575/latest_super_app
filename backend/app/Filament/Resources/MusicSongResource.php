<?php

namespace App\Filament\Resources;

use App\Filament\Resources\MusicSongResource\Pages;
use App\Models\MusicSong;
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

class MusicSongResource extends Resource
{
    protected static ?string $model = MusicSong::class;

    protected static ?string $modelLabel = 'song';

    protected static ?string $pluralModelLabel = 'Songs';

    protected static ?string $navigationLabel = 'Songs';

    protected static string|UnitEnum|null $navigationGroup = 'Media and social';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedMusicalNote;

    protected static ?int $navigationSort = 7;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('title')->required()->maxLength(200),
            TextInput::make('artist')->required()->maxLength(200),
            TextInput::make('description')->maxLength(1000)->columnSpanFull(),
            FileUpload::make('audio')->label('Sound file')->helperText('MP3 or M4A, up to 30 MB. Only songs you have the rights to.')->acceptedFileTypes(['audio/mpeg', 'audio/mp4', 'audio/x-m4a', 'audio/aac', 'video/mp4'])->maxSize(30720)->disk('public')->visibility('public')->directory('music')->required(),
            FileUpload::make('image')->label('Cover')->image()->maxSize(8192)->disk('public')->visibility('public')->directory('music'),
            Toggle::make('is_active')->label('Active')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                ImageColumn::make('image')->label('')->disk('public')->square()->imageSize(40),
                TextColumn::make('title')->searchable()->sortable(),
                TextColumn::make('artist')->searchable(),
                TextColumn::make('plays')->sortable(),
                ToggleColumn::make('is_active')->label('Active'),
            ])
            ->recordActions([EditAction::make(), DeleteAction::make()]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageMusicSongs::route('/')];
    }
}
