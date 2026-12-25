<?php

// Only for "php artisan serve" (serve.sh). PHP's own server always sends whole files, but iPhones play
// sound and video only from a server that can send parts. nginx and Apache do that by themselves.

$path = urldecode(parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH) ?? '');
$root = realpath(getcwd().'/storage');
$file = str_starts_with($path, '/storage/') ? realpath(getcwd().$path) : false;

if ($file && $root && str_starts_with($file, $root.'/') && is_file($file)
    && preg_match('/^bytes=(\d*)-(\d*)$/', $_SERVER['HTTP_RANGE'] ?? '', $m) && $m[1].$m[2] !== '') {
    $size = filesize($file);
    $from = $m[1] === '' ? max(0, $size - (int) $m[2]) : (int) $m[1];
    $to = $m[1] === '' || $m[2] === '' ? $size - 1 : min((int) $m[2], $size - 1);
    if ($from > $to) {
        http_response_code(416);
        header("Content-Range: bytes */$size");

        return true;
    }
    $types = ['m4a' => 'audio/mp4', 'mp3' => 'audio/mpeg', 'mp4' => 'video/mp4', 'mov' => 'video/quicktime'];
    http_response_code(206);
    header('Accept-Ranges: bytes');
    header('Content-Type: '.($types[strtolower(pathinfo($file, PATHINFO_EXTENSION))] ?? mime_content_type($file)));
    header("Content-Range: bytes $from-$to/$size");
    header('Content-Length: '.($to - $from + 1));
    $in = fopen($file, 'rb');
    fseek($in, $from);
    for ($left = $to - $from + 1; $left > 0 && ! feof($in) && ! connection_aborted(); $left -= strlen($part)) {
        echo $part = fread($in, min(65536, $left));
        flush();
    }

    return true;
}

return require __DIR__.'/vendor/laravel/framework/src/Illuminate/Foundation/resources/server.php';
