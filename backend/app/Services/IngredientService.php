<?php

namespace App\Services;

use App\Enums\StockMovementType;
use App\Models\Ingredient;
use App\Models\User;
use Illuminate\Support\Facades\DB;

class IngredientService
{
    /**
     * Adjust an ingredient's stock and record the movement for audit. Unlike
     * menu stock, ingredient consumption is allowed to go negative — it's a
     * derived signal ("we're overusing this") rather than a hard sale gate.
     */
    public function adjustStock(
        Ingredient $ingredient,
        int $quantityChange,
        StockMovementType $type,
        User $user,
        ?string $note = null,
        ?int $orderItemId = null,
    ): Ingredient {
        return DB::transaction(function () use ($ingredient, $quantityChange, $type, $user, $note, $orderItemId) {
            $newStock = $ingredient->stock + $quantityChange;

            $ingredient->update(['stock' => $newStock]);

            $ingredient->stockMovements()->create([
                'order_item_id' => $orderItemId,
                'type' => $type,
                'quantity_change' => $quantityChange,
                'quantity_after' => $newStock,
                'note' => $note,
                'user_id' => $user->id,
            ]);

            return $ingredient->fresh();
        });
    }

    /**
     * Set an ingredient's stock to an absolute value (daily bulk stock screen,
     * or a manual correction from Kelola Bahan).
     */
    public function setStock(
        Ingredient $ingredient,
        int $newStock,
        User $user,
        ?string $note = null,
        StockMovementType $type = StockMovementType::Refill,
    ): Ingredient {
        $delta = $newStock - $ingredient->stock;

        if ($delta === 0) {
            return $ingredient;
        }

        return $this->adjustStock($ingredient, $delta, $type, $user, $note);
    }
}
