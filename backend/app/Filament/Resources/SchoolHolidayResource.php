<?php

namespace App\Filament\Resources;

use App\Filament\Resources\SchoolHolidayResource\Pages;
use App\Models\SchoolHoliday;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Textarea;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

class SchoolHolidayResource extends Resource
{
    protected static ?string $model = SchoolHoliday::class;

    protected static ?string $modelLabel = 'holiday';

    protected static ?string $pluralModelLabel = 'Holidays';

    protected static ?string $navigationLabel = 'Holidays';

    protected static string|UnitEnum|null $navigationGroup = 'School';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedSun;

    protected static ?int $navigationSort = 16;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            DatePicker::make('date')->required(),
            TextInput::make('title')->required()->maxLength(150),
            Textarea::make('description')->columnSpanFull(),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('date', 'desc')
            ->columns([
                TextColumn::make('date')->date()->sortable(),
                TextColumn::make('title')->searchable(),
                TextColumn::make('description')->limit(60),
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
        return ['index' => Pages\ManageSchoolHolidays::route('/')];
    }
}
