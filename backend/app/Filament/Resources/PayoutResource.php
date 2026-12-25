<?php

namespace App\Filament\Resources;

use App\Filament\Resources\PayoutResource\Pages;
use App\Models\Earning;
use App\Models\Payout;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Support\Facades\DB;
use UnitEnum;

class PayoutResource extends Resource
{
    protected static ?string $model = Payout::class;

    protected static ?string $modelLabel = 'payout';

    protected static ?string $pluralModelLabel = 'Payout requests';

    protected static ?string $navigationLabel = 'Payout requests';

    protected static string|UnitEnum|null $navigationGroup = 'Money';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedBanknotes;

    protected static ?int $navigationSort = 24;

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
                TextColumn::make('user.name')->label('Who')->searchable(),
                TextColumn::make('vendor.name')->label('Vendor'),
                TextColumn::make('amount')->numeric(2)->sortable(),
                TextColumn::make('paymentAccount.name')->label('Account'),
                TextColumn::make('paymentAccount.number')->label('Number')->copyable(),
                TextColumn::make('status')->badge()->color(fn ($state) => ['pending' => 'warning', 'paid' => 'success'][$state] ?? 'danger'),
                TextColumn::make('created_at')->label('Asked')->since(),
            ])
            ->filters([])
            ->recordActions([
                Action::make('paid')->label('Mark as paid')->color('success')->icon(Heroicon::OutlinedCheck)->requiresConfirmation()
                    ->visible(fn (Payout $record) => $record->status === 'pending')
                    ->action(fn (Payout $record) => $record->update(['status' => 'paid'])),
                Action::make('reject')->color('danger')->icon(Heroicon::OutlinedXMark)->requiresConfirmation()->modalDescription('The money goes back to their earnings.')
                    ->visible(fn (Payout $record) => $record->status === 'pending')
                    ->action(fn (Payout $record) => DB::transaction(function () use ($record) {
                        $p = Payout::lockForUpdate()->find($record->id);
                        if ($p->status !== 'pending') {
                            return;
                        }
                        Earning::where($p->vendor_id ? ['vendor_id' => $p->vendor_id] : ['user_id' => $p->user_id])->increment('amount', $p->amount);
                        $p->update(['status' => 'rejected']);
                    })),
            ]);
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManagePayouts::route('/')];
    }
}
