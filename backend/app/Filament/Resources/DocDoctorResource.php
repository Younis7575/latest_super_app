<?php

namespace App\Filament\Resources;

use App\Filament\Resources\DocDoctorResource\Pages;
use App\Models\DocDoctor;
use App\Services\AppointmentDesk;
use BackedEnum;
use Closure;
use Filament\Actions\EditAction;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Repeater;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\ImageColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Columns\ToggleColumn;
use Filament\Tables\Table;
use UnitEnum;

class DocDoctorResource extends Resource
{
    protected static ?string $model = DocDoctor::class;

    protected static ?string $modelLabel = 'doctor';

    protected static ?string $pluralModelLabel = 'Doctors';

    protected static ?string $navigationLabel = 'Doctors';

    protected static string|UnitEnum|null $navigationGroup = 'Doctor';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedUserCircle;

    protected static ?int $navigationSort = 1;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            Select::make('user_id')->label('Account')->relationship('user', 'name', fn ($query) => $query->where('type', 'doctor')->whereNull('deleted_at'))->searchable(['name', 'email', 'phone'])->preload()->required()->unique(ignoreRecord: true)->disabledOn('edit')->helperText('A doctor registers in the app. Approve the account under Users.'),
            Select::make('doc_speciality_id')->label('Speciality')->relationship('speciality', 'name')->preload()->required(),
            TextInput::make('fee')->label('Fee per visit')->numeric()->minValue(0)->maxValue(100000)->default(0)->required(),
            TextInput::make('working_time')->maxLength(255)->default('')->dehydrateStateUsing(fn ($state) => (string) $state),
            TextInput::make('address')->maxLength(255)->default('')->dehydrateStateUsing(fn ($state) => (string) $state)->columnSpanFull(),
            TextInput::make('lat')->label('Latitude')->numeric()->minValue(-90)->maxValue(90)->default(0)->required(),
            TextInput::make('lon')->label('Longitude')->numeric()->minValue(-180)->maxValue(180)->default(0)->required(),
            Textarea::make('about')->rows(3)->columnSpanFull(),
            Textarea::make('services')->rows(2),
            Textarea::make('healthcare')->rows(2),
            FileUpload::make('image')->label('Photo')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('doctor'),
            Toggle::make('is_active')->label('Shown in the app')->default(true),
            Repeater::make('schedules')->label('Timetable')->relationship()->columnSpanFull()->columns(4)->defaultItems(0)->maxItems(40)->reorderable(false)->schema([
                Select::make('day')->options(['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'])->required(),
                TextInput::make('start_time')->label('From')->required()->placeholder('09:00')->regex('/^([01]\d|2[0-3]):[0-5]\d$/')->validationMessages(['regex' => 'Write the time like 09:30 or 17:00']),
                TextInput::make('end_time')->label('To')->required()->placeholder('09:00')->regex('/^([01]\d|2[0-3]):[0-5]\d$/')->validationMessages(['regex' => 'Write the time like 09:30 or 17:00']),
                TextInput::make('duration')->label('Minutes per visit')->integer()->minValue(5)->maxValue(240)->default(30)->required(),
            ])->rule(fn (): Closure => function (string $attribute, $value, Closure $fail) {
                $days = collect($value)->filter(fn ($p) => is_array($p))->groupBy('day')->map(fn ($d) => $d->map(fn ($p) => [AppointmentDesk::minutes($p['start_time'] ?? '') ?? 0, AppointmentDesk::minutes($p['end_time'] ?? '') ?? 0])->all());
                if ($days->contains(fn ($ranges) => AppointmentDesk::clash($ranges))) {
                    $fail('Two times on the same day overlap, or end before they start.');
                }
            }),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                ImageColumn::make('photo')->label('')->state(fn (DocDoctor $record) => $record->photo())->disk('public')->circular()->imageSize(40),
                TextColumn::make('user.name')->label('Doctor')->searchable()->sortable(),
                TextColumn::make('speciality.name')->label('Speciality'),
                TextColumn::make('fee')->numeric(2)->sortable(),
                TextColumn::make('address')->limit(30),
                IconColumn::make('user.is_active')->label('Account approved')->boolean(),
                ToggleColumn::make('is_active')->label('Shown'),
            ])
            ->recordActions([
                EditAction::make(),
            ]);
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageDocDoctors::route('/')];
    }
}
