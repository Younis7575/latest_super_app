<?php

namespace App\Filament\Resources;

use App\Filament\Resources\FitnessNoticeResource\Pages;
use App\Models\FitnessNotice;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\ImageColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

class FitnessNoticeResource extends Resource
{
    protected static ?string $model = FitnessNotice::class;

    protected static ?string $modelLabel = 'message';

    protected static ?string $pluralModelLabel = 'Messages to everyone';

    protected static ?string $navigationLabel = 'Messages to everyone';

    protected static string|UnitEnum|null $navigationGroup = 'Fitness';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedBell;

    protected static ?int $navigationSort = 6;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('subject')->label('Title')->required()->maxLength(255),
            Textarea::make('message')->rows(3)->required()->maxLength(1000)->columnSpanFull(),
            FileUpload::make('image')->label('Picture')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('fitness'),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                ImageColumn::make('image')->label('')->disk('public')->square()->imageSize(40),
                TextColumn::make('subject')->label('Title')->searchable(),
                TextColumn::make('message')->limit(60),
                TextColumn::make('created_at')->label('Sent')->since(),
            ])
            ->filters([])
            ->recordActions([EditAction::make(), DeleteAction::make()]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageFitnessNotices::route('/')];
    }
}
