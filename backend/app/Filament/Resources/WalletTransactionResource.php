<?php

namespace App\Filament\Resources;

use App\Filament\Resources\WalletTransactionResource\Pages;
use App\Models\WalletTransaction;
use BackedEnum;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

class WalletTransactionResource extends Resource
{
    protected static ?string $model = WalletTransaction::class;

    protected static ?string $modelLabel = 'wallet entry';

    protected static ?string $pluralModelLabel = 'Wallet history';

    protected static ?string $navigationLabel = 'Wallet history';

    protected static string|UnitEnum|null $navigationGroup = 'Money';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedWallet;

    protected static ?int $navigationSort = 22;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('wallet.user.name')->label('Customer')->searchable(),
                TextColumn::make('amount')->numeric(2)->sortable(),
                IconColumn::make('is_credit')->boolean()->label('Money in'),
                TextColumn::make('reason')->wrap(),
                TextColumn::make('ref'),
                TextColumn::make('created_at')->dateTime()->sortable(),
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
        return ['index' => Pages\ManageWalletTransactions::route('/')];
    }
}
