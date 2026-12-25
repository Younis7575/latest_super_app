<?php

namespace App\Filament\Resources;

use App\Filament\Resources\SchoolGradeResource\Pages;
use App\Models\SchoolGrade;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\TextInput;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

class SchoolGradeResource extends Resource
{
    protected static ?string $model = SchoolGrade::class;

    protected static ?string $modelLabel = 'grade';

    protected static ?string $pluralModelLabel = 'Grades';

    protected static ?string $navigationLabel = 'Grades';

    protected static string|UnitEnum|null $navigationGroup = 'School';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedStar;

    protected static ?int $navigationSort = 12;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('name')->placeholder('A+')->required()->maxLength(10),
            TextInput::make('from')->label('From percent')->integer()->minValue(0)->maxValue(100)->required()->unique(ignoreRecord: true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('from', 'desc')
            ->columns([
                TextColumn::make('name'),
                TextColumn::make('from')->suffix(' %'),
            ])
            ->filters([])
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
        return ['index' => Pages\ManageSchoolGrades::route('/')];
    }
}
