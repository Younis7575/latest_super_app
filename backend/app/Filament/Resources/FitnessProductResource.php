<?php

namespace App\Filament\Resources;

use App\Filament\Resources\FitnessProductResource\Pages;
use App\Models\FitnessProduct;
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

class FitnessProductResource extends Resource
{
    protected static ?string $model = FitnessProduct::class;

    protected static ?string $modelLabel = 'product';

    protected static ?string $pluralModelLabel = 'Shop products';

    protected static ?string $navigationLabel = 'Shop products';

    protected static string|UnitEnum|null $navigationGroup = 'Fitness';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedShoppingBag;

    protected static ?int $navigationSort = 4;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('title')->required()->maxLength(255),
            Select::make('category_id')->label('Category')->relationship('category', 'title', fn ($query) => $query->where('kind', 'product_category'))->required()->preload(),
            TextInput::make('price')->integer()->minValue(0)->maxValue(100000000)->required()->helperText('Whole number, no cents.'),
            TextInput::make('affiliate_link')->label('Seller page')->url()->required()->maxLength(1000)->helperText('"Buy now" opens this page. Nothing is paid inside the app.'),
            FileUpload::make('image')->label('Picture')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('fitness'),
            RichEditor::make('description')->label('Description')->toolbarButtons(['bold', 'italic', 'bulletList', 'orderedList', 'link']),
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
                TextColumn::make('price')->numeric()->sortable(),
                ToggleColumn::make('is_active')->label('Active'),
            ])
            ->filters([])
            ->recordActions([EditAction::make(), DeleteAction::make()]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageFitnessProducts::route('/')];
    }
}
