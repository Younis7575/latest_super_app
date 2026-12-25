<?php

namespace App\Filament\Resources;

use App\Filament\Resources\FitnessDietResource\Pages;
use App\Models\FitnessDiet;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\RichEditor;
use Filament\Forms\Components\Select;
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

class FitnessDietResource extends Resource
{
    protected static ?string $model = FitnessDiet::class;

    protected static ?string $modelLabel = 'diet';

    protected static ?string $pluralModelLabel = 'Diets';

    protected static ?string $navigationLabel = 'Diets';

    protected static string|UnitEnum|null $navigationGroup = 'Fitness';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedCake;

    protected static ?int $navigationSort = 3;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('title')->required()->maxLength(255),
            Select::make('category_id')->label('Category')->relationship('category', 'title', fn ($query) => $query->where('kind', 'diet_category'))->required()->preload(),
            TextInput::make('calories')->label('Calories, kcal')->numeric()->minValue(0)->required(),
            TextInput::make('carbs')->label('Carbs, grams')->numeric()->minValue(0)->required(),
            TextInput::make('protein')->label('Protein, grams')->numeric()->minValue(0)->required(),
            TextInput::make('fat')->label('Fat, grams')->numeric()->minValue(0)->required(),
            TextInput::make('servings')->integer()->minValue(1)->default(1)->required(),
            TextInput::make('total_time')->label('Time to make')->placeholder('20 min')->maxLength(30)->required(),
            FileUpload::make('image')->label('Picture')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('fitness'),
            RichEditor::make('ingredients')->label('Ingredients')->toolbarButtons(['bold', 'italic', 'bulletList', 'orderedList', 'link']),
            RichEditor::make('description')->label('How to make it')->toolbarButtons(['bold', 'italic', 'bulletList', 'orderedList', 'link']),
            Toggle::make('is_featured')->label('Show in the top row'),
            Toggle::make('is_premium')->label('Show the "Pro" badge')->helperText('Only a badge: the app opens it for everyone.'),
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
                TextColumn::make('category.title')->label('Category'),
                TextColumn::make('calories'),
                ToggleColumn::make('is_featured')->label('Top row'),
                ToggleColumn::make('is_active')->label('Active'),
            ])
            ->filters([])
            ->recordActions([EditAction::make(), DeleteAction::make()]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageFitnessDiets::route('/')];
    }
}
