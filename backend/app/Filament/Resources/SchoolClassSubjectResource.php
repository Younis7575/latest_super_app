<?php

namespace App\Filament\Resources;

use App\Filament\Resources\SchoolClassSubjectResource\Pages;
use App\Filament\Support\SchoolFields;
use App\Models\SchoolClassSubject;
use App\Models\SchoolElectiveGroup;
use App\Models\SchoolTeacher;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\Select;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

class SchoolClassSubjectResource extends Resource
{
    protected static ?string $model = SchoolClassSubject::class;

    protected static ?string $modelLabel = 'subject of a class';

    protected static ?string $pluralModelLabel = 'Subjects of a class';

    protected static ?string $navigationLabel = 'Subjects of a class';

    protected static string|UnitEnum|null $navigationGroup = 'School';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedSquares2x2;

    protected static ?int $navigationSort = 5;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            SchoolFields::schoolClass(),
            Select::make('subject_id')->label('Subject')->relationship('subject', 'name')->searchable()->preload()->required()
                ->unique(ignoreRecord: true, modifyRuleUsing: fn ($rule, Get $get) => $rule->where('class_id', $get('class_id')))->validationMessages(['unique' => 'This class has the subject already']),
            Select::make('teacher_id')->label('Teacher')->relationship('teacher', 'first_name')->getOptionLabelFromRecordUsing(fn (SchoolTeacher $record) => $record->name)->searchable(['first_name', 'last_name'])->preload(),
            Select::make('elective_group_id')->label('Elective group')->options(fn (Get $get) => SchoolElectiveGroup::where('class_id', $get('class_id'))->pluck('name', 'id'))->helperText('Leave empty when everybody in the class has this subject'),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('class_id')
            ->columns([
                TextColumn::make('schoolClass.title')->label('Class'),
                TextColumn::make('subject.name')->label('Subject'),
                TextColumn::make('teacher.name')->label('Teacher'),
                TextColumn::make('electiveGroup.name')->label('Elective group')->placeholder('For everybody'),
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
        return ['index' => Pages\ManageSchoolClassSubjects::route('/')];
    }
}
