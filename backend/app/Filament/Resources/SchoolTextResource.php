<?php

namespace App\Filament\Resources;

use App\Filament\Resources\SchoolTextResource\Pages;
use App\Models\SchoolText;
use BackedEnum;
use Filament\Actions\EditAction;
use Filament\Forms\Components\RichEditor;
use Filament\Forms\Components\TextInput;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

class SchoolTextResource extends Resource
{
    protected static ?string $model = SchoolText::class;

    protected static ?string $modelLabel = 'text';

    protected static ?string $pluralModelLabel = 'Texts';

    protected static ?string $navigationLabel = 'Texts and rules';

    protected static string|UnitEnum|null $navigationGroup = 'School';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedDocumentText;

    protected static ?int $navigationSort = 19;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('label')->disabled()->columnSpanFull(),
            TextInput::make('value')->label('Text')->maxLength(300)->columnSpanFull()->visible(fn (?SchoolText $record) => ! $record?->isPage())
                ->url(fn (?SchoolText $record) => str_ends_with((string) $record?->key, 'app_link')),
            RichEditor::make('value')->label('Text')->columnSpanFull()->visible(fn (?SchoolText $record) => (bool) $record?->isPage()),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id')
            ->columns([
                TextColumn::make('label'),
                TextColumn::make('value')->label('Text')->formatStateUsing(fn ($state) => strip_tags((string) $state))->limit(80),
            ])
            ->filters([])
            ->recordActions([
                EditAction::make(),
            ]);
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageSchoolTexts::route('/')];
    }
}
