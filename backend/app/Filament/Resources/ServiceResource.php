<?php

namespace App\Filament\Resources;

use App\Filament\Resources\ServiceResource\Pages;
use App\Models\Service;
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

class ServiceResource extends Resource
{
    protected static ?string $model = Service::class;

    protected static ?string $modelLabel = 'service';

    protected static ?string $pluralModelLabel = 'Services';

    protected static ?string $navigationLabel = 'Services';

    protected static string|UnitEnum|null $navigationGroup = 'Catalog';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedWrenchScrewdriver;

    protected static ?int $navigationSort = 6;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            Select::make('vendor_id')->label('Vendor')->relationship('vendor', 'name')->searchable()->preload()->required(),
            Select::make('category_id')->label('Category')->relationship('category', 'name')->searchable()->preload()->required(),
            TextInput::make('name')->required()->maxLength(255),
            TextInput::make('price')->numeric()->minValue(0)->required(),
            TextInput::make('discount_price')->numeric()->minValue(0)->label('Sale price'),
            Select::make('duration')->label('Price is per')->options(['fixed' => 'Fixed', 'hour' => 'Hour', 'day' => 'Day', 'month' => 'Month', 'year' => 'Year'])->default('fixed')->required(),
            RichEditor::make('description')->columnSpanFull(),
            FileUpload::make('photos')->label('Pictures')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('uploads')->multiple()->reorderable()->maxFiles(8)->columnSpanFull(),
            Repeater::make('optionGroups')->label('Choices (size, extras...)')->relationship()->collapsed()->defaultItems(0)->columnSpanFull()->schema([TextInput::make('name')->required(), Toggle::make('required'), Toggle::make('multiple')->label('Can pick several'), TextInput::make('max_options')->integer()->minValue(1), Repeater::make('options')->relationship()->schema([TextInput::make('name')->required(), TextInput::make('price')->numeric()->minValue(0)->default(0)->required()])->columns(2)->columnSpanFull()])->columns(2),
            Toggle::make('location')->label('Done at the customer address')->default(true),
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
                TextColumn::make('vendor.name')->label('Vendor'),
                TextColumn::make('price')->numeric(2)->sortable(),
                TextColumn::make('duration'),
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
        return ['index' => Pages\ManageServices::route('/')];
    }
}
