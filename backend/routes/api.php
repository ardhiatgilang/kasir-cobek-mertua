<?php

use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\BranchController;
use App\Http\Controllers\Api\V1\ExpenseController;
use App\Http\Controllers\Api\V1\IngredientController;
use App\Http\Controllers\Api\V1\MenuCategoryController;
use App\Http\Controllers\Api\V1\MenuController;
use App\Http\Controllers\Api\V1\OrderController;
use App\Http\Controllers\Api\V1\ReportController;
use App\Http\Controllers\Api\V1\ShiftController;
use App\Http\Controllers\Api\V1\UserController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {

    Route::post('/auth/login', [AuthController::class, 'login']);

    Route::middleware('auth:sanctum')->group(function () {
        Route::post('/auth/logout', [AuthController::class, 'logout']);
        Route::get('/auth/me', [AuthController::class, 'me']);
        Route::patch('/auth/password', [AuthController::class, 'changePassword']);

        // Master menu — dibaca semua role, ditulis khusus owner.
        Route::get('/menu-categories', [MenuCategoryController::class, 'index']);
        Route::get('/menus', [MenuController::class, 'index']);
        Route::get('/menus/{menu}', [MenuController::class, 'show']);

        // Bahan baku — dibaca semua role (Stok Harian kasir), resep & data bahan ditulis khusus owner.
        Route::get('/ingredients', [IngredientController::class, 'index']);

        // Profil toko — dibaca semua role, ditulis khusus owner.
        Route::get('/branches/current', [BranchController::class, 'current']);

        Route::middleware('role:owner')->group(function () {
            Route::post('/menu-categories', [MenuCategoryController::class, 'store']);
            Route::put('/menu-categories/{menuCategory}', [MenuCategoryController::class, 'update']);
            Route::delete('/menu-categories/{menuCategory}', [MenuCategoryController::class, 'destroy']);

            Route::post('/menus', [MenuController::class, 'store']);
            Route::put('/menus/{menu}', [MenuController::class, 'update']);
            Route::delete('/menus/{menu}', [MenuController::class, 'destroy']);
            Route::patch('/menus/{menu}/stock', [MenuController::class, 'adjustStock']);
            Route::post('/menus/{menu}/variant-groups', [MenuController::class, 'storeVariantGroup']);
            Route::put('/menus/{menu}/recipe', [MenuController::class, 'updateRecipe']);

            Route::post('/ingredients', [IngredientController::class, 'store']);
            Route::put('/ingredients/{ingredient}', [IngredientController::class, 'update']);

            Route::get('/users', [UserController::class, 'index']);
            Route::post('/users', [UserController::class, 'store']);
            Route::patch('/users/{user}/status', [UserController::class, 'updateStatus']);

            Route::get('/branches', [BranchController::class, 'index']);
            Route::put('/branches/{branch}', [BranchController::class, 'update']);

            Route::post('/orders/{order}/void', [OrderController::class, 'void']);

            Route::get('/reports/sales', [ReportController::class, 'sales']);
            Route::get('/reports/best-sellers', [ReportController::class, 'bestSellers']);
            Route::get('/reports/by-channel', [ReportController::class, 'byChannel']);
            Route::get('/reports/shifts', [ReportController::class, 'shifts']);
            Route::get('/reports/owner-dashboard', [ReportController::class, 'ownerDashboard']);
        });

        // Shift & transaksi — dipakai kasir sehari-hari.
        Route::get('/shifts/current', [ShiftController::class, 'current']);
        Route::post('/shifts/open', [ShiftController::class, 'open']);
        Route::post('/shifts/{shift}/close', [ShiftController::class, 'close']);
        Route::get('/shifts', [ShiftController::class, 'index']);

        Route::post('/menus/stock/bulk', [MenuController::class, 'bulkSetStock']);
        Route::post('/ingredients/stock/bulk', [IngredientController::class, 'bulkSetStock']);

        Route::get('/reports/dashboard-summary', [ReportController::class, 'dashboardSummary']);

        Route::get('/orders', [OrderController::class, 'index']);
        Route::post('/orders', [OrderController::class, 'store']);
        Route::get('/orders/{order}', [OrderController::class, 'show']);
        Route::get('/orders/{order}/receipt', [OrderController::class, 'receipt']);

        Route::get('/expenses', [ExpenseController::class, 'index']);
        Route::post('/expenses', [ExpenseController::class, 'store']);
        Route::delete('/expenses/{expense}', [ExpenseController::class, 'destroy']);
    });
});
