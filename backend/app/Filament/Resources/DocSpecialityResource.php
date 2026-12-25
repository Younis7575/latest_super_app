<?php

namespace App\Filament\Resources;

use App\Filament\Resources\DocSpecialityResource\Pages;
use App\Models\DocSpeciality;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\TextInput;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\ImageColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

class DocSpecialityResource extends Resource
{
    protected static ?string $model = DocSpeciality::class;

    protected static ?string $modelLabel = 'speciality';

    protected static ?string $pluralModelLabel = 'Specialities';

    protected static ?string $navigationLabel = 'Specialities';

    protected static string|UnitEnum|null $navigationGroup = 'Doctor';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedHeart;

    protected static ?int $navigationSort = 0;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('name')->required()->maxLength(255)->unique(ignoreRecord: true),
            FileUpload::make('icon')->label('Icon')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('doctor-speciality'),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                ImageColumn::make('icon')->label('')->disk('public')->imageSize(40),
                TextColumn::make('name')->searchable()->sortable(),
                TextColumn::make('doctors_count')->label('Doctors')->counts('doctors'),
            ])
            ->recordActions([
                EditAction::make(),
                DeleteAction::make()->visible(fn (DocSpeciality $record) => ! $record->doctors()->exists()),
            ]);
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageDocSpecialities::route('/')];
    }
}
