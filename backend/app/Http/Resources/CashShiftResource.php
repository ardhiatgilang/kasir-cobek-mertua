<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class CashShiftResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'user_id' => $this->user_id,
            'cashier_name' => $this->whenLoaded('user', fn () => $this->user->name),
            'opening_balance' => (float) $this->opening_balance,
            'opening_note' => $this->opening_note,
            'opened_at' => $this->opened_at?->toIso8601String(),
            'closing_balance_system' => $this->closing_balance_system !== null ? (float) $this->closing_balance_system : null,
            'closing_balance_actual' => $this->closing_balance_actual !== null ? (float) $this->closing_balance_actual : null,
            'closing_difference' => $this->closing_difference !== null ? (float) $this->closing_difference : null,
            'closing_note' => $this->closing_note,
            'closed_at' => $this->closed_at?->toIso8601String(),
            'status' => $this->status->value,
        ];
    }
}
