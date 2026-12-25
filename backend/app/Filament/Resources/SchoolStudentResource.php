<?php

namespace App\Filament\Resources;

use App\Filament\Resources\SchoolStudentResource\Pages;
use App\Filament\Support\SchoolFields;
use App\Models\SchoolClassSubject;
use App\Models\SchoolStudent;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Repeater;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Columns\ToggleColumn;
use Filament\Tables\Table;
use UnitEnum;

class SchoolStudentResource extends Resource
{
    protected static ?string $model = SchoolStudent::class;

    protected static ?string $modelLabel = 'student';

    protected static ?string $pluralModelLabel = 'Students';

    protected static ?string $navigationLabel = 'Students';

    protected static string|UnitEnum|null $navigationGroup = 'School';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedAcademicCap;

    protected static ?int $navigationSort = 1;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            Select::make('user_id')->label('Account in the app')->relationship('user', 'name')->getOptionLabelFromRecordUsing(fn ($record) => trim("{$record->name} ({$record->email})"))->searchable(['name', 'email', 'phone'])->required()->unique(ignoreRecord: true)->validationMessages(['unique' => 'This person is a student already']),
            SchoolFields::schoolClass(),
            TextInput::make('first_name')->required()->maxLength(100),
            TextInput::make('last_name')->maxLength(100),
            TextInput::make('admission_no')->label('Admission number')->maxLength(50)->unique(ignoreRecord: true),
            TextInput::make('roll_number')->integer()->minValue(0)->default(0)->required(),
            Select::make('electives')->label('Elective subjects')->multiple()->preload()->columnSpanFull()
                ->relationship('electives', 'id', fn ($query, Get $get) => $query->with(['subject', 'electiveGroup'])->where('school_class_subjects.class_id', $get('class_id'))->whereNotNull('elective_group_id'))
                ->getOptionLabelFromRecordUsing(fn (SchoolClassSubject $record) => "{$record->subject->name} ({$record->electiveGroup->name})")->helperText('Leave empty to let the student choose in the app'),
            FileUpload::make('image')->label('Photo')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('school'),
            DatePicker::make('dob')->label('Date of birth')->maxDate(now()),
            TextInput::make('mobile')->maxLength(30),
            DatePicker::make('admission_date'),
            Textarea::make('current_address')->maxLength(500),
            Textarea::make('permanent_address')->maxLength(500),
            TextInput::make('category')->maxLength(50),
            TextInput::make('caste')->maxLength(50),
            TextInput::make('religion')->maxLength(50),
            TextInput::make('blood_group')->maxLength(10),
            TextInput::make('height')->maxLength(20),
            TextInput::make('weight')->maxLength(20),
            Toggle::make('is_active')->label('May use the school app')->default(true),
            Repeater::make('guardians')->label('Parents and guardian')->relationship()->defaultItems(0)->maxItems(3)->columns(3)->columnSpanFull()->schema([
                Select::make('relation')->options(['mother' => 'Mother', 'father' => 'Father', 'guardian' => 'Guardian'])->required()->distinct(),
                TextInput::make('first_name')->required()->maxLength(100),
                TextInput::make('last_name')->maxLength(100),
                TextInput::make('occupation')->maxLength(100),
                TextInput::make('email')->email()->maxLength(150),
                TextInput::make('mobile')->maxLength(30),
                DatePicker::make('dob')->label('Date of birth')->maxDate(now()),
                TextInput::make('current_address')->maxLength(500),
                TextInput::make('permanent_address')->maxLength(500),
                FileUpload::make('image')->label('Photo')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('school'),
            ]),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('name')->searchable(['first_name', 'last_name']),
                TextColumn::make('user.email')->label('Account')->searchable(),
                TextColumn::make('schoolClass.title')->label('Class'),
                TextColumn::make('roll_number')->sortable(),
                TextColumn::make('admission_no')->searchable(),
                ToggleColumn::make('is_active')->label('Active'),
            ])
            ->filters([SchoolFields::classFilter()])
            ->recordActions([
                EditAction::make(), DeleteAction::make(),
            ]);
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageSchoolStudents::route('/')];
    }
}
