<?php

namespace App\Filament\Resources;

use App\Filament\Resources\SchoolClassResource\Pages;
use App\Models\SchoolClass;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\Repeater;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\TimePicker;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Columns\ToggleColumn;
use Filament\Tables\Table;
use UnitEnum;

class SchoolClassResource extends Resource
{
    protected static ?string $model = SchoolClass::class;

    protected static ?string $modelLabel = 'class';

    protected static ?string $pluralModelLabel = 'Classes';

    protected static ?string $navigationLabel = 'Classes';

    protected static string|UnitEnum|null $navigationGroup = 'School';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedRectangleGroup;

    protected static ?int $navigationSort = 2;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('name')->placeholder('Class 8')->required()->maxLength(80),
            TextInput::make('section')->placeholder('A')->maxLength(20),
            TextInput::make('medium')->label('Language of teaching')->default('English')->required()->maxLength(50),
            TextInput::make('shift')->placeholder('Morning')->maxLength(50),
            TimePicker::make('shift_start')->seconds(false)->requiredWith('shift'),
            TimePicker::make('shift_end')->seconds(false)->requiredWith('shift'),
            Toggle::make('is_open')->label('Open for new students')->helperText('Somebody who opens the school app for the first time is put in this class. If no class is open, the app asks them to contact the school.')->columnSpanFull(),
            Repeater::make('electiveGroups')->label('Groups of elective subjects')->relationship()->defaultItems(0)->columns(2)->columnSpanFull()->helperText('Put subjects into a group under "Subjects of a class".')->schema([
                TextInput::make('name')->required()->maxLength(80),
                TextInput::make('selectable')->label('How many the student chooses')->integer()->minValue(1)->maxValue(20)->default(1)->required(),
            ]),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('name')
            ->columns([
                TextColumn::make('title')->label('Class'),
                TextColumn::make('medium'),
                TextColumn::make('shift'),
                TextColumn::make('students_count')->label('Students')->counts('students'),
                TextColumn::make('class_subjects_count')->label('Subjects')->counts('classSubjects'),
                ToggleColumn::make('is_open')->label('Open for new students'),
            ])
            ->filters([])
            ->recordActions([
                EditAction::make(),
                DeleteAction::make()->visible(fn (SchoolClass $record) => ! $record->students()->exists()),
            ]);
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageSchoolClasses::route('/')];
    }
}
