<?php

namespace Database\Seeders;

use App\Enums\UserRole;
use App\Models\Branch;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class UserSeeder extends Seeder
{
    public function run(): void
    {
        $branch = Branch::where('code', 'PST')->firstOrFail();

        User::firstOrCreate(
            ['username' => 'owner'],
            [
                'branch_id' => $branch->id,
                'name' => 'Pemilik Warung',
                'email' => 'owner@ayampenyetcobekmertua.test',
                'password' => Hash::make('password123'),
                'role' => UserRole::Owner,
                'is_active' => true,
            ]
        );

        User::firstOrCreate(
            ['username' => 'kasir1'],
            [
                'branch_id' => $branch->id,
                'name' => 'Kasir Satu',
                'email' => null,
                'password' => Hash::make('password123'),
                'role' => UserRole::Kasir,
                'is_active' => true,
            ]
        );
    }
}
