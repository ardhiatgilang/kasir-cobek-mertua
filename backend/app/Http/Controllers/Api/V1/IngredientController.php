<?php

namespace App\Http\Controllers\Api\V1;

use App\Enums\StockMovementType;
use App\Http\Controllers\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Requests\Ingredient\BulkSetIngredientStockRequest;
use App\Http\Requests\Ingredient\StoreIngredientRequest;
use App\Http\Requests\Ingredient\UpdateIngredientRequest;
use App\Http\Resources\IngredientResource;
use App\Models\Ingredient;
use App\Services\IngredientService;
use Illuminate\Http\Request;

class IngredientController extends Controller
{
    use ApiResponses;

    public function __construct(private readonly IngredientService $ingredientService)
    {
    }

    public function index(Request $request)
    {
        $ingredients = Ingredient::query()
            ->when(! $request->boolean('include_inactive'), fn ($q) => $q->where('is_active', true))
            ->orderBy('name')
            ->get();

        return $this->success(IngredientResource::collection($ingredients));
    }

    public function store(StoreIngredientRequest $request)
    {
        $data = $request->validated();

        $ingredient = Ingredient::create([
            'is_active' => true,
            'stock' => $data['stock'] ?? 0,
            ...$data,
            'branch_id' => $request->user()->branch_id,
        ]);

        if ($ingredient->stock > 0) {
            $ingredient->stockMovements()->create([
                'type' => StockMovementType::Initial,
                'quantity_change' => $ingredient->stock,
                'quantity_after' => $ingredient->stock,
                'note' => 'Stok awal saat bahan dibuat.',
                'user_id' => $request->user()->id,
            ]);
        }

        return $this->success(new IngredientResource($ingredient), 'Bahan berhasil dibuat.', 201);
    }

    public function update(UpdateIngredientRequest $request, Ingredient $ingredient)
    {
        $data = $request->validated();
        $newStock = $data['stock'] ?? null;
        unset($data['stock']);

        $ingredient->update($data);

        if ($newStock !== null) {
            $this->ingredientService->setStock(
                $ingredient,
                $newStock,
                $request->user(),
                'Koreksi stok manual dari Kelola Bahan',
                StockMovementType::Adjustment,
            );
        }

        return $this->success(new IngredientResource($ingredient->fresh()), 'Bahan berhasil diperbarui.');
    }

    public function bulkSetStock(BulkSetIngredientStockRequest $request)
    {
        $updated = collect($request->validated()['items'])->map(function (array $item) use ($request) {
            $ingredient = Ingredient::findOrFail($item['ingredient_id']);

            return $this->ingredientService->setStock($ingredient, $item['stock'], $request->user(), 'Update stok harian');
        });

        return $this->success(IngredientResource::collection($updated), 'Stok bahan berhasil diperbarui.');
    }
}
