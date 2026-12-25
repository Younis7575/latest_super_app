<?php

namespace App\Filament\Resources;

use App\Filament\Resources\DocReviewResource\Pages;
use App\Models\DocReview;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

class DocReviewResource extends Resource
{
    protected static ?string $model = DocReview::class;

    protected static ?string $modelLabel = 'review';

    protected static ?string $pluralModelLabel = 'Reviews';

    protected static ?string $navigationLabel = 'Reviews';

    protected static string|UnitEnum|null $navigationGroup = 'Doctor';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedStar;

    protected static ?int $navigationSort = 3;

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
                TextColumn::make('doctor.user.name')->label('Doctor')->searchable(),
                TextColumn::make('user.name')->label('Customer')->searchable(),
                TextColumn::make('rating')->sortable(),
                TextColumn::make('description')->label('Review')->wrap(),
                TextColumn::make('created_at')->since(),
            ])
            ->recordActions([
                DeleteAction::make(),
            ]);
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageDocReviews::route('/')];
    }
}
