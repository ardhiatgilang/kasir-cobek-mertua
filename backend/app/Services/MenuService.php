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
}
