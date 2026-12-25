<?php

namespace App\Filament\Resources;

use App\Filament\Resources\PartnerDocumentResource\Pages;
use App\Models\PartnerDocument;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

class PartnerDocumentResource extends Resource
{
    protected static ?string $model = PartnerDocument::class;

    protected static ?string $modelLabel = 'document';

    protected static ?string $pluralModelLabel = 'Documents';

    protected static ?string $navigationLabel = 'Documents';

    protected static string|UnitEnum|null $navigationGroup = 'People';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedIdentification;

    protected static ?int $navigationSort = 25;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('user.name')->label('From')->searchable(),
                TextColumn::make('user.role')->label('Role')->badge(),
                TextColumn::make('status')->badge()->color(fn ($state) => ['pending' => 'warning', 'approved' => 'success'][$state] ?? 'danger'),
                TextColumn::make('created_at')->label('Sent')->since(),
            ])
            ->filters([])
            ->recordActions([
                Action::make('open')->icon(Heroicon::OutlinedEye)->url(fn (PartnerDocument $record) => route('admin.document', $record))->openUrlInNewTab(),
                Action::make('approve')->color('success')->icon(Heroicon::OutlinedCheck)->visible(fn (PartnerDocument $record) => $record->status === 'pending')->action(fn (PartnerDocument $record) => $record->update(['status' => 'approved'])),
                Action::make('reject')->color('danger')->icon(Heroicon::OutlinedXMark)->requiresConfirmation()->visible(fn (PartnerDocument $record) => $record->status === 'pending')->action(fn (PartnerDocument $record) => $record->update(['status' => 'rejected'])),
            ]);
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ManagePartnerDocuments::route('/')];
    }
}
