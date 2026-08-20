<?php

namespace App\Http\Controllers\Api\V1;

use App\Enums\StockMovementType;
use App\Http\Controllers\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Requests\Menu\AdjustStockRequest;
use App\Http\Requests\Menu\BulkSetStockRequest;
use App\Http\Requests\Menu\StoreMenuRequest;
use App\Http\Requests\Menu\StoreVariantGroupRequest;
use App\Http\Requests\Menu\UpdateRecipeRequest;
use App\Http\Resources\MenuResource;
use App\Http\Resources\MenuVariantGroupResource;
use App\Models\Menu;
use App\Services\MenuService;
use Illuminate\Http\Request;

class MenuController extends Controller
{
    use ApiResponses;

    public function __construct(private readonly MenuService $menuService)
    {
    }

    public function index(Request $request)
    {
        $menus = Menu::query()
            ->join('menu_categories', 'menus.category_id', '=', 'menu_categories.id')
            ->select('menus.*')
            ->with(['category', 'variantGroups.variants', 'ingredients'])
            ->when($request->filled('category_id'), fn ($q) => $q->where('menus.category_id', $request->integer('category_id')))
            ->when($request->filled('search'), fn ($q) => $q->where('menus.name', 'like', '%'.$request->string('search').'%'))
            ->when($request->filled('is_active'), fn ($q) => $q->where('menus.is_active', $request->boolean('is_active')))
            ->orderBy('menu_categories.sort_order')
            ->orderBy('menus.name')
            ->get();

        return $this->success(MenuResource::collection($menus));
    }

    public function show(Menu $menu)
    {
        $menu->load(['category', 'variantGroups.variants', 'ingredients']);

        return $this->success(new MenuResource($menu));
    }

    public function store(StoreMenuRequest $request)
    {
        $menu = Menu::create([
            'is_active' => true,
            ...$request->validated(),
            'branch_id' => $request->user()->branch_id,
        ]);

        if ($menu->tracksStock()) {
            $menu->stockMovements()->create([
                'type' => StockMovementType::Initial,
                'quantity_change' => $menu->stock,
                'quantity_after' => $menu->stock,
                'note' => 'Stok awal saat menu dibuat.',
                'user_id' => $request->user()->id,
            ]);
        }

        return $this->success(new MenuResource($menu), 'Menu berhasil dibuat.', 201);
    }

    public function update(StoreMenuRequest $request, Menu $menu)
    {
        $menu->update($request->validated());

        return $this->success(new MenuResource($menu->fresh()), 'Menu berhasil diperbarui.');
    }

    public function destroy(Menu $menu)
    {
        $menu->update(['is_active' => false]);

        return $this->success(null, 'Menu berhasil dinonaktifkan.');
    }

    public function adjustStock(AdjustStockRequest $request, Menu $menu)
    {
        $data = $request->validated();

        $menu = $this->menuService->adjustStock(
            $menu,
            $data['quantity_change'],
            StockMovementType::from($data['type']),
            $request->user(),
            $data['note'] ?? null,
        );

        return $this->success(new MenuResource($menu), 'Stok berhasil diperbarui.');
    }

    public function bulkSetStock(BulkSetStockRequest $request)
    {
        $updated = collect($request->validated()['items'])->map(function (array $item) use ($request) {
            $menu = Menu::findOrFail($item['menu_id']);

            return $this->menuService->setStock($menu, $item['stock'], $request->user(), 'Update stok harian');
        });

        return $this->success(MenuResource::collection($updated), 'Stok harian berhasil diperbarui.');
    }

    public function updateRecipe(UpdateRecipeRequest $request, Menu $menu)
    {
        $sync = [];
        foreach ($request->validated()['ingredients'] as $item) {
            $sync[$item['ingredient_id']] = [
                'quantity_per_unit' => $item['quantity_per_unit'],
                'menu_variant_id' => $item['menu_variant_id'] ?? null,
            ];
        }

        $menu->ingredients()->sync($sync);

        return $this->success(
            new MenuResource($menu->load(['category', 'variantGroups.variants', 'ingredients'])),
            'Resep berhasil disimpan.',
        );
    }

    public function storeVariantGroup(StoreVariantGroupRequest $request, Menu $menu)
    {
        $data = $request->validated();

        $group = $menu->variantGroups()->create([
            'name' => $data['name'],
            'is_required' => $data['is_required'] ?? false,
            'sort_order' => $data['sort_order'] ?? 0,
        ]);

        foreach ($data['variants'] as $variant) {
            $group->variants()->create([
                'name' => $variant['name'],
                'price_adjustment' => $variant['price_adjustment'] ?? 0,
            ]);
        }

        return $this->success(new MenuVariantGroupResource($group->load('variants')), 'Grup varian berhasil dibuat.', 201);
    }
}
