<?php

namespace App\Http\Requests\Shift;

use Illuminate\Foundation\Http\FormRequest;

class CloseShiftRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'closing_balance_actual' => ['required', 'numeric', 'min:0'],
            'closing_note' => ['nullable', 'string'],
        ];
    }
}
