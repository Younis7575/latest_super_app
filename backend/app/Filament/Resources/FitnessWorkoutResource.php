<?php

namespace App\Filament\Resources;

use App\Filament\Resources\FitnessWorkoutResource\Pages;
use App\Models\FitnessWorkout;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Repeater;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\Textarea;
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

class FitnessWorkoutResource extends Resource
{
    protected static ?string $model = FitnessWorkout::class;

    protected static ?string $modelLabel = 'workout';

    protected static ?string $pluralModelLabel = 'Workouts';

    protected static ?string $navigationLabel = 'Workouts';

    protected static string|UnitEnum|null $navigationGroup = 'Fitness';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedFire;

    protected static ?int $navigationSort = 1;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('title')->required()->maxLength(255),
            Select::make('level_id')->label('Level')->relationship('level', 'title', fn ($query) => $query->where('kind', 'level'))->required()->preload(),
            Select::make('workout_type_id')->label('Workout type')->relationship('workoutType', 'title', fn ($query) => $query->where('kind', 'workout_type'))->required()->preload(),
            FileUpload::make('image')->label('Picture')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('fitness'),
            Textarea::make('description')->rows(3)->columnSpanFull(),
            Toggle::make('is_premium')->label('Show the "Pro" badge')->helperText('Only a badge: the app opens it for everyone.'),
            Toggle::make('is_active')->label('Active')->default(true),
            Repeater::make('days')->relationship()->orderColumn('sequence')->collapsed()->defaultItems(0)->addActionLabel('Add a day')->columnSpanFull()->schema([
                Toggle::make('is_rest')->label('Rest day'),
                Repeater::make('exercises')->relationship()->orderColumn('sequence')->defaultItems(0)->addActionLabel('Add an exercise')->simple(
                    Select::make('fitness_exercise_id')->label('Exercise')->relationship('exercise', 'title')->searchable()->preload()->required(),
                ),
            ]),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                ImageColumn::make('image')->label('')->disk('public')->square()->imageSize(40),
                TextColumn::make('title')->searchable()->sortable(),
                TextColumn::make('level.title')->label('Level'),
                TextColumn::make('workoutType.title')->label('Type'),
                TextColumn::make('days_count')->counts('days')->label('Days'),
                ToggleColumn::make('is_active')->label('Active'),
            ])
            ->filters([])
            ->recordActions([EditAction::make(), DeleteAction::make()]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageFitnessWorkouts::route('/')];
    }
}
