<?php

namespace App\Filament\Resources;

use App\Filament\Resources\ConLawyerResource\Pages;
use App\Models\ConLawyer;
use App\Models\ConSchedule;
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

class ConLawyerResource extends Resource
{
    protected static ?string $model = ConLawyer::class;

    protected static ?string $modelLabel = 'lawyer';

    protected static ?string $pluralModelLabel = 'Lawyers';

    protected static ?string $navigationLabel = 'Lawyers';

    protected static string|UnitEnum|null $navigationGroup = 'Consulting';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedUserCircle;

    protected static ?int $navigationSort = 1;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            Select::make('user_id')->label('Account')->relationship('user', 'name', fn ($query) => $query->where('type', 'lawyer')->whereNull('deleted_at'))->searchable(['name', 'email', 'phone'])->preload()->required()->unique(ignoreRecord: true)->disabledOn('edit')->helperText('A lawyer registers in the app. Approve the account under Users.'),
            Select::make('con_firm_id')->label('Law firm')->relationship('firm', 'name')->preload(),
            TextInput::make('first_name')->required()->maxLength(120),
            TextInput::make('last_name')->maxLength(120)->dehydrateStateUsing(fn ($state) => (string) $state),
            Select::make('categories')->relationship('categories', 'name')->multiple()->preload(),
            TextInput::make('address_line_1')->label('Address')->maxLength(255)->dehydrateStateUsing(fn ($state) => (string) $state),
            Textarea::make('description')->label('About')->rows(3)->columnSpanFull(),
            FileUpload::make('image')->label('Photo')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('lawyer-image'),
            Toggle::make('is_featured')->label('Featured'),
            Toggle::make('is_active')->label('Shown in the app')->default(true),
            Repeater::make('schedules')->label('Timetable and fees')->relationship()->columnSpanFull()->columns(3)->defaultItems(0)->maxItems(30)->reorderable(false)->schema([
                Select::make('type')->options(ConSchedule::TYPES)->required()->live(),
                TextInput::make('fee')->numeric()->minValue(0)->maxValue(100000)->default(0)->required(),
                Select::make('day')->options(['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'])->visible(fn ($get) => (int) $get('type') !== ConSchedule::CHAT)->required(),
                TextInput::make('start_time')->label('From')->visible(fn ($get) => (int) $get('type') !== ConSchedule::CHAT)->required()->placeholder('09:00')->regex('/^([01]\d|2[0-3]):[0-5]\d$/')->validationMessages(['regex' => 'Write the time like 09:30 or 17:00']),
                TextInput::make('end_time')->label('To')->visible(fn ($get) => (int) $get('type') !== ConSchedule::CHAT)->required()->placeholder('09:00')->regex('/^([01]\d|2[0-3]):[0-5]\d$/')->validationMessages(['regex' => 'Write the time like 09:30 or 17:00']),
                TextInput::make('duration')->label('Minutes per appointment')->visible(fn ($get) => (int) $get('type') !== ConSchedule::CHAT)->integer()->minValue(5)->maxValue(240)->default(30)->required(),
            ])->rule(fn (): Closure => function (string $attribute, $value, Closure $fail) {
                $rows = collect($value)->filter(fn ($p) => is_array($p));
                if ($rows->map(fn ($p) => ($p['type'] ?? '').'|'.((int) ($p['type'] ?? 0) === ConSchedule::CHAT ? '' : ($p['day'] ?? '')))->duplicates()->isNotEmpty()) {
                    $fail('Use one row for each kind of appointment and day.');
                }
                if ($rows->contains(fn ($p) => (int) ($p['type'] ?? 0) !== ConSchedule::CHAT && AppointmentDesk::clash([[AppointmentDesk::minutes($p['start_time'] ?? '') ?? 0, AppointmentDesk::minutes($p['end_time'] ?? '') ?? 0]]))) {
                    $fail('The end time must be after the start time.');
                }
            }),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                ImageColumn::make('image')->label('')->disk('public')->circular()->imageSize(40),
                TextColumn::make('user.name')->label('Lawyer')->searchable()->sortable(),
                TextColumn::make('firm.name')->label('Law firm')->placeholder('-'),
                TextColumn::make('categories.name')->badge(),
                IconColumn::make('user.is_active')->label('Account approved')->boolean(),
                ToggleColumn::make('is_featured')->label('Featured'),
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
        return ['index' => Pages\ManageConLawyers::route('/')];
    }
}
