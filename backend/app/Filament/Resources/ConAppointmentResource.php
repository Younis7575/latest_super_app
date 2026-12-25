<?php

namespace App\Filament\Resources;

use App\Filament\Resources\ConAppointmentResource\Pages;
use App\Models\ConAppointment;
use App\Models\ConSchedule;
use App\Services\AppointmentDesk;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use Symfony\Component\HttpKernel\Exception\HttpException;
use UnitEnum;

class ConAppointmentResource extends Resource
{
    protected static ?string $model = ConAppointment::class;

    protected static ?string $modelLabel = 'appointment';

    protected static ?string $pluralModelLabel = 'Appointments';

    protected static ?string $navigationLabel = 'Appointments';

    protected static string|UnitEnum|null $navigationGroup = 'Consulting';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedCalendarDays;

    protected static ?int $navigationSort = 3;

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
                TextColumn::make('id')->label('No.'),
                TextColumn::make('customer.name')->label('Customer')->searchable(),
                TextColumn::make('lawyer.user.name')->label('Lawyer')->searchable(),
                TextColumn::make('date')->date('d M Y')->sortable(),
                TextColumn::make('start_min')->label('Time')->formatStateUsing(fn ($state) => AppointmentDesk::label($state))->placeholder('-'),
                TextColumn::make('type')->formatStateUsing(fn ($state) => ConSchedule::TYPES[$state] ?? $state),
                TextColumn::make('fee')->numeric(2),
                IconColumn::make('is_paid')->label('Paid in the app')->boolean(),
                TextColumn::make('settled')->label('Money')->formatStateUsing(fn ($state) => ['paid_out' => 'Paid out', 'refunded' => 'Refunded'][$state] ?? $state)->placeholder('-'),
                TextColumn::make('status')->badge()->formatStateUsing(fn ($state) => ConAppointment::NAMES[$state] ?? $state)->color(fn ($state) => match ($state) {
                    ConAppointment::NEW => 'warning', ConAppointment::ACCEPTED => 'info', ConAppointment::COMPLETED => 'success', default => 'danger',
                }),
            ])
            ->description('The customer\'s case is private and is not shown here.')
            ->filters([SelectFilter::make('status')->options(ConAppointment::NAMES)])
            ->recordActions([
                Action::make('accept')->icon(Heroicon::OutlinedCheck)->requiresConfirmation()
                    ->visible(fn (ConAppointment $record) => $record->status === ConAppointment::NEW)
                    ->action(fn (ConAppointment $record) => self::move($record, [ConAppointment::NEW], ConAppointment::ACCEPTED)),
                Action::make('complete')->color('success')->icon(Heroicon::OutlinedCheckBadge)->requiresConfirmation()->modalDescription('Money paid in the app goes to the wallet of the lawyer.')
                    ->visible(fn (ConAppointment $record) => $record->status === ConAppointment::ACCEPTED && ! $record->date->isFuture())
                    ->action(fn (ConAppointment $record) => self::move($record, [ConAppointment::ACCEPTED], ConAppointment::COMPLETED)),
                Action::make('cancel')->color('danger')->icon(Heroicon::OutlinedXMark)->requiresConfirmation()->modalDescription('The time becomes free again. Money paid in the app goes back to the customer.')
                    ->visible(fn (ConAppointment $record) => in_array($record->status, [ConAppointment::NEW, ConAppointment::ACCEPTED], true))
                    ->action(fn (ConAppointment $record) => self::move($record, [ConAppointment::NEW, ConAppointment::ACCEPTED], ConAppointment::REJECTED)),
            ]);
    }

    private static function move(ConAppointment $record, array $from, int $to): void
    {
        try {
            app(AppointmentDesk::class)->move($record, $from, $to);
            Notification::make()->title('Appointment updated')->success()->send();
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
        return ['index' => Pages\ManageConAppointments::route('/')];
    }
}
