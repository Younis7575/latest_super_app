<?php

// The live site's front door. deploy.php puts it in public_html and writes the folder of the running release to
// ../current.php, so a new release goes live in one step. Uploads, settings and logs stay outside the releases.
use Illuminate\Http\Request;

define('LARAVEL_START', microtime(true));

$home = dirname(__DIR__);
$release = is_file("$home/current.php") ? require "$home/current.php" : null;
if (! $release || ! is_dir($release)) {
    http_response_code(503);
    exit('The site is being set up.');
}
if (is_file($down = "$home/storage/framework/maintenance.php")) {
    require $down;
}
require "$release/vendor/autoload.php";
$app = require_once "$release/bootstrap/app.php";
$app->useStoragePath("$home/storage");
$app->usePublicPath(__DIR__);
$app->useEnvironmentPath("$home/private");
$app->handleRequest(Request::capture());
