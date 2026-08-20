<?php

namespace App\Http\Requests\Menu;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UpdateRecipeRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        $menu = $this->route('menu');

        return [
            'ingredients' => ['present', 'array'],
            'ingredients.*.ingredient_id' => ['required', 'integer', 'exists:ingredients,id'],
            'ingredients.*.quantity_per_unit' => ['required', 'integer', 'min:1'],
            'ingredients.*.menu_variant_id' => [
                'nullable',
                'integer',
                Rule::exists('menu_variants', 'id')->where(
                    fn ($query) => $query->whereIn(
                        'variant_group_id',
                        $menu->variantGroups()->pluck('id'),
                    ),
                ),
            ],
        ];
    }
}
