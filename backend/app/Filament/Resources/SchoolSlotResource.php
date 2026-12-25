<?php

namespace App\Filament\Resources;

use App\Filament\Resources\SchoolSlotResource\Pages;
use App\Filament\Support\SchoolFields;
use App\Models\SchoolClassSubject;
use App\Models\SchoolSlot;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TimePicker;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use UnitEnum;

class SchoolSlotResource extends Resource
{
    protected static ?string $model = SchoolSlot::class;

    protected static ?string $modelLabel = 'lesson time';

    protected static ?string $pluralModelLabel = 'Timetable';

    protected static ?string $navigationLabel = 'Timetable';

    protected static string|UnitEnum|null $navigationGroup = 'School';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedTableCells;

    protected static ?int $navigationSort = 6;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            SchoolFields::schoolClass()->afterStateUpdated(fn (callable $set) => $set('class_subject_id', null)),
            Select::make('class_subject_id')->label('Subject')->required()->options(fn (Get $get) => SchoolClassSubject::with('subject')->where('class_id', $get('class_id'))->get()->pluck('subject.name', 'id')),
            Select::make('day')->options(SchoolSlot::DAYS)->required(),
            TimePicker::make('start_time')->seconds(false)->required(),
            TimePicker::make('end_time')->seconds(false)->required()->after('start_time'),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort(fn ($query) => $query->orderBy('class_id')->orderBy('day')->orderBy('start_time'))
            ->columns([
                TextColumn::make('schoolClass.title')->label('Class'),
                TextColumn::make('day')->formatStateUsing(fn (int $state) => SchoolSlot::DAYS[$state] ?? '')->sortable(),
                TextColumn::make('start_time')->time('H:i')->sortable(),
                TextColumn::make('end_time')->time('H:i'),
                TextColumn::make('classSubject.subject.name')->label('Subject'),
                TextColumn::make('classSubject.teacher.name')->label('Teacher'),
            ])
            ->filters([SchoolFields::classFilter(), SelectFilter::make('day')->options(SchoolSlot::DAYS)])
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
        return ['index' => Pages\ManageSchoolSlots::route('/')];
    }
}
