<?php

namespace App\Filament\Resources;

use App\Filament\Resources\HubItemResource\Pages;
use App\Models\HubApp;
use App\Models\HubGroup;
use App\Models\HubItem;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\DateTimePicker;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Group;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\ImageColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Columns\ToggleColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use UnitEnum;

class HubItemResource extends Resource
{
    protected static ?string $model = HubItem::class;

    protected static ?string $modelLabel = 'entry';

    protected static ?string $pluralModelLabel = 'Entries';

    protected static ?string $navigationLabel = 'Entries';

    protected static string|UnitEnum|null $navigationGroup = 'Apps 40-75';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedSquares2x2;

    protected static ?int $navigationSort = 3;

    public static function apps(): array
    {
        return HubApp::with('vendorType')->get()->pluck('vendorType.name', 'id')->all();
    }

    /** Extra fields of the chosen app. */
    private static function extra(?int $appId): array
    {
        $app = $appId ? HubApp::find($appId) : null;
        $out = [];
        foreach ($app ? (array) config("hub.kinds.{$app->kind}.fields") + (array) $app->fields : [] as $key => [$label, $type]) {
            $out[] = $type === 'lines' ? Textarea::make("meta.{$key}")->label($label)->rows(6)->maxLength(20000)->columnSpanFull()
                : ($type === 'number' ? TextInput::make("meta.{$key}")->label($label)->numeric()->minValue(0) : TextInput::make("meta.{$key}")->label($label)->maxLength(500));
        }

        return $out;
    }

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            Select::make('hub_app_id')->label('App')->options(fn () => self::apps())->searchable()->required()->live()->disabledOn('edit')->afterStateUpdated(fn ($set) => $set('hub_group_id', null)),
            Select::make('hub_group_id')->label('Category')->options(fn (Get $get) => HubGroup::where('hub_app_id', $get('hub_app_id'))->orderBy('sort')->pluck('name', 'id')),
            TextInput::make('title')->required()->maxLength(200),
            TextInput::make('subtitle')->maxLength(200),
            TextInput::make('price')->numeric()->minValue(0)->maxValue(99999999)->default(0)->required(),
            TextInput::make('old_price')->label('Price before')->numeric()->minValue(0)->maxValue(99999999),
            TextInput::make('unit')->label('Sold by')->maxLength(30),
            TextInput::make('stock')->label('Pieces, rooms, spaces or seats')->helperText('Empty = no limit')->integer()->minValue(0),
            TextInput::make('address')->maxLength(255),
            TextInput::make('sort')->label('Order')->integer()->minValue(0)->default(0)->required(),
            TextInput::make('lat')->label('Latitude')->numeric()->minValue(-90)->maxValue(90),
            TextInput::make('lng')->label('Longitude')->numeric()->minValue(-180)->maxValue(180),
            DateTimePicker::make('starts_at')->label('Starts')->seconds(false),
            DateTimePicker::make('ends_at')->label('Ends')->seconds(false)->after(fn (Get $get) => $get('starts_at') ? 'starts_at' : null),
            Group::make()->columns(2)->columnSpanFull()->schema(fn (Get $get) => self::extra((int) $get('hub_app_id'))),
            Textarea::make('description')->maxLength(5000)->rows(4)->columnSpanFull(),
            FileUpload::make('photo')->label('Picture')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('hub')->columnSpanFull(),
            Toggle::make('featured')->label('Show at the top'),
            Toggle::make('is_active')->label('Active')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table->modifyQueryUsing(fn ($query) => $query->with('app.vendorType', 'group', 'user'))->defaultSort('id', 'desc')
            ->columns([
                ImageColumn::make('photo')->label('')->disk('public')->square()->imageSize(40),
                TextColumn::make('title')->searchable()->sortable()->wrap(),
                TextColumn::make('app.vendorType.name')->label('App')->badge(),
                TextColumn::make('group.name')->label('Category')->placeholder('-'),
                TextColumn::make('user.name')->label('Added by')->placeholder('Office'),
                TextColumn::make('price')->numeric(2)->sortable(),
                TextColumn::make('stock')->placeholder('No limit'),
                ToggleColumn::make('is_active')->label('Active'),
            ])
            ->filters([SelectFilter::make('hub_app_id')->label('App')->options(fn () => self::apps())->searchable()])
            ->recordActions([
                EditAction::make()->mutateDataUsing(fn (array $data, HubItem $record) => ['meta' => array_filter($data['meta'] ?? [], fn ($v) => filled($v)) + array_diff_key($record->meta ?? [], $data['meta'] ?? [])] + $data),
                DeleteAction::make()->modalDescription('Orders stay in the list, without this entry.'),
            ]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageHubEntries::route('/')];
    }
}
