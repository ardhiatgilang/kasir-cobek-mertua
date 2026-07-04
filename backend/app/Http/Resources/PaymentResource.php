<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class PaymentResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'method' => $this->method->value,
            'amount' => (float) $this->amount,
            'received_amount' => $this->received_amount !== null ? (float) $this->received_amount : null,
            'change_amount' => $this->change_amount !== null ? (float) $this->change_amount : null,
            'paid_at' => $this->paid_at?->toIso8601String(),
        ];
    }
}
