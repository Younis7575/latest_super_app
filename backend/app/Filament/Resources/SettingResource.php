<?php

namespace App\Filament\Resources;

use App\Filament\Resources\SettingResource\Pages;
use App\Models\Setting;
use BackedEnum;
use Filament\Actions\EditAction;
use Filament\Forms\Components\TextInput;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

class SettingResource extends Resource
{
    protected static ?string $model = Setting::class;

    protected static ?string $modelLabel = 'setting';

    protected static ?string $pluralModelLabel = 'Settings';

    protected static ?string $navigationLabel = 'Settings';

    protected static string|UnitEnum|null $navigationGroup = 'Setup';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedCog6Tooth;

    protected static ?int $navigationSort = 12;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('label')->disabled()->dehydrated(false),
            TextInput::make('value')->maxLength(2000)->helperText(fn (\App\Models\Setting $record) => $record->help),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultGroup('group')->paginated(false)
            ->columns([
                TextColumn::make('label')->label('Setting')->searchable(),
                TextColumn::make('value')->state(fn (\App\Models\Setting $record) => filled($record->value) && str_ends_with($record->key, '_key') ? 'Saved' : $record->value),
                TextColumn::make('help')->color('gray'),
            ])
            ->filters([])
            ->recordActions([EditAction::make()
            ]);
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageSettings::route('/')];
    }
}
