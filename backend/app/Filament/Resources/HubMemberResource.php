<?php

namespace App\Filament\Resources;

use App\Filament\Resources\HubMemberResource\Pages;
use App\Models\HubMember;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Resources\Resource;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use UnitEnum;

class HubMemberResource extends Resource
{
    protected static ?string $model = HubMember::class;

    protected static ?string $modelLabel = 'registration';

    protected static ?string $pluralModelLabel = 'Registrations';

    protected static ?string $navigationLabel = 'Registrations';

    protected static string|UnitEnum|null $navigationGroup = 'Apps 40-75';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedUserPlus;

    protected static ?int $navigationSort = 5;

    public static function table(Table $table): Table
    {
        return $table->modifyQueryUsing(fn ($query) => $query->with('app.vendorType', 'user'))->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('name')->searchable(),
                TextColumn::make('app.vendorType.name')->label('App')->badge(),
                TextColumn::make('phone')->searchable(),
                TextColumn::make('city')->placeholder('-'),
                TextColumn::make('business')->placeholder('-')->description(fn (HubMember $record) => $record->about),
                TextColumn::make('partner')->label('Seller')->badge()->placeholder('Customer only'),
                TextColumn::make('created_at')->label('Since')->dateTime('d M Y')->sortable(),
            ])
            ->filters([
                SelectFilter::make('hub_app_id')->label('App')->options(fn () => HubItemResource::apps())->searchable(),
                SelectFilter::make('partner')->label('Seller')->options(['pending' => 'Pending', 'approved' => 'Approved', 'rejected' => 'Rejected']),
            ])
            ->recordActions([
                Action::make('approve')->label('Approve')->color('success')->visible(fn (HubMember $record) => in_array($record->partner, ['pending', 'rejected'], true))->action(fn (HubMember $record) => $record->update(['partner' => 'approved'])),
                Action::make('reject')->label('Reject')->color('danger')->requiresConfirmation()->visible(fn (HubMember $record) => in_array($record->partner, ['pending', 'approved'], true))->action(fn (HubMember $record) => $record->update(['partner' => 'rejected'])),
            ]);
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageHubRegistrations::route('/')];
    }
}
