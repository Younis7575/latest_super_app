<?php

namespace App\Filament\Resources;

use App\Filament\Resources\FundraisingDonationResource\Pages;
use App\Models\FundraisingDonation;
use BackedEnum;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use UnitEnum;

class FundraisingDonationResource extends Resource
{
    protected static ?string $model = FundraisingDonation::class;

    protected static ?string $modelLabel = 'donation';

    protected static ?string $pluralModelLabel = 'Donations';

    protected static ?string $navigationLabel = 'Donations';

    protected static string|UnitEnum|null $navigationGroup = 'Fundraising';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedBanknotes;

    protected static ?int $navigationSort = 1;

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
                TextColumn::make('campaign.title')->label('Campaign')->searchable(),
                TextColumn::make('amount')->numeric(2)->sortable(),
                TextColumn::make('created_at')->label('Given')->dateTime()->sortable(),
            ])
            ->filters([SelectFilter::make('fundraising_campaign_id')->label('Campaign')->relationship('campaign', 'title')]);
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageFundraisingDonations::route('/')];
    }
}
