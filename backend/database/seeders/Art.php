<?php

namespace Database\Seeders;

/** The demo pictures in seeders/art: photos are .jpg, icons are .png. Sources: seeders/art/PHOTOS.txt. */
class Art
{
    public static function name(string $art): string
    {
        return $art.(is_file(database_path("seeders/art/{$art}.jpg")) ? '.jpg' : '.png');
    }

    public static function read(string $art): string
    {
        return file_get_contents(database_path('seeders/art/'.self::name($art)));
    }
}
