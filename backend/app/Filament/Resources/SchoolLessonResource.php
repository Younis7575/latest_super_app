<?php

namespace App\Filament\Resources;

use App\Filament\Resources\SchoolLessonResource\Pages;
use App\Filament\Support\SchoolFields;
use App\Models\SchoolLesson;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\Repeater;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Textarea;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

class SchoolLessonResource extends Resource
{
    protected static ?string $model = SchoolLesson::class;

    protected static ?string $modelLabel = 'chapter';

    protected static ?string $pluralModelLabel = 'Chapters and topics';

    protected static ?string $navigationLabel = 'Chapters and topics';

    protected static string|UnitEnum|null $navigationGroup = 'School';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedBookmarkSquare;

    protected static ?int $navigationSort = 7;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            SchoolFields::schoolClass(),
            SchoolFields::subject(),
            TextInput::make('name')->required()->maxLength(150),
            TextInput::make('sort')->label('Order')->integer()->minValue(0)->default(0)->required(),
            Textarea::make('description')->columnSpanFull(),
            SchoolFields::files('Study material of the chapter'),
            Repeater::make('topics')->relationship()->defaultItems(0)->orderColumn('sort')->columnSpanFull()->collapsible()->itemLabel(fn (array $state) => $state['name'] ?? null)->schema([
                TextInput::make('name')->required()->maxLength(150),
                Textarea::make('description'),
                SchoolFields::files('Study material of the topic'),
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
                TextColumn::make('name')->searchable(),
                TextColumn::make('topics_count')->label('Topics')->counts('topics'),
                TextColumn::make('files_count')->label('Files')->counts('files'),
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
        return ['index' => Pages\ManageSchoolLessons::route('/')];
    }
}
