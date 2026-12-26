<?php

namespace App\Filament\Resources;

use App\Filament\Resources\PageResource\Pages;
use App\Models\Page;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Actions\EditAction;
use Filament\Forms\Components\RichEditor;
use Filament\Forms\Components\TextInput;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

class PageResource extends Resource
{
    protected static ?string $model = Page::class;

    protected static ?string $modelLabel = 'page';

    protected static ?string $pluralModelLabel = 'Pages';

    protected static ?string $navigationLabel = 'Pages';

    protected static string|UnitEnum|null $navigationGroup = 'Setup';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedDocumentText;

    protected static ?int $navigationSort = 11;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('title')->required()->maxLength(255),
            RichEditor::make('body')->label('What visitors read')->columnSpanFull(),
            RichEditor::make('draft')->label('Draft, not public yet')->helperText('Read it and change what you like, then save. "Publish draft" in the list puts it in place of the text above.')
                ->visible(fn (?Page $record) => filled($record?->draft))->columnSpanFull(),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                TextColumn::make('title')->searchable()->sortable(),
                TextColumn::make('slug'),
                TextColumn::make('draft')->label('State')->badge()->state(fn (Page $record) => filled($record->draft) ? 'Draft waiting for you' : 'Public')->color(fn (string $state) => $state === 'Public' ? 'success' : 'warning'),
                TextColumn::make('updated_at')->label('Changed')->since(),
            ])
            ->filters([])
            ->recordActions([
                Action::make('publish')->label('Publish draft')->icon(Heroicon::OutlinedCheck)->color('success')->requiresConfirmation()
                    ->modalDescription('Everybody can read the draft then, in the app and on the website.')
                    ->visible(fn (Page $record) => filled($record->draft))->action(fn (Page $record) => $record->publishDraft()),
                EditAction::make(),
            ]);
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManagePages::route('/')];
    }
}
