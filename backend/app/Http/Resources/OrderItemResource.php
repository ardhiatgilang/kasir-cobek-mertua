<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class OrderItemResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'menu_id' => $this->menu_id,
            'menu_name' => $this->menu_name,
            'unit_price' => (float) $this->unit_price,
            'quantity' => $this->quantity,
            'note' => $this->note,
            'subtotal' => (float) $this->subtotal,
            'variants' => OrderItemVariantResource::collection($this->whenLoaded('variants')),
        ];
    }
}
