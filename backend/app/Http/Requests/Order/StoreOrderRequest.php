<?php

namespace App\Http\Requests\Order;

use App\Enums\OrderChannel;
use App\Enums\PaymentMethod;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreOrderRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'channel' => ['required', Rule::enum(OrderChannel::class)],
            'customer_name' => ['nullable', 'string', 'max:100'],

            'items' => ['required', 'array', 'min:1'],
            'items.*.menu_id' => ['required', 'integer', 'exists:menus,id'],
            'items.*.quantity' => ['required', 'integer', 'min:1'],
            'items.*.note' => ['nullable', 'string', 'max:255'],
            'items.*.variant_ids' => ['sometimes', 'array'],
            'items.*.variant_ids.*' => ['integer', 'exists:menu_variants,id'],

            'payment' => ['required', 'array'],
            'payment.method' => ['required', Rule::enum(PaymentMethod::class)],
            'payment.received_amount' => ['required_if:payment.method,cash', 'nullable', 'numeric', 'min:0'],
        ];
    }
}
