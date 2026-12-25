<?php

namespace App\Filament\Resources;

use App\Filament\Resources\SchoolTeacherResource\Pages;
use App\Models\SchoolTeacher;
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

class SchoolTeacherResource extends Resource
{
    protected static ?string $model = SchoolTeacher::class;

    protected static ?string $modelLabel = 'teacher';

    protected static ?string $pluralModelLabel = 'Teachers';

    protected static ?string $navigationLabel = 'Teachers';

    protected static string|UnitEnum|null $navigationGroup = 'School';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedUserCircle;

    protected static ?int $navigationSort = 4;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('first_name')->required()->maxLength(100),
            TextInput::make('last_name')->maxLength(100),
            TextInput::make('email')->email()->maxLength(150),
            TextInput::make('mobile')->maxLength(30),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('first_name')
            ->columns([
                TextColumn::make('name')->searchable(['first_name', 'last_name']),
                TextColumn::make('email'),
                TextColumn::make('mobile'),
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
        return ['index' => Pages\ManageSchoolTeachers::route('/')];
    }
}
