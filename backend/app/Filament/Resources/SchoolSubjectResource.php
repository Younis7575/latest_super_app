<?php

namespace App\Filament\Resources;

use App\Filament\Resources\SchoolSubjectResource\Pages;
use App\Models\SchoolSubject;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\ColorPicker;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\ColorColumn;
use Filament\Tables\Columns\ImageColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

class SchoolSubjectResource extends Resource
{
    protected static ?string $model = SchoolSubject::class;

    protected static ?string $modelLabel = 'subject';

    protected static ?string $pluralModelLabel = 'Subjects';

    protected static ?string $navigationLabel = 'Subjects';

    protected static string|UnitEnum|null $navigationGroup = 'School';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedBookOpen;

    protected static ?int $navigationSort = 3;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('name')->required()->maxLength(80),
            TextInput::make('code')->maxLength(20),
            Select::make('type')->options(['Theory' => 'Theory', 'Practical' => 'Practical'])->default('Theory')->required(),
            ColorPicker::make('color')->hex()->regex('/^#[0-9a-fA-F]{6}$/')->default('#3f7cc4')->required(),
            FileUpload::make('image')->label('Picture')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('school')->helperText('A white picture on a clear background looks best'),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('name')
            ->columns([
                ImageColumn::make('image')->disk('public'),
                ColorColumn::make('color'),
                TextColumn::make('name')->searchable(),
                TextColumn::make('code'),
                TextColumn::make('type')->badge(),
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
        return ['index' => Pages\ManageSchoolSubjects::route('/')];
    }
}
