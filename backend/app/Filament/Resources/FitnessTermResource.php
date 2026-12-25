<?php

namespace App\Filament\Resources;

use App\Filament\Resources\FitnessTermResource\Pages;
use App\Models\FitnessTerm;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\ImageColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Columns\ToggleColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use UnitEnum;

class FitnessTermResource extends Resource
{
    protected static ?string $model = FitnessTerm::class;

    protected static ?string $modelLabel = 'list entry';

    protected static ?string $pluralModelLabel = 'Body parts, equipment, levels';

    protected static ?string $navigationLabel = 'Body parts, equipment, levels';

    protected static string|UnitEnum|null $navigationGroup = 'Fitness';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedSquares2x2;

    protected static ?int $navigationSort = 5;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            Select::make('kind')->label('List')->options(FitnessTerm::KINDS)->required()->disabledOn('edit'),
            TextInput::make('title')->required()->maxLength(255),
            FileUpload::make('image')->label('Picture')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('fitness'),
            TextInput::make('sort')->label('Order')->integer()->minValue(0)->default(0)->required(),
            Toggle::make('is_active')->label('Active')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                ImageColumn::make('image')->label('')->disk('public')->square()->imageSize(40),
                TextColumn::make('title')->searchable()->sortable(),
                TextColumn::make('kind')->label('List')->badge()->formatStateUsing(fn ($state) => FitnessTerm::KINDS[$state] ?? $state),
                TextColumn::make('sort')->label('Order')->sortable(),
                ToggleColumn::make('is_active')->label('Active'),
            ])
            ->filters([SelectFilter::make('kind')->label('List')->options(FitnessTerm::KINDS)])
            ->recordActions([EditAction::make(), DeleteAction::make()]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageFitnessTerms::route('/')];
    }
}
