<?php

namespace App\Http\Controllers\Api\V1;

use App\Enums\UserRole;
use App\Http\Controllers\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Requests\Shift\CloseShiftRequest;
use App\Http\Requests\Shift\OpenShiftRequest;
use App\Http\Resources\CashShiftResource;
use App\Models\CashShift;
use App\Services\ShiftService;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;

class ShiftController extends Controller
{
    use ApiResponses;

    public function __construct(private readonly ShiftService $shiftService)
    {
    }

    public function current(Request $request)
    {
        $shift = $this->shiftService->current($request->user());

        return $this->success($shift ? new CashShiftResource($shift) : null);
    }

    public function open(OpenShiftRequest $request)
    {
        $data = $request->validated();

        $shift = $this->shiftService->open($request->user(), $data['opening_balance'], $data['opening_note'] ?? null);

        return $this->success(new CashShiftResource($shift), 'Kasir berhasil dibuka.', 201);
    }

    public function close(CloseShiftRequest $request, CashShift $shift)
    {
        $this->authorizeOwnership($request, $shift);

        $data = $request->validated();

        $shift = $this->shiftService->close($shift, $data['closing_balance_actual'], $data['closing_note'] ?? null);

        return $this->success(new CashShiftResource($shift), 'Kasir berhasil ditutup.');
    }

    public function index(Request $request)
    {
        $query = CashShift::query()->with('user:id,name')->orderByDesc('opened_at');

        if ($request->user()->role !== UserRole::Owner) {
            $query->where('user_id', $request->user()->id);
        }

        if ($request->filled('date_from')) {
            $query->whereDate('opened_at', '>=', $request->date('date_from'));
        }

        if ($request->filled('date_to')) {
            $query->whereDate('opened_at', '<=', $request->date('date_to'));
        }

        return $this->success(CashShiftResource::collection($query->paginate(20)));
    }

    private function authorizeOwnership(Request $request, CashShift $shift): void
    {
        if ($request->user()->role !== UserRole::Owner && $shift->user_id !== $request->user()->id) {
            throw ValidationException::withMessages([
                'shift' => 'Anda tidak dapat menutup shift milik kasir lain.',
            ]);
        }
    }
}
