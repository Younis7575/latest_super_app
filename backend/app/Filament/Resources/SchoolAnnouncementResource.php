<?php

namespace App\Filament\Resources;

use App\Filament\Resources\SchoolAnnouncementResource\Pages;
use App\Filament\Support\SchoolFields;
use App\Models\SchoolAnnouncement;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Columns\ToggleColumn;
use Filament\Tables\Table;
use UnitEnum;

class SchoolAnnouncementResource extends Resource
{
    protected static ?string $model = SchoolAnnouncement::class;

    protected static ?string $modelLabel = 'announcement';

    protected static ?string $pluralModelLabel = 'Announcements';

    protected static ?string $navigationLabel = 'Announcements';

    protected static string|UnitEnum|null $navigationGroup = 'School';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedMegaphone;

    protected static ?int $navigationSort = 15;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            Select::make('class_id')->label('Class')->options(fn () => SchoolFields::classes())->placeholder('The whole school')->live()->afterStateUpdated(fn (callable $set) => $set('subject_id', null)),
            Select::make('subject_id')->label('Subject')->placeholder('Notice board')->options(fn (Get $get) => SchoolFields::subjectsOf((int) $get('class_id')))->helperText('With a subject it shows on the page of that subject, without one on the notice board'),
            TextInput::make('title')->required()->maxLength(150)->columnSpanFull(),
            Textarea::make('description')->columnSpanFull(),
            Toggle::make('is_active')->label('Show in the app')->default(true),
            SchoolFields::files(),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('title')->searchable(),
                TextColumn::make('schoolClass.title')->label('Class')->placeholder('The whole school'),
                TextColumn::make('subject.name')->label('Subject')->placeholder('Notice board'),
                TextColumn::make('created_at')->label('Posted')->since(),
                ToggleColumn::make('is_active')->label('Active'),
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
        return ['index' => Pages\ManageSchoolAnnouncements::route('/')];
    }
}
