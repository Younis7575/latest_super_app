<?php

namespace App\Filament\Resources;

use App\Filament\Resources\InteriorItemResource\Pages;
use App\Models\InteriorItem;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\ImageColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Columns\ToggleColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use UnitEnum;

class InteriorItemResource extends Resource
{
    protected static ?string $model = InteriorItem::class;

    protected static ?string $modelLabel = 'entry';

    protected static ?string $pluralModelLabel = 'Interior design';

    protected static ?string $navigationLabel = 'Shops, products, rooms';

    protected static string|UnitEnum|null $navigationGroup = 'Interior design';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedHomeModern;

    public static function form(Schema $schema): Schema
    {
        $isChild = fn (Get $get) => isset(InteriorItem::PARENTS[$get('kind')]);

        return $schema->columns(2)->components([
            Select::make('kind')->label('Shown as')->options(InteriorItem::KINDS)->required()->live()->disabledOn('edit')->afterStateUpdated(fn ($set) => $set('parent_id', null)),
            Select::make('parent_id')->label('Belongs to')->visible($isChild)->required($isChild)
                ->options(fn (Get $get) => InteriorItem::where('kind', InteriorItem::PARENTS[$get('kind')] ?? '')->orderBy('name')->pluck('name', 'id')),
            TextInput::make('name')->required()->maxLength(200),
            TextInput::make('section')->label('Heading in the room')->maxLength(200)->visible(fn (Get $get) => $get('kind') === 'room_item'),
            TextInput::make('price')->numeric()->minValue(0)->maxValue(99999999)->visible(fn (Get $get) => $get('kind') === 'product'),
            TextInput::make('sort')->label('Order')->integer()->minValue(0)->default(0)->required(),
            Textarea::make('description')->maxLength(2000)->columnSpanFull()->visible(fn (Get $get) => in_array($get('kind'), ['shop', 'product', 'room'])),
            Textarea::make('specifications')->maxLength(5000)->columnSpanFull()->visible(fn (Get $get) => $get('kind') === 'room'),
            FileUpload::make('photo')->label('Picture')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('interior')->columnSpanFull()->visible(fn (Get $get) => $get('kind') !== 'design'),
            Toggle::make('is_active')->label('Active')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id')
            ->columns([
                ImageColumn::make('photo')->label('')->disk('public')->square()->imageSize(40),
                TextColumn::make('name')->searchable()->sortable(),
                TextColumn::make('kind')->label('Shown as')->badge()->formatStateUsing(fn (string $state) => InteriorItem::KINDS[$state] ?? $state),
                TextColumn::make('parent.name')->label('Belongs to')->placeholder('-'),
                TextColumn::make('price')->numeric(2)->placeholder('-'),
                ToggleColumn::make('is_active')->label('Active'),
            ])
            ->filters([SelectFilter::make('kind')->label('Shown as')->options(InteriorItem::KINDS)])
            ->recordActions([EditAction::make(), DeleteAction::make()->modalDescription('Entries that belong to this one are deleted too.')]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageInteriorItems::route('/')];
    }
}
