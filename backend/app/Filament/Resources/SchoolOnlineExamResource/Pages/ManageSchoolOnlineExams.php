<?php

namespace App\Filament\Resources\SchoolOnlineExamResource\Pages;

use App\Filament\Resources\SchoolOnlineExamResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class ManageSchoolOnlineExams extends ManageRecords
{
    protected static string $resource = SchoolOnlineExamResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
