<?php

namespace App\Filament\Resources;

use App\Filament\Resources\FitnessExerciseResource\Pages;
use App\Models\FitnessExercise;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Repeater;
use Filament\Forms\Components\RichEditor;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\ImageColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Columns\ToggleColumn;
use Filament\Tables\Table;
use UnitEnum;

class FitnessExerciseResource extends Resource
{
    protected static ?string $model = FitnessExercise::class;

    protected static ?string $modelLabel = 'exercise';

    protected static ?string $pluralModelLabel = 'Exercises';

    protected static ?string $navigationLabel = 'Exercises';

    protected static string|UnitEnum|null $navigationGroup = 'Fitness';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedBolt;

    protected static ?int $navigationSort = 2;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('title')->required()->maxLength(255),
            Select::make('bodyParts')->label('Body parts')->multiple()->preload()->relationship('bodyParts', 'title', fn ($query) => $query->where('kind', 'body_part')),
            Select::make('equipment_id')->label('Equipment')->relationship('equipment', 'title', fn ($query) => $query->where('kind', 'equipment'))->preload(),
            Select::make('level_id')->label('Level')->relationship('level', 'title', fn ($query) => $query->where('kind', 'level'))->preload(),
            FileUpload::make('image')->label('Picture')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('fitness'),
            TextInput::make('video_url')->label('Video link')->url()->maxLength(1000)->helperText('A YouTube link or a direct link to an mp4 file.'),
            Select::make('type')->label('Counted in')->options(['sets' => 'Sets', 'duration' => 'One long timer'])->default('sets')->required()->live(),
            TextInput::make('duration')->label('Time (hours:minutes:seconds)')->placeholder('00:01:00')->regex('/^\d{2}:[0-5]\d:[0-5]\d$/')->required()->visible(fn ($get) => $get('type') === 'duration'),
            Select::make('based')->label('Each set shows')->options(['reps' => 'Repetitions', 'time' => 'Seconds'])->default('reps')->required()->visible(fn ($get) => $get('type') === 'sets'),
            Repeater::make('sets')->visible(fn ($get) => $get('type') === 'sets')->minItems(1)->defaultItems(1)->addActionLabel('Add a set')->columns(4)->columnSpanFull()->schema([
                TextInput::make('reps')->integer()->minValue(1)->default(10)->required(),
                TextInput::make('time')->label('Seconds')->integer()->minValue(1)->default(30)->required()->helperText('The timer runs this long.'),
                TextInput::make('rest')->label('Rest, seconds')->integer()->minValue(0)->default(15)->required(),
                TextInput::make('weight')->label('Weight, kg')->numeric()->minValue(0),
            ]),
            RichEditor::make('instruction')->label('How to do it')->toolbarButtons(['bold', 'italic', 'bulletList', 'orderedList', 'link']),
            RichEditor::make('tips')->label('Tips')->toolbarButtons(['bold', 'italic', 'bulletList', 'orderedList', 'link']),
            Toggle::make('is_premium')->label('Show the "Pro" badge')->helperText('Only a badge: the app opens it for everyone.'),
            Toggle::make('is_active')->label('Active')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                ImageColumn::make('image')->label('')->disk('public')->square()->imageSize(40),
                TextColumn::make('title')->searchable()->sortable(),
                TextColumn::make('bodyParts.title')->label('Body parts')->badge()->color('gray'),
                TextColumn::make('equipment.title')->label('Equipment'),
                TextColumn::make('level.title')->label('Level'),
                ToggleColumn::make('is_active')->label('Active'),
            ])
            ->filters([])
            ->recordActions([EditAction::make(), DeleteAction::make()]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageFitnessExercises::route('/')];
    }
}
