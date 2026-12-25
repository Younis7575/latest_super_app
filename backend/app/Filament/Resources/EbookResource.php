<?php

namespace App\Filament\Resources;

use App\Filament\Resources\EbookResource\Pages;
use App\Models\Ebook;
use BackedEnum;
use Filament\Actions\EditAction;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\ImageColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Columns\ToggleColumn;
use Filament\Tables\Table;
use UnitEnum;

class EbookResource extends Resource
{
    protected static ?string $model = Ebook::class;

    protected static ?string $modelLabel = 'e-book';

    protected static ?string $pluralModelLabel = 'E-books';

    protected static ?string $navigationLabel = 'E-books';

    protected static string|UnitEnum|null $navigationGroup = 'Media and social';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedBookOpen;

    protected static ?int $navigationSort = 3;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('name')->required()->maxLength(255),
            Select::make('category_id')->label('Category')->relationship('category', 'name', fn ($query) => $query->whereHas('vendorType', fn ($t) => $t->where('slug', 'ebook')))->preload()->required(),
            TextInput::make('author_name')->label('Author')->required(),
            DatePicker::make('publish_date'),
            Textarea::make('description')->rows(3)->columnSpanFull(),
            FileUpload::make('poster')->label('Cover')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('ebooks'),
            FileUpload::make('pdf')->label('Book file (PDF)')->acceptedFileTypes(['application/pdf'])->disk('public')->directory('ebook-files')->maxSize(51200),
            TextInput::make('url')->label('Or a link')->url(),
            Toggle::make('is_active')->label('Active')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                ImageColumn::make('poster')->label('')->disk('public')->square()->imageSize(40),
                TextColumn::make('name')->searchable()->sortable(),
                TextColumn::make('author_name')->label('Author'),
                TextColumn::make('category.name')->label('Category'),
                ToggleColumn::make('is_active')->label('Active'),
            ])
            ->recordActions([EditAction::make()]);
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageEbooks::route('/')];
    }
}
