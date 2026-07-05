<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Requests\Menu\StoreMenuCategoryRequest;
use App\Http\Resources\MenuCategoryResource;
use App\Models\MenuCategory;

class MenuCategoryController extends Controller
{
    use ApiResponses;

    public function index()
    {
        $categories = MenuCategory::orderBy('sort_order')->get();

        return $this->success(MenuCategoryResource::collection($categories));
    }

    public function store(StoreMenuCategoryRequest $request)
    {
        $category = MenuCategory::create([
            'is_active' => true,
            ...$request->validated(),
            'branch_id' => $request->user()->branch_id,
        ]);

        return $this->success(new MenuCategoryResource($category), 'Kategori berhasil dibuat.', 201);
    }

    public function update(StoreMenuCategoryRequest $request, MenuCategory $menuCategory)
    {
        $menuCategory->update($request->validated());

        return $this->success(new MenuCategoryResource($menuCategory), 'Kategori berhasil diperbarui.');
    }

    public function destroy(MenuCategory $menuCategory)
    {
        $menuCategory->delete();

        return $this->success(null, 'Kategori berhasil dihapus.');
    }
}
