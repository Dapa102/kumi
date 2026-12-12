<?php

use App\Http\Controllers\Admin\AchievementController;
use App\Http\Controllers\Admin\AuthController;
use App\Http\Controllers\Admin\DashboardController;
use App\Http\Controllers\Admin\DialogController;
use App\Http\Controllers\Admin\TaskController;
use App\Http\Controllers\Admin\UserController;
use App\Http\Controllers\LandingController;
use Illuminate\Support\Facades\Route;

Route::get('/', [LandingController::class, 'index'])->name('landing');

Route::prefix('admin')->name('admin.')->group(function (): void {
    Route::get('login', [AuthController::class, 'showLogin'])->name('login');
    Route::post('login', [AuthController::class, 'login'])
        ->middleware('throttle:10,1')
        ->name('login.store');
    Route::post('logout', [AuthController::class, 'logout'])->name('logout');

    Route::middleware('admin')->group(function (): void {
        Route::get('/', [DashboardController::class, 'index'])->name('dashboard');

        Route::get('users', [UserController::class, 'index'])->name('users.index');
        Route::get('users/{user}', [UserController::class, 'show'])
            ->whereNumber('user')
            ->name('users.show');
        Route::patch('users/{user}', [UserController::class, 'update'])
            ->whereNumber('user')
            ->name('users.update');

        Route::get('tasks', [TaskController::class, 'index'])->name('tasks.index');
        Route::delete('tasks/{task}', [TaskController::class, 'destroy'])
            ->whereNumber('task')
            ->name('tasks.destroy');

        Route::get('achievements', [AchievementController::class, 'index'])
            ->name('achievements.index');
        Route::get('achievements/create', [AchievementController::class, 'create'])
            ->name('achievements.create');
        Route::post('achievements', [AchievementController::class, 'store'])
            ->name('achievements.store');
        Route::get('achievements/{achievement}/edit', [AchievementController::class, 'edit'])
            ->whereNumber('achievement')
            ->name('achievements.edit');
        Route::put('achievements/{achievement}', [AchievementController::class, 'update'])
            ->whereNumber('achievement')
            ->name('achievements.update');
        Route::delete('achievements/{achievement}', [AchievementController::class, 'destroy'])
            ->whereNumber('achievement')
            ->name('achievements.destroy');

        Route::get('dialogs', [DialogController::class, 'index'])->name('dialogs.index');
        Route::get('dialogs/create', [DialogController::class, 'create'])
            ->name('dialogs.create');
        Route::post('dialogs', [DialogController::class, 'store'])->name('dialogs.store');
        Route::get('dialogs/{dialog}/edit', [DialogController::class, 'edit'])
            ->whereNumber('dialog')
            ->name('dialogs.edit');
        Route::put('dialogs/{dialog}', [DialogController::class, 'update'])
            ->whereNumber('dialog')
            ->name('dialogs.update');
        Route::delete('dialogs/{dialog}', [DialogController::class, 'destroy'])
            ->whereNumber('dialog')
            ->name('dialogs.destroy');
    });
});
