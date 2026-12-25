<?php

namespace App\Filament\Resources;

use App\Filament\Resources\FundraisingEventResource\Pages;
use App\Models\FundraisingEvent;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\DateTimePicker;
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

class FundraisingEventResource extends Resource
{
    protected static ?string $model = FundraisingEvent::class;

    protected static ?string $modelLabel = 'event';

    protected static ?string $pluralModelLabel = 'Events';

    protected static ?string $navigationLabel = 'Events';

    protected static string|UnitEnum|null $navigationGroup = 'Fundraising';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedCalendarDays;

    protected static ?int $navigationSort = 2;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('title')->required()->maxLength(200),
            Select::make('fundraising_event_category_id')->label('Category')->relationship('category', 'name')->preload()->required(),
            DateTimePicker::make('starts_at')->label('When')->seconds(false)->required(),
            Toggle::make('is_active')->label('Active')->default(true),
            RichEditor::make('details')->required()->maxLength(20000)->toolbarButtons([['bold', 'italic', 'link'], ['bulletList', 'orderedList']])->columnSpanFull(),
            FileUpload::make('image')->label('Picture')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('fundraising'),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                ImageColumn::make('image')->label('')->disk('public')->square()->imageSize(40),
                TextColumn::make('title')->searchable()->sortable(),
                TextColumn::make('category.name')->label('Category'),
                TextColumn::make('starts_at')->label('When')->dateTime()->sortable(),
                ToggleColumn::make('is_active')->label('Active'),
            ])
            ->recordActions([EditAction::make(), DeleteAction::make()]);
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageFundraisingEvents::route('/')];
    }
}
