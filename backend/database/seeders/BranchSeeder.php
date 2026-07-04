<?php

namespace Database\Seeders;

use App\Models\Branch;
use Illuminate\Database\Seeder;

class BranchSeeder extends Seeder
{
    public function run(): void
    {
        Branch::firstOrCreate(
            ['code' => 'PST'],
            [
                'name' => 'Ayam Penyet Cobek Mertua — Pusat',
                'address' => null,
                'phone' => null,
                'is_active' => true,
            ]
        );
    }
}
