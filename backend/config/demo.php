<?php

// Made-up shops, people and items. Always there on a developer's computer; on a live server only with SEED_DEMO=true,
// and then the demo accounts get DEMO_PASSWORD, never the well-known one.
return [
    'enabled' => (bool) env('SEED_DEMO') || in_array(env('APP_ENV'), ['local', 'testing'], true),
    'password' => env('DEMO_PASSWORD') ?: (in_array(env('APP_ENV'), ['local', 'testing'], true) ? '12345678' : null),
];
