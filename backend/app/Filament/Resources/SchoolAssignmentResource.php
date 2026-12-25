<?php

namespace App\Filament\Resources;

use App\Filament\Resources\SchoolAssignmentResource\Pages;
use App\Filament\Support\SchoolFields;
use App\Models\SchoolAssignment;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\DateTimePicker;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

class SchoolAssignmentResource extends Resource
{
    protected static ?string $model = SchoolAssignment::class;

    protected static ?string $modelLabel = 'assignment';

    protected static ?string $pluralModelLabel = 'Assignments';

    protected static ?string $navigationLabel = 'Assignments';

    protected static string|UnitEnum|null $navigationGroup = 'School';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedClipboardDocumentList;

    protected static ?int $navigationSort = 9;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            SchoolFields::schoolClass(),
            SchoolFields::subject(),
            TextInput::make('name')->required()->maxLength(150),
            DateTimePicker::make('due_at')->label('Hand in until')->seconds(false)->required(),
            TextInput::make('points')->integer()->minValue(0)->maxValue(100000)->default(10)->required(),
            Toggle::make('resubmission')->label('Rejected work may be handed in again')->live()->inline(false),
            TextInput::make('extra_days')->label('Extra days for that')->integer()->minValue(0)->maxValue(365)->default(0)->required()->visible(fn (Get $get) => (bool) $get('resubmission')),
            Textarea::make('instructions')->columnSpanFull(),
            SchoolFields::files('Material for the assignment'),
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
                TextColumn::make('due_at')->label('Until')->dateTime('d M Y, H:i')->sortable(),
                TextColumn::make('points'),
                TextColumn::make('submissions_count')->label('Handed in')->counts('submissions'),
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
        return ['index' => Pages\ManageSchoolAssignments::route('/')];
    }
}
