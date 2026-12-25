<?php

namespace App\Filament\Resources;

use App\Filament\Resources\SchoolAttemptResource\Pages;
use App\Models\SchoolAttempt;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

class SchoolAttemptResource extends Resource
{
    protected static ?string $model = SchoolAttempt::class;

    protected static ?string $modelLabel = 'result';

    protected static ?string $pluralModelLabel = 'Online exam results';

    protected static ?string $navigationLabel = 'Online exam results';

    protected static string|UnitEnum|null $navigationGroup = 'School';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedChartBar;

    protected static ?int $navigationSort = 14;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('onlineExam.title')->label('Exam')->searchable(),
                TextColumn::make('student.name')->label('Student')->searchable(['first_name', 'last_name']),
                TextColumn::make('started_at')->label('Started')->dateTime('d M Y, H:i')->sortable(),
                TextColumn::make('submitted_at')->label('Handed in')->dateTime('d M Y, H:i')->placeholder('Not handed in'),
                TextColumn::make('marks')->formatStateUsing(fn (SchoolAttempt $record) => $record->submitted_at ? "{$record->marks} / {$record->total_marks}" : '-'),
            ])
            ->filters([])
            ->recordActions([
                DeleteAction::make()->label('Let them try again')->modalHeading('Delete this try?')->modalDescription('The answers are deleted. The student can take the exam again while it is open.'),
            ]);
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageSchoolAttempts::route('/')];
    }
}
