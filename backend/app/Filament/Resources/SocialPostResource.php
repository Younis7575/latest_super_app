<?php

namespace App\Filament\Resources;

use App\Filament\Resources\SocialPostResource\Pages;
use App\Models\SocialPost;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\ImageColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Columns\ToggleColumn;
use Filament\Tables\Table;
use UnitEnum;

class SocialPostResource extends Resource
{
    protected static ?string $model = SocialPost::class;

    protected static ?string $modelLabel = 'post';

    protected static ?string $pluralModelLabel = 'Posts, reels and stories';

    protected static ?string $navigationLabel = 'Posts, reels and stories';

    protected static string|UnitEnum|null $navigationGroup = 'Media and social';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedHeart;

    protected static ?int $navigationSort = 4;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                ImageColumn::make('image')->label('')->disk('public')->square()->imageSize(40),
                TextColumn::make('user.name')->label('By')->searchable(),
                TextColumn::make('title')->searchable(),
                TextColumn::make('type')->badge()->formatStateUsing(fn ($state) => [1 => 'Post', 2 => 'Reel', 3 => 'Story'][$state] ?? $state),
                TextColumn::make('likes_count')->label('Likes')->counts('likes'),
                TextColumn::make('comments_count')->label('Comments')->counts('comments'),
                ToggleColumn::make('is_active')->label('Visible'),
                TextColumn::make('created_at')->label('Posted')->since(),
            ])
            ->recordActions([DeleteAction::make()]);
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageSocialPosts::route('/')];
    }
}
