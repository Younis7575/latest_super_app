<?php

namespace App\Filament\Support;

use App\Models\SchoolClass;
use App\Models\SchoolClassSubject;
use App\Models\SchoolFile;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Repeater;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Tables\Filters\SelectFilter;

/** Form parts several school pages share. */
class SchoolFields
{
    private const DOCUMENTS = ['application/pdf', 'image/jpeg', 'image/png', 'image/webp', 'text/plain', 'application/msword', 'application/vnd.ms-excel', 'application/vnd.ms-powerpoint',
        'application/vnd.openxmlformats-officedocument.wordprocessingml.document', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet', 'application/vnd.openxmlformats-officedocument.presentationml.presentation'];

    public static function classes(): array
    {
        return SchoolClass::orderBy('name')->orderBy('section')->get()->pluck('title', 'id')->all();
    }

    public static function schoolClass(): Select
    {
        return Select::make('class_id')->label('Class')->options(fn () => self::classes())->required()->live()->afterStateUpdated(fn (callable $set) => $set('subject_id', null));
    }

    /** Only subjects the chosen class has. */
    public static function subject(): Select
    {
        return Select::make('subject_id')->label('Subject')->required()->helperText('Choose the class first')
            ->options(fn (Get $get) => self::subjectsOf((int) $get('class_id')));
    }

    public static function subjectsOf(int $class): array
    {
        return SchoolClassSubject::with('subject')->where('class_id', $class)->get()->pluck('subject.name', 'subject_id')->all();
    }

    public static function classFilter(): SelectFilter
    {
        return SelectFilter::make('class_id')->label('Class')->options(fn () => self::classes());
    }

    public static function files(string $label = 'Files and videos'): Repeater
    {
        return Repeater::make('files')->label($label)->relationship()->defaultItems(0)->columns(2)->columnSpanFull()->collapsible()
            ->itemLabel(fn (array $state) => $state['name'] ?? null)
            ->schema([
                Select::make('type')->options(SchoolFile::TYPES)->default(1)->required()->live()->selectablePlaceholder(false),
                TextInput::make('name')->label('Name the student sees')->required()->maxLength(150),
                FileUpload::make('path')->label('File')->visible(fn (Get $get) => (int) $get('type') !== 2)
                    // Documents stay private; the video player cannot sign in, so videos are public.
                    ->disk(fn (Get $get) => (int) $get('type') === 3 ? 'public' : 'local')->visibility(fn (Get $get) => (int) $get('type') === 3 ? 'public' : 'private')
                    ->directory('school/material')->maxSize(51200)->acceptedFileTypes(fn (Get $get) => (int) $get('type') === 3 ? ['video/mp4', 'video/webm', 'video/quicktime'] : self::DOCUMENTS)
                    ->required(fn (Get $get) => (int) $get('type') === 1 || blank($get('url'))),
                TextInput::make('url')->label(fn (Get $get) => (int) $get('type') === 2 ? 'YouTube link' : 'or a direct video link')->url()->maxLength(500)->live(onBlur: true)
                    ->visible(fn (Get $get) => (int) $get('type') !== 1)->required(fn (Get $get) => (int) $get('type') === 2)
                    ->rule(fn (Get $get) => (int) $get('type') === 2 ? 'regex:~^https://(www\.|m\.)?(youtube\.com/|youtu\.be/)~' : 'starts_with:https://'),
                FileUpload::make('thumbnail')->label('Preview picture')->image()->disk('public')->visibility('public')->directory('school/material')->maxSize(8192)->visible(fn (Get $get) => (int) $get('type') !== 1),
            ]);
    }
}
