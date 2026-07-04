<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class OrderItemVariantResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'variant_group_name' => $this->variant_group_name,
            'variant_name' => $this->variant_name,
            'price_adjustment' => (float) $this->price_adjustment,
        ];
    }
}
