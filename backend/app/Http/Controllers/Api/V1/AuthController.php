<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Requests\Auth\ChangePasswordRequest;
use App\Http\Requests\Auth\LoginRequest;
use App\Http\Resources\UserResource;
use App\Models\User;
use App\Services\ShiftService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    use ApiResponses;

    public function __construct(private readonly ShiftService $shiftService)
    {
    }

    public function login(LoginRequest $request)
    {
        $data = $request->validated();

        $user = User::where('username', $data['username'])->first();

        if (! $user || ! Auth::validate(['username' => $data['username'], 'password' => $data['password']])) {
            throw ValidationException::withMessages([
                'username' => 'Username atau password salah.',
            ]);
        }

        if (! $user->is_active) {
            throw ValidationException::withMessages([
                'username' => 'Akun ini sudah dinonaktifkan. Hubungi pemilik.',
            ]);
        }

        $user->update(['last_login_at' => now()]);

        $token = $user->createToken($data['device_name'])->plainTextToken;

        return $this->success([
            'token' => $token,
            'user' => new UserResource($user),
        ], 'Berhasil masuk.');
    }

    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return $this->success(null, 'Berhasil keluar.');
    }

    public function me(Request $request)
    {
        $user = $request->user();
        $activeShift = $this->shiftService->current($user);

        return $this->success([
            'user' => new UserResource($user),
            'active_shift_id' => $activeShift?->id,
        ]);
    }

    public function changePassword(ChangePasswordRequest $request)
    {
        $data = $request->validated();
        $user = $request->user();

        if (! Hash::check($data['current_password'], $user->password)) {
            throw ValidationException::withMessages([
                'current_password' => 'Password saat ini salah.',
            ]);
        }

        $user->update(['password' => Hash::make($data['new_password'])]);

        return $this->success(null, 'Password berhasil diubah.');
    }
}
