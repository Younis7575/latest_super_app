<?php

namespace App\Filament\Resources;

use App\Filament\Resources\FundraisingCampaignResource\Pages;
use App\Models\FundraisingCampaign;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\RichEditor;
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

class FundraisingCampaignResource extends Resource
{
    protected static ?string $model = FundraisingCampaign::class;

    protected static ?string $modelLabel = 'campaign';

    protected static ?string $pluralModelLabel = 'Campaigns';

    protected static ?string $navigationLabel = 'Campaigns';

    protected static string|UnitEnum|null $navigationGroup = 'Fundraising';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedHeart;

    protected static ?int $navigationSort = 0;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('title')->required()->maxLength(200),
            TextInput::make('goal')->numeric()->minValue(1)->maxValue(999999999)->required(),
            RichEditor::make('description')->required()->maxLength(20000)->toolbarButtons([['bold', 'italic', 'link'], ['bulletList', 'orderedList']])->columnSpanFull(),
            FileUpload::make('image')->label('Picture')->image()->disk('public')->visibility('public')->maxSize(8192)->directory('fundraising'),
            Toggle::make('is_active')->label('Active')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->modifyQueryUsing(fn ($query) => $query->withSum('donations', 'amount')->withCount('donations'))
            ->columns([
                ImageColumn::make('image')->label('')->disk('public')->square()->imageSize(40),
                TextColumn::make('title')->searchable()->sortable(),
                TextColumn::make('goal')->numeric(2)->sortable(),
                TextColumn::make('donations_sum_amount')->label('Raised')->numeric(2)->default(0)->sortable(),
                TextColumn::make('donations_count')->label('Donations')->sortable(),
                ToggleColumn::make('is_active')->label('Active'),
            ])
            ->recordActions([
                EditAction::make(),
                DeleteAction::make()->visible(fn (FundraisingCampaign $record) => ! $record->donations()->exists()),
            ]);
    }

    public static function canCreate(): bool
    {
        return true;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManageFundraisingCampaigns::route('/')];
    }
}
