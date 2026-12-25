<?php

namespace App\Filament\Resources\SchoolAnnouncementResource\Pages;

use App\Filament\Resources\SchoolAnnouncementResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageSchoolAnnouncements extends ManageRecords
{
    protected static string $resource = SchoolAnnouncementResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
