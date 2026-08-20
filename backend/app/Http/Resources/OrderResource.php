<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class OrderResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'order_number' => $this->order_number,
            'channel' => $this->channel->value,
            'is_online' => $this->channel->isOnline(),
            'customer_name' => $this->customer_name,
            'customer_phone' => $this->customer_phone,
            'external_reference' => $this->external_reference,
            'status' => $this->status->value,
            'total_amount' => (float) $this->total_amount,
            'void_reason' => $this->void_reason,
            'cashier_name' => $this->whenLoaded('cashier', fn () => $this->cashier->name),
            'paid_at' => $this->paid_at?->toIso8601String(),
            'created_at' => $this->created_at?->toIso8601String(),
            'items' => OrderItemResource::collection($this->whenLoaded('items')),
            'payment' => $this->whenLoaded('payment', fn () => $this->payment ? new PaymentResource($this->payment) : null),
        ];
    }
}
