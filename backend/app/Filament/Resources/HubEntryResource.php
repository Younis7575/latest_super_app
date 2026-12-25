<?php

namespace App\Filament\Resources;

use App\Filament\Resources\HubEntryResource\Pages;
use App\Models\HubEntry;
use App\Services\HubDesk;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Forms\Components\Select;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Symfony\Component\HttpKernel\Exception\HttpException;
use UnitEnum;

class HubEntryResource extends Resource
{
    protected static ?string $model = HubEntry::class;

    protected static ?string $modelLabel = 'order';

    protected static ?string $pluralModelLabel = 'Orders and bookings';

    protected static ?string $navigationLabel = 'Orders and bookings';

    protected static string|UnitEnum|null $navigationGroup = 'Apps 40-75';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedShoppingBag;

    protected static ?int $navigationSort = 4;

    /** Notes, files, health papers, moods and scores are nobody else's business: only real orders are listed. */
    public static function getEloquentQuery(): Builder
    {
        return parent::getEloquentQuery()->whereIn('type', ['cart', 'deal', 'auction', 'classified', 'courier', 'stay', 'hourly', 'slot', 'trip', 'event', 'property', 'job', 'course', 'bill', 'transfer']);
    }

    /** The rest of what the customer sent, on one line each. */
    private static function details(HubEntry $e): string
    {
        $d = $e->data ?? [];
        $lines = array_map(fn ($l) => "{$l['qty']} x {$l['title']}".($l['options'] ? ' ('.implode(', ', $l['options']).')' : ''), $d['lines'] ?? []);
        foreach (['address', 'reference', 'receiver', 'phone', 'from', 'to', 'weight', 'contents', 'days', 'guests', 'hours', 'name', 'note'] as $k) {
            if (filled($d[$k] ?? null)) {
                $lines[] = ucfirst($k).': '.$d[$k];
            }
        }
        foreach (['people', 'seats', 'extras'] as $k) {
            if ($d[$k] ?? null) {
                $lines[] = ucfirst($k).': '.implode(', ', $d[$k]);
            }
        }

        return implode("\n", $lines);
    }

    public static function table(Table $table): Table
    {
        return $table->modifyQueryUsing(fn ($query) => $query->with('app.vendorType', 'user', 'owner'))->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('code')->searchable(),
                TextColumn::make('app.vendorType.name')->label('App')->badge(),
                TextColumn::make('title')->searchable()->wrap()->description(fn (HubEntry $record) => self::details($record)),
                TextColumn::make('user.name')->label('Customer')->searchable(),
                TextColumn::make('owner.name')->label('Seller')->placeholder('Office'),
                TextColumn::make('amount')->numeric(2)->sortable(),
                TextColumn::make('paid')->label('Money')->badge()->state(fn (HubEntry $record) => ['refunded' => 'Sent back', 'paid_out' => 'Paid out'][$record->settled] ?? ($record->paid ? 'Held' : 'Not in wallet')),
                TextColumn::make('starts_at')->label('For')->dateTime('d M Y, H:i')->placeholder('-')->sortable(),
                TextColumn::make('status')->badge()->formatStateUsing(fn (string $state) => HubEntry::STATUSES[$state] ?? $state),
                TextColumn::make('created_at')->label('Ordered')->dateTime('d M Y, H:i')->sortable(),
            ])
            ->filters([
                SelectFilter::make('hub_app_id')->label('App')->options(fn () => HubItemResource::apps())->searchable(),
                SelectFilter::make('status')->options(HubEntry::STATUSES),
            ])
            ->recordActions([
                Action::make('move')->label('Change status')->visible(fn (HubEntry $record) => in_array($record->status, ['pending', 'confirmed', 'active'], true) && ! in_array($record->type, ['course', 'transfer'], true))
                    ->modalDescription('Done pays the held money to the seller. Rejected sends it back to the customer.')
                    ->schema([Select::make('to')->label('New status')->options(['confirmed' => 'Confirmed', 'active' => 'In progress', 'done' => 'Done', 'rejected' => 'Rejected'])->required()])
                    ->action(function (HubEntry $record, array $data) {
                        try {
                            app(HubDesk::class)->advance($record, $data['to'], true);
                            Notification::make()->title('Saved')->success()->send();
                        } catch (HttpException $e) {
                            Notification::make()->title($e->getMessage())->danger()->send();
                        }
                    }),
            ]);
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageHubOrders::route('/')];
    }
}
