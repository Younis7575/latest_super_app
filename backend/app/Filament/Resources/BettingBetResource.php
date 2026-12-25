<?php

namespace App\Filament\Resources;

use App\Filament\Resources\BettingBetResource\Pages;
use App\Models\BettingBet;
use BackedEnum;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use UnitEnum;

class BettingBetResource extends Resource
{
    private const STATUS = [BettingBet::PENDING => 'Pending', BettingBet::WON => 'Won', BettingBet::REFUNDED => 'Refunded', BettingBet::LOST => 'Lost'];

    protected static ?string $model = BettingBet::class;

    protected static ?string $modelLabel = 'bet';

    protected static ?string $pluralModelLabel = 'Bets';

    protected static ?string $navigationLabel = 'Bets';

    protected static string|UnitEnum|null $navigationGroup = 'Betting';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedTicket;

    protected static ?int $navigationSort = 2;

    public static function form(Schema $schema): Schema
    {
        return $schema->components([]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('user.name')->label('Customer')->searchable(),
                TextColumn::make('match.title')->label('Match'),
                TextColumn::make('question.question')->label('Question'),
                TextColumn::make('option.name')->label('Bet on'),
                TextColumn::make('stake')->numeric(2)->sortable(),
                TextColumn::make('ratio')->label('Odds')->numeric(2),
                TextColumn::make('payout')->label('Pays if won')->numeric(2)->sortable(),
                TextColumn::make('status')->badge()->formatStateUsing(fn ($state) => self::STATUS[$state])->color(fn ($state) => [0 => 'warning', 1 => 'success', 2 => 'gray', -1 => 'danger'][$state]),
                TextColumn::make('created_at')->label('Placed')->dateTime()->sortable(),
            ])
            ->filters([SelectFilter::make('status')->options(self::STATUS)]);
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageBettingBets::route('/')];
    }
}
