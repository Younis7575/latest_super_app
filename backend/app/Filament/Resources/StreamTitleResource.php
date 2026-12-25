<?php

namespace App\Filament\Resources;

use App\Filament\Resources\StreamTitleResource\Pages;
use App\Models\StreamTitle;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Repeater;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\Textarea;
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

class StreamTitleResource extends Resource
{
    protected static ?string $model = StreamTitle::class;

    protected static ?string $modelLabel = 'movie or series';

    protected static ?string $pluralModelLabel = 'Movies and series';

    protected static ?string $navigationLabel = 'Movies and series';

    protected static string|UnitEnum|null $navigationGroup = 'Media and social';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedPlayCircle;

    public static function form(Schema $schema): Schema
    {
        $picture = fn (string $name) => FileUpload::make($name)->image()->disk('public')->visibility('public')->maxSize(8192)->directory('streaming');
        $video = fn () => [
            Select::make('source_type')->label('Video from')->options([1 => 'YouTube (video id)', 2 => 'Direct video link'])->default(2)->required(),
            TextInput::make('source_url')->label('Video id or link')->maxLength(1000),
        ];

        return $schema->columns(2)->components([
            Select::make('content_type')->label('Kind')->options([1 => 'Movie', 2 => 'Series'])->default(1)->required()->live(),
            TextInput::make('title')->required()->maxLength(255),
            Select::make('categories')->multiple()->preload()->required()
                ->relationship('categories', 'name', fn ($query) => $query->whereHas('vendorType', fn ($t) => $t->where('slug', 'streaming'))),
            TextInput::make('duration')->placeholder('1h 45m')->dehydrateStateUsing(fn ($state) => (string) $state),
            Textarea::make('description')->rows(3)->columnSpanFull(),
            ...$video(),
            $picture('poster')->required(),
            Toggle::make('is_featured')->label('Show in the top slider'),
            Toggle::make('top_pickup')->label('Show in top picks'),
            Toggle::make('is_active')->label('Active')->default(true),
            Repeater::make('seasons')->relationship()->visible(fn ($get) => (int) $get('content_type') === 2)->collapsed()->defaultItems(0)->columnSpanFull()->schema([
                TextInput::make('title')->required()->default('Season 1'),
                Repeater::make('episodes')->relationship()->collapsed()->defaultItems(0)->columns(2)->schema([
                    TextInput::make('episode_number')->integer()->minValue(1)->required(),
                    TextInput::make('title')->required(),
                    ...$video(),
                    TextInput::make('duration')->dehydrateStateUsing(fn ($state) => (string) $state),
                    $picture('episode_thumbnail')->label('Picture'),
                ]),
            ]),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                ImageColumn::make('poster')->label('')->disk('public')->square()->imageSize(40),
                TextColumn::make('title')->searchable()->sortable(),
                TextColumn::make('content_type')->label('Kind')->badge()->formatStateUsing(fn ($state) => (int) $state === 1 ? 'Movie' : 'Series'),
                TextColumn::make('categories.name')->label('Categories')->badge()->color('gray'),
                TextColumn::make('views_count')->label('Views')->sortable(),
                ToggleColumn::make('is_featured')->label('Slider'),
                ToggleColumn::make('is_active')->label('Active'),
            ])
            ->recordActions([EditAction::make(), DeleteAction::make()]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageStreamTitles::route('/')];
    }
}
