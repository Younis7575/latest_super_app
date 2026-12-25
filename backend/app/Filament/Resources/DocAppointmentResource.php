<?php

namespace App\Filament\Resources;

use App\Filament\Resources\DocAppointmentResource\Pages;
use App\Models\DocAppointment;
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

class DocAppointmentResource extends Resource
{
    protected static ?string $model = DocAppointment::class;

    protected static ?string $modelLabel = 'appointment';

    protected static ?string $pluralModelLabel = 'Appointments';

    protected static ?string $navigationLabel = 'Appointments';

    protected static string|UnitEnum|null $navigationGroup = 'Doctor';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedCalendarDays;

    protected static ?int $navigationSort = 2;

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
                TextColumn::make('doctor.user.name')->label('Doctor')->searchable(),
                TextColumn::make('date')->date('d M Y')->sortable(),
                TextColumn::make('start_min')->label('Time')->formatStateUsing(fn ($state) => AppointmentDesk::label($state))->placeholder('-'),
                TextColumn::make('payment_type')->label('Payment')->formatStateUsing(fn ($state) => $state === 'COD' ? 'At the visit' : 'Wallet'),
                TextColumn::make('fee')->numeric(2),
                IconColumn::make('is_paid')->label('Paid in the app')->boolean(),
                TextColumn::make('settled')->label('Money')->formatStateUsing(fn ($state) => ['paid_out' => 'Paid out', 'refunded' => 'Refunded'][$state] ?? $state)->placeholder('-'),
                TextColumn::make('status')->badge()->formatStateUsing(fn ($state) => DocAppointment::NAMES[$state] ?? $state)->color(fn ($state) => match ($state) {
                    DocAppointment::NEW => 'warning', DocAppointment::ACCEPTED => 'info', DocAppointment::COMPLETED => 'success', default => 'danger',
                }),
            ])
            ->description('Health notes and prescriptions are private and are not shown here.')
            ->filters([SelectFilter::make('status')->options(DocAppointment::NAMES)])
            ->recordActions([
                Action::make('accept')->icon(Heroicon::OutlinedCheck)->requiresConfirmation()
                    ->visible(fn (DocAppointment $record) => $record->status === DocAppointment::NEW && ($record->is_paid || $record->payment_type === 'COD'))
                    ->action(fn (DocAppointment $record) => self::move($record, [DocAppointment::NEW], DocAppointment::ACCEPTED)),
                Action::make('complete')->color('success')->icon(Heroicon::OutlinedCheckBadge)->requiresConfirmation()->modalDescription('Money paid in the app goes to the wallet of the doctor.')
                    ->visible(fn (DocAppointment $record) => $record->status === DocAppointment::ACCEPTED && ! $record->date->isFuture())
                    ->action(fn (DocAppointment $record) => self::move($record, [DocAppointment::ACCEPTED], DocAppointment::COMPLETED)),
                Action::make('cancel')->color('danger')->icon(Heroicon::OutlinedXMark)->requiresConfirmation()->modalDescription('The time becomes free again. Money paid in the app goes back to the customer.')
                    ->visible(fn (DocAppointment $record) => in_array($record->status, [DocAppointment::NEW, DocAppointment::ACCEPTED], true))
                    ->action(fn (DocAppointment $record) => self::move($record, [DocAppointment::NEW, DocAppointment::ACCEPTED], DocAppointment::CANCELLED)),
            ]);
    }

    private static function move(DocAppointment $record, array $from, int $to): void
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
        return ['index' => Pages\ManageDocAppointments::route('/')];
    }
}
