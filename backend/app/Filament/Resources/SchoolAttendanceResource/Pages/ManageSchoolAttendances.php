<?php

namespace App\Filament\Resources\SchoolAttendanceResource\Pages;

use App\Filament\Resources\SchoolAttendanceResource;
use App\Filament\Support\SchoolFields;
use App\Models\SchoolAttendance;
use App\Models\SchoolStudent;
use Filament\Actions\Action;
use Filament\Forms\Components\CheckboxList;
use Filament\Forms\Components\DatePicker;
use Filament\Notifications\Notification;
use Filament\Resources\Pages\ManageRecords;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Support\Icons\Heroicon;
use Illuminate\Support\Facades\DB;

class ManageSchoolAttendances extends ManageRecords
{
    protected static string $resource = SchoolAttendanceResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Action::make('take')->label('Take attendance')->icon(Heroicon::OutlinedCheck)
                ->schema([
                    SchoolFields::schoolClass()->afterStateUpdated(fn (callable $set) => $set('absent', [])),
                    DatePicker::make('date')->default(today()->toDateString())->maxDate(today())->required(),
                    CheckboxList::make('absent')->label('Who is absent? Everybody else is marked present')->columns(2)
                        ->options(fn (Get $get) => self::students((int) $get('class_id'))),
                ])
                ->action(function (array $data) {
                    $students = self::students((int) $data['class_id'])->keys();
                    DB::transaction(fn () => $students->each(fn ($id) => SchoolAttendance::updateOrCreate(['student_id' => $id, 'date' => $data['date']], ['is_present' => ! in_array($id, $data['absent'] ?? [])])));
                    Notification::make()->title("Saved for {$students->count()} students")->success()->send();
                }),
        ];
    }

    private static function students(int $class)
    {
        return SchoolStudent::where('class_id', $class)->where('is_active', true)->orderBy('roll_number')->get()->pluck('name', 'id');
    }
}
