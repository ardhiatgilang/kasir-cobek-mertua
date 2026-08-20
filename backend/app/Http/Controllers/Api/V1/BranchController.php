<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Requests\Branch\UpdateBranchRequest;
use App\Http\Resources\BranchResource;
use App\Models\Branch;
use Illuminate\Http\Request;

class BranchController extends Controller
{
    use ApiResponses;

    public function index()
    {
        return $this->success(BranchResource::collection(Branch::orderBy('name')->get()));
    }

    /**
     * The caller's own store profile — used by Pengaturan/Profil, single
     * branch for now so it falls back to the first branch when the user
     * (e.g. an owner) isn't pinned to one.
     */
    public function current(Request $request)
    {
        $branch = $request->user()->branch ?? Branch::orderBy('id')->first();

        return $this->success($branch ? new BranchResource($branch) : null);
    }

    public function update(UpdateBranchRequest $request, Branch $branch)
    {
        $branch->update($request->validated());

        return $this->success(new BranchResource($branch), 'Profil toko berhasil diperbarui.');
    }
}
