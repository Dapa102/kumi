<?php

return [

    /*
    |--------------------------------------------------------------------------
    | Third Party Services
    |--------------------------------------------------------------------------
    |
    | This file is for storing the credentials for third party services such
    | as Resend, Postmark, AWS, and more. This file provides the de facto
    | location for this type of information, allowing packages to have
    | a conventional file to locate the various service credentials.
    |
    */

    'postmark' => [
        'key' => env('POSTMARK_API_KEY'),
    ],

    'resend' => [
        'key' => env('RESEND_API_KEY'),
    ],

    'ses' => [
        'key' => env('AWS_ACCESS_KEY_ID'),
        'secret' => env('AWS_SECRET_ACCESS_KEY'),
        'region' => env('AWS_DEFAULT_REGION', 'us-east-1'),
    ],

    'slack' => [
        'notifications' => [
            'bot_user_oauth_token' => env('SLACK_BOT_USER_OAUTH_TOKEN'),
            'channel' => env('SLACK_BOT_USER_DEFAULT_CHANNEL'),
        ],
    ],

    /*
    |--------------------------------------------------------------------------
    | Kumi API
    |--------------------------------------------------------------------------
    |
    | The Laravel application is the public web frontend and admin console.
    | It talks to the FastAPI service server-to-server, so the browser never
    | sees the admin JWT. Point this at the internal API URL in Docker.
    |
    */

    'kumi' => [
        'url' => env('KUMI_API_URL', 'http://127.0.0.1:8000'),
        'timeout' => (int) env('KUMI_API_TIMEOUT', 10),
        'tz_offset' => (int) env('KUMI_TZ_OFFSET', 420),
    ],

];
