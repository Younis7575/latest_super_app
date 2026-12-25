<?php

namespace App\Filament\Resources;

use App\Filament\Resources\BettingQuestionResource\Pages;
use App\Models\BettingMatch;
use App\Models\BettingQuestion;
use App\Services\BettingService;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\Repeater;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use UnitEnum;

class BettingQuestionResource extends Resource
{
    protected static ?string $model = BettingQuestion::class;

    protected static ?string $modelLabel = 'question';

    protected static ?string $pluralModelLabel = 'Questions and results';

    protected static ?string $navigationLabel = 'Questions and results';

    protected static string|UnitEnum|null $navigationGroup = 'Betting';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedQuestionMarkCircle;

    protected static ?int $navigationSort = 1;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            Select::make('betting_match_id')->label('Match')->relationship('match', 'team_1')->getOptionLabelFromRecordUsing(fn (BettingMatch $record) => $record->title)
                ->searchable(['team_1', 'team_2'])->preload()->required()->disabled(fn (?BettingQuestion $record) => (bool) $record?->bets()->exists()),
            TextInput::make('question')->placeholder('Who will win?')->required()->maxLength(200),
            Repeater::make('options')->relationship()->minItems(2)->defaultItems(2)->columns(5)->columnSpanFull()
                // An option with bets has to stay.
                ->deletable(fn (?BettingQuestion $record) => ! $record?->bets()->exists())
                ->schema([
                    TextInput::make('name')->required()->maxLength(80),
                    TextInput::make('ratio')->label('Odds')->numeric()->step(0.01)->minValue(1.01)->maxValue(1000)->default(2)->required()->helperText('2.00 pays back twice the stake'),
                    TextInput::make('min_stake')->label('Lowest stake')->numeric()->step(0.01)->minValue(0.01)->maxValue(1000000)->default(1)->required(),
                    TextInput::make('max_stake')->label('Highest per customer')->numeric()->step(0.01)->gte('min_stake')->maxValue(1000000)->default(500)->required(),
                    Toggle::make('is_active')->label('Active')->default(true)->inline(false),
                ]),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('match.title')->label('Match')->searchable(query: fn ($query, string $search) => $query->whereHas('match', fn ($m) => $m->where('team_1', 'like', "%{$search}%")->orWhere('team_2', 'like', "%{$search}%"))),
                TextColumn::make('question')->searchable(),
                TextColumn::make('status')->badge()->color(fn ($state) => ['open' => 'success', 'closed' => 'warning', 'settled' => 'info'][$state] ?? 'danger'),
                TextColumn::make('winner.name')->label('Result'),
                TextColumn::make('bets_count')->label('Bets')->counts('bets'),
                TextColumn::make('bets_sum_stake')->label('Staked')->sum('bets', 'stake')->numeric(2)->default(0),
            ])
            ->filters([SelectFilter::make('status')->options(['open' => 'Open', 'closed' => 'Closed', 'settled' => 'Settled', 'cancelled' => 'Cancelled'])])
            ->recordActions([
                EditAction::make()->visible(fn (BettingQuestion $record) => ! $record->isFinal()),
                Action::make('close')->label('Stop betting')->color('warning')->icon(Heroicon::OutlinedLockClosed)->requiresConfirmation()
                    ->visible(fn (BettingQuestion $record) => $record->status === BettingQuestion::OPEN)
                    ->action(fn (BettingQuestion $record) => self::tell(app(BettingService::class)->setOpen($record, false), 'Betting stopped')),
                Action::make('reopen')->label('Allow betting')->color('gray')->icon(Heroicon::OutlinedLockOpen)->requiresConfirmation()
                    ->visible(fn (BettingQuestion $record) => $record->status === BettingQuestion::CLOSED)
                    ->action(fn (BettingQuestion $record) => self::tell(app(BettingService::class)->setOpen($record, true), 'Betting allowed')),
                Action::make('settle')->label('Enter result')->color('success')->icon(Heroicon::OutlinedCheck)
                    ->modalDescription('Winners are paid into their wallets right away. This cannot be undone.')
                    ->visible(fn (BettingQuestion $record) => ! $record->isFinal())
                    ->schema(fn (BettingQuestion $record) => [Select::make('option')->label('Winning option')->options($record->options()->pluck('name', 'id'))->required()])
                    ->action(fn (BettingQuestion $record, array $data) => self::tell(app(BettingService::class)->settle($record, (int) $data['option']), 'Result saved and winners paid')),
                Action::make('cancel')->label('Cancel and refund')->color('danger')->icon(Heroicon::OutlinedXMark)->requiresConfirmation()
                    ->modalDescription('Every stake goes back to the customer. This cannot be undone.')
                    ->visible(fn (BettingQuestion $record) => ! $record->isFinal())
                    ->action(fn (BettingQuestion $record) => self::tell(app(BettingService::class)->cancel($record), 'Cancelled and refunded')),
                DeleteAction::make()->visible(fn (BettingQuestion $record) => ! $record->bets()->exists()),
            ]);
    }

    private static function tell(bool $done, string $title): void
    {
        $note = Notification::make()->title($done ? $title : 'This question already has a result. Nothing was changed.');
        ($done ? $note->success() : $note->warning())->send();
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageBettingQuestions::route('/')];
    }
}
