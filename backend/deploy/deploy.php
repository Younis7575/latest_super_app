<?php

// Called by .github/workflows/deploy.yml after it has uploaded ../incoming/release.zip.
// Only a caller who knows the key in ../private/deploy.key gets past the first lines.
set_time_limit(600);
ignore_user_abort(true);
header('Content-Type: text/plain; charset=utf-8');

$home = dirname(__DIR__);
$stop = function (int $code, string $why): never {
    http_response_code($code);
    exit($why."\n");
};

$key = trim((string) @file_get_contents("$home/private/deploy.key"));
$time = (string) ($_POST['time'] ?? '');
$sum = (string) ($_POST['sum'] ?? '');
$sign = (string) ($_POST['sign'] ?? '');
if (($_SERVER['REQUEST_METHOD'] ?? '') !== 'POST' || strlen($key) < 32 || abs(time() - (int) $time) > 600
    || ! hash_equals(hash_hmac('sha256', "$time.$sum", $key), $sign)) {
    $stop(404, 'Not found');
}

$lock = fopen("$home/private/deploy.lock", 'c');
flock($lock, LOCK_EX | LOCK_NB) || $stop(409, 'Another deploy is running');

$zip = "$home/incoming/release.zip";
is_file($zip) && hash_equals($sum, (string) hash_file('sha256', $zip)) || $stop(422, 'The upload is not complete');

$say = function (string $line): void {
    echo date('H:i:s ').$line."\n";
};
$remove = function (string $dir): void {
    foreach (new RecursiveIteratorIterator(new RecursiveDirectoryIterator($dir, FilesystemIterator::SKIP_DOTS), RecursiveIteratorIterator::CHILD_FIRST) as $f) {
        $f->isDir() && ! $f->isLink() ? rmdir($f->getPathname()) : unlink($f->getPathname());
    }
    rmdir($dir);
};

$release = "$home/releases/".date('YmdHis');
try {
    mkdir($release, 0755, true);
    $z = new ZipArchive;
    $z->open($zip) === true && $z->extractTo($release) || throw new RuntimeException('Could not unpack the release');
    $z->close();
    foreach (['app/public', 'app/private', 'framework/cache/data', 'framework/sessions', 'framework/views', 'logs'] as $d) {
        is_dir("$home/storage/$d") || mkdir("$home/storage/$d", 0755, true);
    }
    is_dir("$release/bootstrap/cache") || mkdir("$release/bootstrap/cache", 0755, true);
    if (is_file("$home/private/firebase.json")) {
        copy("$home/private/firebase.json", "$home/storage/app/private/firebase.json");
    }
    $say('unpacked');

    require "$release/vendor/autoload.php";
    $app = require "$release/bootstrap/app.php";
    $app->useStoragePath("$home/storage");
    $app->usePublicPath(__DIR__);
    $app->useEnvironmentPath("$home/private");
    $kernel = $app->make(Illuminate\Contracts\Console\Kernel::class);
    $run = function (string $command, array $with = []) use ($kernel, $say): void {
        $code = $kernel->call($command, $with);
        $say("$command: ".($code === 0 ? 'ok' : "failed\n".$kernel->output()));
        $code === 0 || throw new RuntimeException("$command failed");
    };
    $run('migrate', ['--force' => true]);
    // First time only: later the admin panel decides what is there.
    if (! is_file("$home/private/seeded")) {
        $run('db:seed', ['--force' => true]);
        touch("$home/private/seeded");
    }
    // Also once: more sample entries for a site that was filled before FillSeeder existed.
    if (! is_file("$home/private/seeded-2")) {
        $run('db:seed', ['--class' => 'FillSeeder', '--force' => true]);
        touch("$home/private/seeded-2");
    }
    // Once more: work for the driver, store, doctor and lawyer test accounts.
    if (! is_file("$home/private/seeded-3")) {
        $run('db:seed', ['--class' => 'RolesSeeder', '--force' => true]);
        touch("$home/private/seeded-3");
    }
    // A table for sessions and cache is in the migrations; settings are read once and kept.
    foreach (['config:cache', 'route:cache', 'view:cache', 'event:cache', 'filament:cache-components'] as $c) {
        $run($c);
    }

    // The public files, then the switch to the new release.
    $from = "$release/public";
    foreach (new RecursiveIteratorIterator(new RecursiveDirectoryIterator($from, FilesystemIterator::SKIP_DOTS), RecursiveIteratorIterator::SELF_FIRST) as $f) {
        $to = __DIR__.'/'.substr($f->getPathname(), strlen($from) + 1);
        if ($f->isDir()) {
            is_dir($to) || mkdir($to, 0755, true);
        } elseif (basename($to) !== 'index.php') {
            copy($f->getPathname(), $to);
        }
    }
    copy("$release/deploy/cron.php", "$home/cron.php");
    copy("$release/deploy/index.php", __DIR__.'/index.php');
    if (! file_exists(__DIR__.'/storage') && ! (function_exists('symlink') && @symlink("$home/storage/app/public", __DIR__.'/storage'))) {
        $say('no storage link: pictures are sent by PHP');
    }
    file_put_contents("$home/current.tmp", "<?php\n\nreturn ".var_export($release, true).";\n");
    rename("$home/current.tmp", "$home/current.php");
    if (function_exists('opcache_reset')) {
        @opcache_reset();
    }
    unlink($zip);

    $old = glob("$home/releases/*", GLOB_ONLYDIR);
    sort($old);
    foreach (array_slice($old, 0, -3) as $dir) {
        $remove($dir);
    }
    $say('live');
} catch (Throwable $e) {
    http_response_code(500);
    $say('FAILED, the old release stays live: '.$e->getMessage());
    is_file("$home/current.php") && (require "$home/current.php") === $release || (is_dir($release) && $remove($release));
}
