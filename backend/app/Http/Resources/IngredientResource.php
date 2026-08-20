<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class IngredientResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'unit' => $this->unit,
            'stock' => $this->stock,
            'is_active' => $this->is_active,
            'quantity_per_unit' => $this->when(isset($this->pivot), fn () => $this->pivot->quantity_per_unit),
            'menu_variant_id' => $this->when(isset($this->pivot), fn () => $this->pivot->menu_variant_id),
        ];
    }
}
