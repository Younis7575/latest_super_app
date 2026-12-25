<?php

namespace App\Filament\Resources;

use App\Filament\Resources\ConPostResource\Pages;
use App\Models\ConPost;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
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

class ConPostResource extends Resource
{
    protected static ?string $model = ConPost::class;

    protected static ?string $modelLabel = 'blog post';

    protected static ?string $pluralModelLabel = 'Blog posts';

    protected static ?string $navigationLabel = 'Blog posts';

    protected static string|UnitEnum|null $navigationGroup = 'Consulting';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedNewspaper;

    protected static ?int $navigationSort = 5;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('name')->label('Title')->required()->maxLength(255),
            Select::make('con_lawyer_id')->label('Written by')->relationship('lawyer', 'user_name')->getOptionLabelFromRecordUsing(fn ($record) => $record->name())->preload(),
            Textarea::make('description')->label('Text')->rows(8)->required()->maxLength(20000)->columnSpanFull(),
            FileUpload::make('image')->label('Picture')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('lawyer-post'),
            Toggle::make('is_active')->label('Shown in the app')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                ImageColumn::make('image')->label('')->disk('public')->square()->imageSize(40),
                TextColumn::make('name')->label('Title')->searchable(),
                TextColumn::make('lawyer.user.name')->label('Written by')->placeholder('-'),
                TextColumn::make('created_at')->label('Added')->since(),
                ToggleColumn::make('is_active')->label('Shown'),
            ])
            ->recordActions([
                EditAction::make(),
                DeleteAction::make(),
            ]);
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageConPosts::route('/')];
    }
}
