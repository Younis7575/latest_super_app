<?php

namespace App\Filament\Resources;

use App\Filament\Resources\SchoolSubmissionResource\Pages;
use App\Models\SchoolFile;
use App\Models\SchoolSubmission;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Actions\DeleteAction;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Textarea;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\HtmlString;
use UnitEnum;

class SchoolSubmissionResource extends Resource
{
    protected static ?string $model = SchoolSubmission::class;

    protected static ?string $modelLabel = 'handed-in work';

    protected static ?string $pluralModelLabel = 'Handed-in work';

    protected static ?string $navigationLabel = 'Handed-in work';

    protected static string|UnitEnum|null $navigationGroup = 'School';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedInboxArrowDown;

    protected static ?int $navigationSort = 10;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('assignment.name')->label('Assignment')->searchable(),
                TextColumn::make('student.name')->label('Student')->searchable(['first_name', 'last_name']),
                TextColumn::make('files')->label('Files')->html()->state(fn (SchoolSubmission $record) => new HtmlString($record->files->map(fn (SchoolFile $f) => '<a class="underline" target="_blank" href="'.e(Storage::disk('local')->temporaryUrl($f->path, now()->addMinutes(30))).'">'.e($f->name).'</a>')->join('<br>'))),
                TextColumn::make('status')->badge()->formatStateUsing(fn (int $state) => SchoolSubmission::STATUSES[$state] ?? '')->color(fn (int $state) => [1 => 'success', 2 => 'danger'][$state] ?? 'warning'),
                TextColumn::make('points')->formatStateUsing(fn (SchoolSubmission $record) => "{$record->points} / {$record->assignment->points}"),
                TextColumn::make('updated_at')->label('Handed in')->since(),
            ])
            ->filters([SelectFilter::make('status')->options(SchoolSubmission::STATUSES)])
            ->recordActions([
                Action::make('mark')->label('Mark')->icon(Heroicon::OutlinedPencilSquare)
                    ->fillForm(fn (SchoolSubmission $record) => ['status' => in_array($record->status, [1, 2]) ? $record->status : 1, 'points' => $record->points, 'feedback' => $record->feedback])
                    ->schema(fn (SchoolSubmission $record) => [
                        Select::make('status')->options([1 => 'Accepted', 2 => 'Rejected'])->required()->selectablePlaceholder(false),
                        TextInput::make('points')->integer()->minValue(0)->maxValue($record->assignment->points)->required()->helperText("Out of {$record->assignment->points}"),
                        Textarea::make('feedback')->maxLength(2000),
                    ])
                    ->action(fn (SchoolSubmission $record, array $data) => $record->update((int) $data['status'] === SchoolSubmission::REJECTED ? ['points' => 0] + $data : $data)),
                DeleteAction::make(),
            ]);
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageSchoolSubmissions::route('/')];
    }
}
