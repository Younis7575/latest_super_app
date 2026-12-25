<?php

namespace App\Filament\Resources;

use App\Filament\Resources\OnboardingResource\Pages;
use App\Models\Onboarding;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\ImageColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Columns\ToggleColumn;
use Filament\Tables\Table;
use UnitEnum;

class OnboardingResource extends Resource
{
    protected static ?string $model = Onboarding::class;

    protected static ?string $modelLabel = 'welcome screen';

    protected static ?string $pluralModelLabel = 'Welcome screens';

    protected static ?string $navigationLabel = 'Welcome screens';

    protected static string|UnitEnum|null $navigationGroup = 'Home screen';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedDevicePhoneMobile;

    protected static ?int $navigationSort = 2;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('title')->required()->maxLength(255),
            Select::make('type')->label('For')->options(['customer' => 'Customers', 'driver' => 'Drivers', 'vendor' => 'Vendors'])->required()->default('customer'),
            Textarea::make('description')->rows(3)->columnSpanFull(),
            FileUpload::make('photo')->label('Picture')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('uploads'),
            TextInput::make('sort')->numeric()->minValue(0)->integer()->default(0),
            Toggle::make('is_active')->label('Active')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('sort')
            ->columns([
                ImageColumn::make('photo')->label('')->disk('public')->square()->imageSize(40),
                TextColumn::make('title')->searchable()->sortable(),
                TextColumn::make('type')->label('For')->badge(),
                ToggleColumn::make('is_active')->label('Active'),
            ])
            ->filters([])
            ->recordActions([EditAction::make(), DeleteAction::make()
            ]);
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageOnboardings::route('/')];
    }
}
