<?php

namespace App\Filament\Resources;

use App\Filament\Resources\OrderResource\Pages;
use App\Models\Order;
use App\Models\User;
use App\Services\Dispatch;
use App\Services\OrderFlow;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Actions\ViewAction;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Infolists\Components\ImageEntry;
use Filament\Infolists\Components\RepeatableEntry;
use Filament\Infolists\Components\TextEntry;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use Symfony\Component\HttpKernel\Exception\HttpException;
use UnitEnum;

class OrderResource extends Resource
{
    public const STATUS = ['pending' => 'Pending', 'scheduled' => 'Scheduled', 'preparing' => 'Preparing', 'ready' => 'Ready', 'enroute' => 'On the way', 'delivered' => 'Delivered', 'cancelled' => 'Cancelled', 'failed' => 'Failed'];

    private const COLOR = ['pending' => 'warning', 'delivered' => 'success', 'cancelled' => 'danger', 'failed' => 'danger'];

    protected static ?string $model = Order::class;

    protected static string|UnitEnum|null $navigationGroup = 'Orders';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedClipboardDocumentList;

    protected static ?string $recordTitleAttribute = 'code';

    public static function getNavigationBadge(): ?string
    {
        return (string) (Order::where('status', 'pending')->count() ?: '') ?: null;
    }

    public static function infolist(Schema $schema): Schema
    {
        $badge = fn (TextEntry $e) => $e->badge()->color(fn ($state) => self::COLOR[$state] ?? 'info');

        return $schema->components([
            Section::make('Order')->columns(3)->components([
                TextEntry::make('code'), $badge(TextEntry::make('status')), TextEntry::make('type'),
                TextEntry::make('user.name')->label('Customer'), TextEntry::make('user.phone')->label('Phone'), TextEntry::make('vendor.name')->label('Vendor')->placeholder('-'),
                TextEntry::make('driver.name')->label('Driver')->placeholder('Nobody yet'), TextEntry::make('paymentMethod.name')->label('Payment')->placeholder('-'), TextEntry::make('payment_status'),
                TextEntry::make('deliveryAddress.address')->label('Address')->placeholder('-'), TextEntry::make('note')->placeholder('-'), TextEntry::make('cancel_reason')->placeholder('-'),
            ]),
            Section::make('Ride')->columns(2)->visible(fn (Order $record) => $record->isTaxi())->components([
                TextEntry::make('taxiOrder.pickup_address')->label('From'), TextEntry::make('taxiOrder.dropoff_address')->label('To'),
                TextEntry::make('taxiOrder.trip_distance')->label('Distance')->suffix(' km'), TextEntry::make('taxiOrder.vehicleType.name')->label('Vehicle'),
            ]),
            Section::make('Items')->visible(fn (Order $record) => $record->products()->exists())->components([
                RepeatableEntry::make('products')->hiddenLabel()->columns(4)->schema([TextEntry::make('product.name'), TextEntry::make('quantity'), TextEntry::make('price')->numeric(2), TextEntry::make('options')->placeholder('-')]),
            ]),
            Section::make('Service')->columns(3)->visible(fn (Order $record) => $record->orderService()->exists())->components([
                TextEntry::make('orderService.service.name')->label('Service'), TextEntry::make('orderService.hours')->label('Quantity'), TextEntry::make('orderService.price')->label('Price')->numeric(2),
            ]),
            Section::make('Stops')->visible(fn (Order $record) => $record->stops()->exists())->components([
                RepeatableEntry::make('stops')->hiddenLabel()->columns(3)->schema([TextEntry::make('deliveryAddress.address')->label('Address'), TextEntry::make('name')->placeholder('-'), TextEntry::make('phone')->placeholder('-')]),
            ]),
            Section::make('Pictures')->visible(fn (Order $record) => filled($record->attachments))->components([
                ImageEntry::make('attachments')->hiddenLabel()->disk('public')->state(fn (Order $record) => array_column($record->attachments ?? [], 'path')),
            ]),
            Section::make('Money')->columns(4)->components(array_map(fn ($f) => TextEntry::make($f)->numeric(2), ['sub_total', 'discount', 'delivery_fee', 'tax', 'tip', 'commission', 'total'])),
            Section::make('History')->components([
                RepeatableEntry::make('statuses')->hiddenLabel()->columns(3)->schema([TextEntry::make('name')->label('Status'), TextEntry::make('created_at')->label('When')->dateTime(), TextEntry::make('reason')->placeholder('-')]),
            ]),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->poll('15s')
            ->columns([
                TextColumn::make('code')->searchable()->copyable(),
                TextColumn::make('type')->badge()->color('gray'),
                TextColumn::make('user.name')->label('Customer')->searchable(),
                TextColumn::make('vendor.name')->label('Vendor')->searchable()->placeholder('-'),
                TextColumn::make('driver.name')->label('Driver')->placeholder('-'),
                TextColumn::make('status')->badge()->color(fn ($state) => self::COLOR[$state] ?? 'info')->formatStateUsing(fn ($state) => self::STATUS[$state] ?? $state),
                TextColumn::make('payment_status')->label('Payment'),
                TextColumn::make('total')->numeric(2)->sortable(),
                TextColumn::make('created_at')->label('Placed')->since()->sortable(),
            ])
            ->filters([
                SelectFilter::make('status')->options(self::STATUS)->multiple(),
                SelectFilter::make('vendor')->relationship('vendor', 'name')->searchable()->preload(),
            ])
            ->recordActions([
                ViewAction::make(),
                Action::make('status')->label('Change status')->icon(Heroicon::OutlinedArrowPath)->visible(fn (Order $record) => ! $record->isFinished())
                    ->schema([Select::make('status')->options(self::STATUS)->required(), TextInput::make('reason')->maxLength(200)])
                    ->action(fn (Order $record, array $data, OrderFlow $flow) => self::attempt(fn () => $flow->move($record, $data['status'], $data['reason'] ?? null), 'Status changed')),
                Action::make('driver')->label('Give to driver')->icon(Heroicon::OutlinedTruck)->visible(fn (Order $record) => ! $record->isFinished() && ! $record->driver_id)
                    ->schema([Select::make('driver_id')->label('Driver')->required()->searchable()
                        ->options(fn (Order $record) => User::where('role', 'driver')->where('is_active', true)->where('driver_type', $record->isTaxi() ? '=' : '!=', 'taxi')->pluck('name', 'id'))])
                    ->action(fn (Order $record, array $data, Dispatch $dispatch) => self::attempt(fn () => abort_unless($dispatch->assign($record, User::findOrFail($data['driver_id'])), 400, 'This order already has a driver'), 'Driver added')),
            ]);
    }

    private static function attempt(callable $do, string $done): void
    {
        try {
            $do();
            Notification::make()->title($done)->success()->send();
        } catch (HttpException $e) {
            Notification::make()->title($e->getMessage())->danger()->send();
        }
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageOrders::route('/')];
    }
}
