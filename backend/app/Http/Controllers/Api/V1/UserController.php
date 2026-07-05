<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Requests\User\StoreUserRequest;
use App\Http\Resources\UserResource;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class UserController extends Controller
{
    use ApiResponses;

    public function index(Request $request)
    {
        $users = User::where('branch_id', $request->user()->branch_id)
            ->orWhereNull('branch_id')
            ->orderBy('name')
            ->get();

        return $this->success(UserResource::collection($users));
    }

    public function store(StoreUserRequest $request)
    {
        $data = $request->validated();

        $user = User::create([
            'is_active' => true,
            ...$data,
            'password' => Hash::make($data['password']),
            'branch_id' => $request->user()->branch_id,
        ]);

        return $this->success(new UserResource($user), 'Akun berhasil dibuat.', 201);
    }

    public function updateStatus(Request $request, User $user)
    {
        $request->validate(['is_active' => ['required', 'boolean']]);

        $user->update(['is_active' => $request->boolean('is_active')]);

        return $this->success(new UserResource($user), 'Status akun berhasil diperbarui.');
    }
}
