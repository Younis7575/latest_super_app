<?php

namespace App\Filament\Resources;

use App\Filament\Resources\SchoolYearResource\Pages;
use App\Models\SchoolExam;
use App\Models\SchoolYear;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

class SchoolYearResource extends Resource
{
    protected static ?string $model = SchoolYear::class;

    protected static ?string $modelLabel = 'school year';

    protected static ?string $pluralModelLabel = 'School years';

    protected static ?string $navigationLabel = 'School years';

    protected static string|UnitEnum|null $navigationGroup = 'School';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedCalendar;

    protected static ?int $navigationSort = 18;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('name')->placeholder('2026 - 2027')->required()->maxLength(50),
            Toggle::make('is_current')->label('This is the current year')->inline(false),
            DatePicker::make('start_date')->required(),
            DatePicker::make('end_date')->required()->after('start_date'),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('start_date', 'desc')
            ->columns([
                TextColumn::make('name'),
                TextColumn::make('start_date')->date(),
                TextColumn::make('end_date')->date(),
                IconColumn::make('is_current')->label('Current')->boolean(),
            ])
            ->filters([])
            ->recordActions([
                EditAction::make(),
                DeleteAction::make()->visible(fn (SchoolYear $record) => ! SchoolExam::where('year_id', $record->id)->exists()),
            ]);
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageSchoolYears::route('/')];
    }
}
