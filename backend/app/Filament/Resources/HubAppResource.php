<?php

namespace App\Filament\Resources;

use App\Filament\Resources\HubAppResource\Pages;
use App\Models\HubApp;
use BackedEnum;
use Filament\Actions\EditAction;
use Filament\Forms\Components\ColorPicker;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TagsInput;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\ImageColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Columns\ToggleColumn;
use Filament\Tables\Table;
use UnitEnum;

class HubAppResource extends Resource
{
    protected static ?string $model = HubApp::class;

    protected static ?string $modelLabel = 'app';

    protected static ?string $pluralModelLabel = 'Apps';

    protected static ?string $navigationLabel = 'Apps';

    protected static string|UnitEnum|null $navigationGroup = 'Apps 40-75';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedRectangleStack;

    protected static ?int $navigationSort = 1;

    /** Rules of a kind; anything not listed here is kept as it is. */
    public static function form(Schema $schema): Schema
    {
        $is = fn (string ...$kinds) => fn (Get $get) => in_array($get('kind'), $kinds, true);

        return $schema->columns(2)->components([
            TextInput::make('name')->required()->maxLength(255)->visibleOn('create'),
            TextInput::make('slug')->label('Short name for the address')->required()->regex('/^[a-z][a-z0-9_]{2,40}$/')->unique('vendor_types', 'slug')->helperText('Small letters, digits and _ only')->visibleOn('create'),
            TextInput::make('line')->label('Line on the home screen')->maxLength(255)->visibleOn('create'),
            ColorPicker::make('color')->label('Main colour')->hex()->required()->default('#1565C0')->visibleOn('create'),
            FileUpload::make('logo')->label('Icon')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('uploads')->visibleOn('create'),
            Select::make('kind')->label('How it works')->options(collect(config('hub.kinds'))->map(fn ($k) => $k['label']))->required()->live()->disabledOn('edit'),
            Select::make('style')->label('Look of the first page')->options(config('hub.styles'))->required()->default('grid'),
            ColorPicker::make('accent')->label('Second colour')->hex()->required()->default('#FFB300'),
            TextInput::make('tagline')->label('Heading')->maxLength(255),
            Toggle::make('dark')->label('Dark pages'),
            TextInput::make('config.delivery_fee')->label('Delivery fee')->numeric()->minValue(0)->visible($is('cart')),
            TextInput::make('config.free_from')->label('Free delivery from')->numeric()->minValue(0)->visible($is('cart')),
            TextInput::make('config.min_order')->label('Smallest order')->numeric()->minValue(0)->visible($is('cart')),
            Toggle::make('config.slots')->label('Customer chooses a delivery time')->visible($is('cart')),
            Toggle::make('config.address')->label('Ask for an address')->visible($is('slot')),
            Toggle::make('config.seat_map')->label('Customer chooses seats')->visible($is('trip')),
            TagsInput::make('config.lists')->label('Lists')->visible($is('tasks')),
            TagsInput::make('config.folders')->label('Folders')->visible($is('files')),
            Toggle::make('config.auto_approve')->label('Approve new sellers at once')->default(true)->afterStateHydrated(fn ($component, $state) => $component->state($state ?? true))->visible(fn (Get $get) => (bool) config('hub.kinds.'.$get('kind').'.partner')),
            Toggle::make('config.auto_publish')->label('Put new entries online at once')->default(true)->afterStateHydrated(fn ($component, $state) => $component->state($state ?? true))
                ->visible(fn (Get $get) => config('hub.kinds.'.$get('kind').'.partner') || config('hub.kinds.'.$get('kind').'.anyone')),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table->modifyQueryUsing(fn ($query) => $query->with('vendorType')->withCount('items', 'members', 'entries'))->defaultSort('id')->paginated([50, 100])
            ->columns([
                ImageColumn::make('vendorType.logo')->label('')->disk('public')->square()->imageSize(40),
                TextColumn::make('vendorType.name')->label('Name')->searchable(),
                TextColumn::make('kind')->label('How it works')->formatStateUsing(fn (string $state) => config("hub.kinds.{$state}.label", $state)),
                TextColumn::make('items_count')->label('Entries')->sortable(),
                TextColumn::make('members_count')->label('Registered')->sortable(),
                TextColumn::make('entries_count')->label('Orders and use')->sortable(),
                ToggleColumn::make('vendorType.is_active')->label('In the app'),
            ])
            ->recordActions([EditAction::make()->mutateDataUsing(fn (array $data, HubApp $record) => ['config' => array_filter($data['config'] ?? [], fn ($v) => $v !== null && $v !== []) + array_diff_key($record->config ?? [], $data['config'] ?? [])] + $data)]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageHubApps::route('/')];
    }
}
