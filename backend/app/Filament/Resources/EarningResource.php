<?php

namespace App\Filament\Resources;

use App\Filament\Resources\EarningResource\Pages;
use App\Models\Earning;
use BackedEnum;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

class EarningResource extends Resource
{
    protected static ?string $model = Earning::class;

    protected static ?string $modelLabel = 'earning';

    protected static ?string $pluralModelLabel = 'Earnings';

    protected static ?string $navigationLabel = 'Earnings';

    protected static string|UnitEnum|null $navigationGroup = 'Money';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedChartBar;

    protected static ?int $navigationSort = 23;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                TextColumn::make('user.name')->label('Driver'),
                TextColumn::make('vendor.name')->label('Vendor'),
                TextColumn::make('amount')->numeric(2)->sortable()->label('Balance (minus = owes you cash)'),
                TextColumn::make('updated_at')->since(),
            ])
            ->filters([])
            ->recordActions([
            ]);
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageEarnings::route('/')];
    }
}
