<?php

namespace App\Filament\Resources;

use App\Filament\Resources\SchoolExamResource\Pages;
use App\Filament\Support\SchoolFields;
use App\Models\SchoolExam;
use App\Models\SchoolExamMark;
use App\Models\SchoolStudent;
use App\Models\SchoolYear;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\Repeater;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TimePicker;
use Filament\Forms\Components\Toggle;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Columns\ToggleColumn;
use Filament\Tables\Table;
use UnitEnum;

class SchoolExamResource extends Resource
{
    protected static ?string $model = SchoolExam::class;

    protected static ?string $modelLabel = 'exam';

    protected static ?string $pluralModelLabel = 'Exams and marks';

    protected static ?string $navigationLabel = 'Exams and marks';

    protected static string|UnitEnum|null $navigationGroup = 'School';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedDocumentCheck;

    protected static ?int $navigationSort = 11;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            SchoolFields::schoolClass(),
            Select::make('year_id')->label('School year')->relationship('year', 'name')->default(fn () => SchoolYear::current()?->id)->required(),
            TextInput::make('name')->required()->maxLength(150),
            Toggle::make('is_published')->label('Show the marks to the students')->inline(false),
            Textarea::make('description')->columnSpanFull(),
            Repeater::make('papers')->label('Timetable of the exam')->relationship()->minItems(1)->columns(3)->columnSpanFull()
                // Taking a paper away would take its marks away too.
                ->deletable(fn (?SchoolExam $record) => ! $record?->papers()->whereHas('marks')->exists())
                ->schema([
                    Select::make('subject_id')->label('Subject')->required()->distinct()->options(fn (Get $get) => SchoolFields::subjectsOf((int) $get('../../class_id'))),
                    DatePicker::make('date')->required(),
                    TimePicker::make('start_time')->seconds(false)->required(),
                    TimePicker::make('end_time')->seconds(false)->required()->after('start_time'),
                    TextInput::make('total_marks')->integer()->minValue(1)->maxValue(100000)->default(100)->required(),
                    TextInput::make('passing_marks')->integer()->minValue(0)->lte('total_marks')->default(40)->required(),
                ]),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('schoolClass.title')->label('Class'),
                TextColumn::make('name')->searchable(),
                TextColumn::make('papers_min_date')->label('From')->min('papers', 'date')->date(),
                TextColumn::make('papers_max_date')->label('To')->max('papers', 'date')->date(),
                ToggleColumn::make('is_published')->label('Marks visible'),
            ])
            ->filters([SchoolFields::classFilter()])
            ->recordActions([
                Action::make('marks')->label('Enter marks')->icon(Heroicon::OutlinedPencilSquare)->color('success')
                    ->schema(fn (SchoolExam $record) => [
                        Select::make('paper')->label('Subject')->required()->live()->options($record->papers()->with('subject')->get()->pluck('subject.name', 'id'))
                            ->afterStateUpdated(fn ($state, callable $set) => $set('marks', SchoolExamMark::where('paper_id', $state)->pluck('marks', 'student_id')->all())),
                        Section::make('Marks')->description('Leave a field empty when there is no mark.')->visible(fn (Get $get) => filled($get('paper')))->columns(2)
                            ->schema(fn (Get $get) => self::markFields($record, (int) $get('paper'))),
                    ])
                    ->action(function (SchoolExam $record, array $data) {
                        $paper = $record->papers()->findOrFail($data['paper']);
                        foreach ($data['marks'] ?? [] as $student => $marks) {
                            blank($marks) ? $paper->marks()->where('student_id', $student)->delete() : $paper->marks()->updateOrCreate(['student_id' => $student], ['marks' => $marks]);
                        }
                        Notification::make()->title('Marks saved')->success()->send();
                    }),
                EditAction::make(),
                DeleteAction::make()->modalDescription('The marks of this exam are deleted too.'),
            ]);
    }

    private static function markFields(SchoolExam $exam, int $paper): array
    {
        $p = $exam->papers()->find($paper);

        return $p ? SchoolStudent::where('class_id', $exam->class_id)->orderBy('roll_number')->get()->filter(fn ($s) => in_array($p->subject_id, $s->subjectIds()))
            ->map(fn (SchoolStudent $s) => TextInput::make("marks.{$s->id}")->label("{$s->roll_number}. {$s->name}")->integer()->minValue(0)->maxValue($p->total_marks))->values()->all() : [];
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageSchoolExams::route('/')];
    }
}
