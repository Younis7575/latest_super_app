<?php

namespace App\Filament\Resources;

use App\Filament\Resources\BettingMatchResource\Pages;
use App\Models\BettingMatch;
use App\Models\BettingQuestion;
use App\Services\BettingService;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\DateTimePicker;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Columns\ToggleColumn;
use Filament\Tables\Table;
use UnitEnum;

class BettingMatchResource extends Resource
{
    protected static ?string $model = BettingMatch::class;

    protected static ?string $modelLabel = 'match';

    protected static ?string $pluralModelLabel = 'Matches';

    protected static ?string $navigationLabel = 'Matches';

    protected static string|UnitEnum|null $navigationGroup = 'Betting';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedTrophy;

    protected static ?int $navigationSort = 0;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            Select::make('betting_league_id')->label('League')->relationship('league', 'name')->searchable()->preload()->required()->columnSpanFull(),
            TextInput::make('team_1')->label('Team 1')->required()->maxLength(80),
            TextInput::make('team_2')->label('Team 2')->required()->maxLength(80),
            FileUpload::make('team_1_image')->label('Team 1 logo')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('betting'),
            FileUpload::make('team_2_image')->label('Team 2 logo')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('betting'),
            DateTimePicker::make('starts_at')->label('Starts')->seconds(false)->required()->helperText('Before this it is under Upcoming, after it under Live Now.'),
            DateTimePicker::make('ends_at')->label('Betting stops')->seconds(false)->required()->after('starts_at'),
            Toggle::make('is_active')->label('Active')->default(true)->helperText('The app shows a match when it also has an open question with options.'),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('starts_at', 'desc')
            ->columns([
                TextColumn::make('title')->label('Match')->searchable(['team_1', 'team_2']),
                TextColumn::make('league.name')->label('League'),
                TextColumn::make('starts_at')->label('Starts')->dateTime()->sortable(),
                TextColumn::make('ends_at')->label('Betting stops')->dateTime()->sortable(),
                TextColumn::make('questions_count')->label('Questions')->counts('questions'),
                TextColumn::make('bets_count')->label('Bets')->counts('bets'),
                ToggleColumn::make('is_active')->label('Active'),
            ])
            ->recordActions([
                EditAction::make(),
                Action::make('cancel')->label('Call off')->color('danger')->icon(Heroicon::OutlinedXMark)->requiresConfirmation()
                    ->modalDescription('Every question without a result is cancelled and its stakes go back to the customers. This cannot be undone.')
                    ->visible(fn (BettingMatch $record) => $record->questions()->whereIn('status', [BettingQuestion::OPEN, BettingQuestion::CLOSED])->exists())
                    ->action(function (BettingMatch $record) {
                        $count = app(BettingService::class)->cancelMatch($record);
                        Notification::make()->success()->title("Match called off. Questions cancelled: {$count}")->send();
                    }),
                DeleteAction::make()->visible(fn (BettingMatch $record) => ! $record->bets()->exists()),
            ]);
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageBettingMatches::route('/')];
    }
}
