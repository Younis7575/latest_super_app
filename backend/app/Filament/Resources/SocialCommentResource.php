<?php

namespace App\Filament\Resources;

use App\Filament\Resources\SocialCommentResource\Pages;
use App\Models\SocialComment;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

class SocialCommentResource extends Resource
{
    protected static ?string $model = SocialComment::class;

    protected static ?string $modelLabel = 'comment';

    protected static ?string $pluralModelLabel = 'Comments';

    protected static ?string $navigationLabel = 'Comments';

    protected static string|UnitEnum|null $navigationGroup = 'Media and social';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedChatBubbleBottomCenterText;

    protected static ?int $navigationSort = 5;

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
                TextColumn::make('user.name')->label('By')->searchable(),
                TextColumn::make('post.title')->label('On'),
                TextColumn::make('comment')->searchable()->wrap(),
                TextColumn::make('created_at')->label('Written')->since(),
            ])
            ->recordActions([DeleteAction::make()]);
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageSocialComments::route('/')];
    }
}
