<?php

namespace App\Services;

use App\Enums\StockMovementType;
use App\Models\Menu;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class MenuService
{
    /**
     * Adjust a menu's stock and record the movement for audit.
     */
    public function adjustStock(
        Menu $menu,
        int $quantityChange,
        StockMovementType $type,
        User $user,
        ?string $note = null,
        ?int $orderItemId = null,
    ): Menu {
        return DB::transaction(function () use ($menu, $quantityChange, $type, $user, $note, $orderItemId) {
            if (is_null($menu->stock)) {
                throw ValidationException::withMessages([
                    'stock' => 'Menu ini tidak melacak stok.',
                ]);
            }

            $newStock = $menu->stock + $quantityChange;

            if ($newStock < 0) {
                throw ValidationException::withMessages([
                    'stock' => 'Stok tidak cukup untuk perubahan ini.',
                ]);
            }

            $menu->update(['stock' => $newStock]);

            $menu->stockMovements()->create([
                'order_item_id' => $orderItemId,
                'type' => $type,
                'quantity_change' => $quantityChange,
                'quantity_after' => $newStock,
                'note' => $note,
                'user_id' => $user->id,
            ]);

            return $menu->fresh();
        });
    }

    /**
     * Set a menu's stock to an absolute value (used by the daily bulk stock
     * screen at store opening) instead of a relative +/- change.
     */
    public function setStock(Menu $menu, int $newStock, User $user, ?string $note = null): Menu
    {
        if (is_null($menu->stock)) {
            throw ValidationException::withMessages([
                'stock' => 'Menu ini tidak melacak stok.',
            ]);
        }

        $delta = $newStock - $menu->stock;

        if ($delta === 0) {
            return $menu;
        }

        return $this->adjustStock($menu, $delta, StockMovementType::Refill, $user, $note);
    }
}
