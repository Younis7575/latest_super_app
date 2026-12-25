<?php

namespace App\Filament\Resources;

use App\Filament\Resources\ProductResource\Pages;
use App\Models\Product;
use BackedEnum;
use Filament\Actions\EditAction;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Repeater;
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
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use UnitEnum;

class ProductResource extends Resource
{
    protected static ?string $model = Product::class;

    protected static ?string $modelLabel = 'product';

    protected static ?string $pluralModelLabel = 'Products';

    protected static ?string $navigationLabel = 'Products';

    protected static string|UnitEnum|null $navigationGroup = 'Catalog';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedShoppingBag;

    protected static ?int $navigationSort = 5;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            Select::make('vendor_id')->label('Vendor')->relationship('vendor', 'name')->searchable()->preload()->required(),
            Select::make('category_id')->label('Category')->relationship('category', 'name')->searchable()->preload(),
            Select::make('subcategory_id')->label('Sub category')->relationship('subcategory', 'name')->searchable()->preload(),
            TextInput::make('name')->required()->maxLength(255),
            TextInput::make('price')->numeric()->minValue(0)->required(),
            TextInput::make('discount_price')->numeric()->minValue(0)->default(0)->label('Sale price (0 = no sale)'),
            TextInput::make('available_qty')->numeric()->minValue(0)->integer()->label('Stock (empty = unlimited)'),
            TextInput::make('capacity')->label('Size or weight'),
            TextInput::make('unit'),
            RichEditor::make('description')->columnSpanFull(),
            FileUpload::make('photos')->label('Pictures')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('uploads')->multiple()->reorderable()->maxFiles(8)->columnSpanFull(),
            Repeater::make('optionGroups')->label('Choices (size, extras...)')->relationship()->collapsed()->defaultItems(0)->columnSpanFull()->schema([TextInput::make('name')->required(), Toggle::make('required'), Toggle::make('multiple')->label('Can pick several'), TextInput::make('max_options')->integer()->minValue(1), Repeater::make('options')->relationship()->schema([TextInput::make('name')->required(), TextInput::make('price')->numeric()->minValue(0)->default(0)->required()])->columns(2)->columnSpanFull()])->columns(2),
            Toggle::make('featured')->label('Featured')->default(false),
            Toggle::make('deliverable')->label('Can be delivered')->default(true),
            Toggle::make('age_restricted')->label('Adults only')->default(false),
            Toggle::make('is_active')->label('Active')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                ImageColumn::make('photos')->label('')->disk('public')->square()->imageSize(40)->limit(1),
                TextColumn::make('name')->searchable()->sortable(),
                TextColumn::make('vendor.name')->label('Vendor')->searchable(),
                TextColumn::make('price')->numeric(2)->sortable(),
                TextColumn::make('discount_price')->numeric(2)->sortable()->label('Sale'),
                TextColumn::make('available_qty')->label('Stock')->sortable(),
                ToggleColumn::make('is_active')->label('Active'),
            ])
            ->filters([SelectFilter::make('vendor')->relationship('vendor', 'name')->searchable()->preload()])
            ->recordActions([EditAction::make()
            ]);
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageProducts::route('/')];
    }
}
