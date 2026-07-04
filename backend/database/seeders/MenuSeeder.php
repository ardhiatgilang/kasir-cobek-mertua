<?php

namespace Database\Seeders;

use App\Models\Branch;
use App\Models\Menu;
use App\Models\MenuCategory;
use Illuminate\Database\Seeder;

class MenuSeeder extends Seeder
{
    public function run(): void
    {
        $branch = Branch::where('code', 'PST')->firstOrFail();

        $ayamPenyet = MenuCategory::firstOrCreate(
            ['branch_id' => $branch->id, 'name' => 'Ayam & Penyet'],
            ['sort_order' => 1, 'is_active' => true]
        );

        $minuman = MenuCategory::firstOrCreate(
            ['branch_id' => $branch->id, 'name' => 'Minuman'],
            ['sort_order' => 2, 'is_active' => true]
        );

        $ayamPenyetCobekMertua = Menu::firstOrCreate(
            ['branch_id' => $branch->id, 'name' => 'Ayam Penyet Cobek Mertua'],
            [
                'category_id' => $ayamPenyet->id,
                'description' => 'Ayam goreng penyet dengan sambal cobek khas.',
                'price' => 18000,
                'stock' => 50,
                'is_active' => true,
            ]
        );

        if ($ayamPenyetCobekMertua->variantGroups()->doesntExist()) {
            $level = $ayamPenyetCobekMertua->variantGroups()->create([
                'name' => 'Level Pedas',
                'is_required' => true,
                'sort_order' => 1,
            ]);

            foreach (['Level 1', 'Level 2', 'Level 3', 'Level 4', 'Level 5'] as $i => $name) {
                $level->variants()->create([
                    'name' => $name,
                    'price_adjustment' => 0,
                    'sort_order' => $i + 1,
                ]);
            }
        }

        Menu::firstOrCreate(
            ['branch_id' => $branch->id, 'name' => 'Es Teh Manis'],
            [
                'category_id' => $minuman->id,
                'description' => null,
                'price' => 5000,
                'stock' => null,
                'is_active' => true,
            ]
        );
    }
}
