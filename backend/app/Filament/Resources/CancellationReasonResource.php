<?php

namespace App\Filament\Resources;

use App\Filament\Resources\CancellationReasonResource\Pages;
use App\Models\CancellationReason;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Columns\ToggleColumn;
use Filament\Tables\Table;
use UnitEnum;

class CancellationReasonResource extends Resource
{
    protected static ?string $model = CancellationReason::class;

    protected static ?string $modelLabel = 'cancel reason';

    protected static ?string $pluralModelLabel = 'Cancel reasons';

    protected static ?string $navigationLabel = 'Cancel reasons';

    protected static string|UnitEnum|null $navigationGroup = 'Setup';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedXCircle;

    protected static ?int $navigationSort = 13;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('reason')->required()->maxLength(255),
            Select::make('type')->label('For')->options(['order' => 'Orders', 'taxi' => 'Rides'])->required()->default('order'),
            Toggle::make('is_active')->label('Active')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                TextColumn::make('reason'),
                TextColumn::make('type')->label('For')->badge(),
                ToggleColumn::make('is_active')->label('Active'),
            ])
            ->filters([])
            ->recordActions([EditAction::make(), DeleteAction::make()
            ]);
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageCancellationReasons::route('/')];
    }
}
