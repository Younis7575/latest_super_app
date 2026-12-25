<?php

namespace App\Filament\Resources;

use App\Filament\Resources\SchoolAttendanceResource\Pages;
use App\Filament\Support\SchoolFields;
use App\Models\SchoolAttendance;
use App\Models\SchoolStudent;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Columns\ToggleColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use UnitEnum;

class SchoolAttendanceResource extends Resource
{
    protected static ?string $model = SchoolAttendance::class;

    protected static ?string $modelLabel = 'day';

    protected static ?string $pluralModelLabel = 'Attendance';

    protected static ?string $navigationLabel = 'Attendance';

    protected static string|UnitEnum|null $navigationGroup = 'School';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedCalendarDays;

    protected static ?int $navigationSort = 8;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            Select::make('student_id')->label('Student')->relationship('student', 'first_name')->getOptionLabelFromRecordUsing(fn (SchoolStudent $record) => $record->name)->disabled(),
            DatePicker::make('date')->disabled(),
            Toggle::make('is_present')->label('Present'),
            TextInput::make('remark')->maxLength(200),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('date', 'desc')
            ->columns([
                TextColumn::make('date')->date()->sortable(),
                TextColumn::make('student.name')->label('Student')->searchable(['first_name', 'last_name']),
                TextColumn::make('student.schoolClass.title')->label('Class'),
                ToggleColumn::make('is_present')->label('Present'),
                TextColumn::make('remark'),
            ])
            ->filters([SelectFilter::make('class')->options(fn () => SchoolFields::classes())->query(fn ($query, array $data) => $query->when($data['value'], fn ($q, $id) => $q->whereHas('student', fn ($s) => $s->where('class_id', $id))))])
            ->recordActions([
                EditAction::make(), DeleteAction::make(),
            ]);
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageSchoolAttendances::route('/')];
    }
}
