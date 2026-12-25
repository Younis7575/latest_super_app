<?php

namespace App\Filament\Resources;

use App\Filament\Resources\SchoolOnlineExamResource\Pages;
use App\Filament\Support\SchoolFields;
use App\Models\SchoolOnlineExam;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\DateTimePicker;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Repeater;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Columns\ToggleColumn;
use Filament\Tables\Table;
use UnitEnum;

class SchoolOnlineExamResource extends Resource
{
    protected static ?string $model = SchoolOnlineExam::class;

    protected static ?string $modelLabel = 'online exam';

    protected static ?string $pluralModelLabel = 'Online exams';

    protected static ?string $navigationLabel = 'Online exams';

    protected static string|UnitEnum|null $navigationGroup = 'School';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedComputerDesktop;

    protected static ?int $navigationSort = 13;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            SchoolFields::schoolClass(),
            SchoolFields::subject(),
            TextInput::make('title')->required()->maxLength(150),
            TextInput::make('exam_key')->label('Exam key')->integer()->minValue(1)->maxValue(999999999)->default(fn () => random_int(100000, 999999))->required()->helperText('Tell it to the class; nobody can start without it'),
            DateTimePicker::make('start_at')->label('Can be started from')->seconds(false)->required(),
            DateTimePicker::make('end_at')->label('Until')->seconds(false)->required()->after('start_at')->helperText('Results show after this time'),
            TextInput::make('duration')->label('Minutes')->integer()->minValue(1)->maxValue(600)->default(30)->required(),
            Toggle::make('is_active')->label('Active')->default(true)->inline(false),
            Repeater::make('questions')->relationship()->orderColumn('sort')->minItems(1)->columns(3)->columnSpanFull()->collapsible()->itemLabel(fn (array $state) => $state['question'] ?? null)
                // Once somebody has started, the questions stay as they are.
                ->disabled(fn (?SchoolOnlineExam $record) => (bool) $record?->attempts()->exists())
                ->schema([
                    Textarea::make('question')->required()->columnSpan(2),
                    TextInput::make('marks')->integer()->minValue(1)->maxValue(1000)->default(1)->required(),
                    TextInput::make('note')->maxLength(200)->columnSpan(2),
                    Toggle::make('is_math')->label('Formula (LaTeX)')->inline(false),
                    FileUpload::make('image')->label('Picture')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('school')->columnSpanFull(),
                    Repeater::make('options')->label('Answers')->relationship()->minItems(2)->defaultItems(4)->columns(2)->columnSpanFull()
                        ->rule(fn () => fn (string $attribute, $value, \Closure $fail) => collect($value)->contains('is_correct', true) || $fail('Please mark at least one right answer.'))
                        ->schema([
                            TextInput::make('text')->label('Answer')->required()->maxLength(500),
                            Toggle::make('is_correct')->label('Right')->inline(false),
                        ]),
                ]),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('schoolClass.title')->label('Class'),
                TextColumn::make('subject.name')->label('Subject'),
                TextColumn::make('title')->searchable(),
                TextColumn::make('exam_key')->label('Key'),
                TextColumn::make('start_at')->label('From')->dateTime('d M Y, H:i')->sortable(),
                TextColumn::make('end_at')->label('Until')->dateTime('d M Y, H:i'),
                TextColumn::make('questions_count')->label('Questions')->counts('questions'),
                TextColumn::make('attempts_count')->label('Started')->counts('attempts'),
                ToggleColumn::make('is_active')->label('Active'),
            ])
            ->filters([SchoolFields::classFilter()])
            ->recordActions([
                EditAction::make(),
                DeleteAction::make()->modalDescription('The results of this exam are deleted too.'),
            ]);
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageSchoolOnlineExams::route('/')];
    }
}
