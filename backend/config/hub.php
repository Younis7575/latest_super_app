<?php

/*
 * How a hub app can work. Every app on the "More apps" page of the admin panel has one of these kinds;
 * App\Services\HubDesk holds the rules and lib/hub in the Flutter app the screens.
 *   partner  people may register as a seller there and add entries once approved
 *   anyone   every registered user may add entries
 *   personal private to the user: never shown in the admin panel
 *   fields   extra fields of an entry: key => [label, type]
 */
return [
    'kinds' => [
        'cart' => ['label' => 'Shop with a cart', 'partner' => true, 'fields' => ['size' => ['Pack size', 'text']]],
        'deal' => ['label' => 'Vouchers to claim', 'partner' => true, 'fields' => ['terms' => ['Terms', 'text']]],
        'auction' => ['label' => 'Auction with bids', 'partner' => true, 'fields' => ['step' => ['Smallest raise', 'number'], 'condition' => ['Condition', 'text']]],
        'classified' => ['label' => 'Ads by users, with offers', 'anyone' => true, 'fields' => ['condition' => ['Condition', 'text']]],
        'courier' => ['label' => 'Courier with tracking', 'fields' => ['per_kg' => ['Price per kg', 'number'], 'per_km' => ['Price per km', 'number'], 'max_kg' => ['Heaviest parcel (kg)', 'number'], 'speed' => ['Delivery time', 'text']]],
        'stay' => ['label' => 'Booking by days or nights', 'partner' => true, 'fields' => ['guests' => ['People', 'number']]],
        'hourly' => ['label' => 'Booking by the hour', 'partner' => true, 'fields' => []],
        'slot' => ['label' => 'Appointments', 'partner' => true, 'fields' => ['open' => ['First time (09:00)', 'text'], 'close' => ['Closing time (18:00)', 'text'], 'step' => ['Minutes per visit', 'number']]],
        'trip' => ['label' => 'Seats and tickets', 'partner' => true, 'fields' => []],
        'event' => ['label' => 'Events by users, with tickets', 'anyone' => true, 'fields' => ['venue' => ['Venue', 'text']]],
        'property' => ['label' => 'Homes with visits', 'anyone' => true, 'fields' => ['deal' => ['Sale or Rent', 'text'], 'beds' => ['Bedrooms', 'number'], 'baths' => ['Bathrooms', 'number'], 'area' => ['Area', 'text']]],
        'job' => ['label' => 'Jobs with applications', 'partner' => true, 'fields' => ['company' => ['Company', 'text'], 'type' => ['Type', 'text'], 'salary' => ['Salary', 'text']]],
        'course' => ['label' => 'Courses with lessons', 'partner' => true, 'fields' => ['level' => ['Level', 'text'], 'lessons' => ['Lessons, one per line: title | minutes | text', 'lines']]],
        'bill' => ['label' => 'Bill payments', 'fields' => ['number_label' => ['Name of the customer number', 'text'], 'digits' => ['Digits in that number', 'number']]],
        'transfer' => ['label' => 'Send money to a user', 'fields' => []],
        'wallet' => ['label' => 'Wallet with savings goals', 'fields' => []],
        'health' => ['label' => 'Private health records', 'personal' => true, 'fields' => []],
        'mood' => ['label' => 'Mood diary and exercises', 'personal' => true, 'fields' => ['minutes' => ['Minutes', 'number'], 'steps' => ['Steps, one per line', 'lines']]],
        'tasks' => ['label' => 'Private task lists', 'personal' => true, 'fields' => []],
        'files' => ['label' => 'Private file storage', 'personal' => true, 'fields' => []],
        'notes' => ['label' => 'Private notes', 'personal' => true, 'fields' => []],
        'planner' => ['label' => 'Room planner', 'personal' => true, 'fields' => ['w' => ['Width (cm)', 'number'], 'h' => ['Depth (cm)', 'number'], 'icon' => ['Icon', 'text']]],
        'chat' => ['label' => 'Chat between users', 'personal' => true, 'fields' => []],
        'call' => ['label' => 'Video calls between users', 'personal' => true, 'fields' => []],
        'game' => ['label' => 'Games with a score list', 'fields' => ['engine' => ['Game (2048, memory, snake, tictactoe, tap)', 'text']]],
        'radio' => ['label' => 'Radio stations', 'fields' => ['stream' => ['Address of the stream', 'text'], 'genre' => ['Genre', 'text']]],
        'lingo' => ['label' => 'Language lessons', 'fields' => ['locale' => ['Voice (es-ES)', 'text'], 'cards' => ['Words, one per line: word | meaning', 'lines']]],
        'translate' => ['label' => 'Translator', 'personal' => true, 'fields' => []],
        'ai' => ['label' => 'AI tools', 'personal' => true, 'fields' => ['prompt' => ['Instruction for the AI', 'lines'], 'hint' => ['What the user should type', 'text'], 'icon' => ['Icon', 'text']]],
    ],
    // How entries are drawn on the first screen.
    'styles' => ['grid' => 'Small cards, two per row', 'lookbook' => 'Tall pictures, two per row', 'list' => 'List with pictures', 'compact' => 'Short list', 'cover' => 'Large pictures', 'wide' => 'Wide cards', 'coupon' => 'Coupons', 'gavel' => 'Auction cards', 'pass' => 'Boarding passes', 'map' => 'Map with a list'],
    'max_storage' => 50 * 1024 * 1024,
    'mymemory' => env('TRANSLATE_URL', 'https://api.mymemory.translated.net/get'),
];
