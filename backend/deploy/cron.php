<?php

// Run every minute by the hosting panel: php /home/.../domains/superapp.creativeitpark.org/cron.php
$home = __DIR__;
$release = require "$home/current.php";
require "$release/vendor/autoload.php";
$app = require "$release/bootstrap/app.php";
$app->useStoragePath("$home/storage");
$app->usePublicPath("$home/public_html");
$app->useEnvironmentPath("$home/private");
exit($app->make(Illuminate\Contracts\Console\Kernel::class)->call('schedule:run'));
