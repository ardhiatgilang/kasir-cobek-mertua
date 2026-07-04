<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Resources\BranchResource;
use App\Models\Branch;

class BranchController extends Controller
{
    use ApiResponses;

    public function index()
    {
        return $this->success(BranchResource::collection(Branch::orderBy('name')->get()));
    }
}
