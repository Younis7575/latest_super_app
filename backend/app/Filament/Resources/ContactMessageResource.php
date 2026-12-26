<?php

namespace App\Filament\Resources;

use App\Filament\Resources\ContactMessageResource\Pages;
use App\Models\ContactMessage;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\ViewAction;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Columns\ToggleColumn;
use Filament\Tables\Filters\TernaryFilter;
use Filament\Tables\Table;
use UnitEnum;

class ContactMessageResource extends Resource
{
    protected static ?string $model = ContactMessage::class;

    protected static ?string $modelLabel = 'message';

    protected static ?string $pluralModelLabel = 'Contact messages';

    protected static ?string $navigationLabel = 'Contact messages';

    protected static string|UnitEnum|null $navigationGroup = 'People';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedEnvelope;

    protected static ?int $navigationSort = 9;

    /** How many still wait for an answer. */
    public static function getNavigationBadge(): ?string
    {
        return ((string) ContactMessage::where('handled', false)->count()) ?: null;
    }

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('name'),
            TextInput::make('email'),
            TextInput::make('phone'),
            TextInput::make('source')->label('Sent from'),
            Textarea::make('message')->rows(8)->columnSpanFull(),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('created_at')->label('Received')->since()->sortable(),
                TextColumn::make('name')->searchable()->description(fn (ContactMessage $record) => $record->email),
                TextColumn::make('phone'),
                TextColumn::make('message')->limit(80)->wrap()->searchable(),
                TextColumn::make('source')->label('Sent from')->badge(),
                ToggleColumn::make('handled')->label('Answered'),
            ])
            ->filters([TernaryFilter::make('handled')->label('Answered')])
            ->recordActions([ViewAction::make(), DeleteAction::make()]);
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageContactMessages::route('/')];
    }
}
