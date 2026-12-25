<?php

namespace App\Filament\Resources;

use App\Filament\Resources\FeedPostResource\Pages;
use App\Models\FeedPost;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Columns\ToggleColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use UnitEnum;

class FeedPostResource extends Resource
{
    protected static ?string $model = FeedPost::class;

    protected static ?string $modelLabel = 'post';

    protected static ?string $pluralModelLabel = 'Twitter, Instagram, Reddit';

    protected static ?string $navigationLabel = 'Twitter, Instagram, Reddit';

    protected static string|UnitEnum|null $navigationGroup = 'Media and social';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedChatBubbleLeftRight;

    protected static ?int $navigationSort = 6;

    public static function getEloquentQuery(): Builder
    {
        return parent::getEloquentQuery()->withCount(['replies', 'marks as likes_count' => fn ($q) => $q->where('kind', 'like')]);
    }

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            Select::make('app')->label('Mini app')->options(FeedPost::APPS)->default('reddit')->required()->disabledOn('edit'),
            TextInput::make('short_name')->label('Name shown')->required()->maxLength(60),
            TextInput::make('long_name')->label('Title')->maxLength(200)->columnSpanFull(),
            Textarea::make('body')->label('Text')->required()->maxLength(2000)->rows(5)->columnSpanFull(),
            TextInput::make('image_url')->label('Link to a picture')->url()->maxLength(1000)->dehydrateStateUsing(fn ($state) => $state ?? '')->columnSpanFull()
                ->hidden(fn (?FeedPost $record) => str_starts_with($record?->image_url ?? '', 'storage/')),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('app')->label('Mini app')->badge()->formatStateUsing(fn (string $state) => FeedPost::APPS[$state] ?? $state),
                TextColumn::make('user.name')->label('Account')->searchable(),
                TextColumn::make('short_name')->label('Name shown')->searchable(),
                TextColumn::make('body')->label('Text')->limit(60)->searchable(),
                TextColumn::make('parent_id')->label('Kind')->default(0)->formatStateUsing(fn ($state) => $state ? "Answer to {$state}" : 'Post'),
                TextColumn::make('likes_count')->label('Likes'),
                TextColumn::make('replies_count')->label('Answers'),
                ToggleColumn::make('is_active')->label('Visible'),
                TextColumn::make('created_at')->label('Posted')->since(),
            ])
            ->filters([SelectFilter::make('app')->label('Mini app')->options(FeedPost::APPS)])
            ->recordActions([EditAction::make()->mutateDataUsing(fn (array $data) => ['long_name' => $data['long_name'] ?? ''] + $data), DeleteAction::make()->modalDescription('Answers to this post are deleted too.')]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageFeedPosts::route('/')];
    }
}
