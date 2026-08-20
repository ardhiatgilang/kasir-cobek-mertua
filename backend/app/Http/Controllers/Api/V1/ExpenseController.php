<?php

namespace App\Http\Controllers\Api\V1;

use App\Enums\UserRole;
use App\Http\Controllers\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Requests\Expense\StoreExpenseRequest;
use App\Http\Resources\ExpenseResource;
use App\Models\Expense;
use Illuminate\Http\Request;

class ExpenseController extends Controller
{
    use ApiResponses;

    public function index(Request $request)
    {
        $query = Expense::query()->with('recordedBy')->orderByDesc('expense_date')->orderByDesc('id');

        if ($request->user()->role !== UserRole::Owner) {
            $query->where('user_id', $request->user()->id);
        }

        if ($request->filled('date_from')) {
            $query->whereDate('expense_date', '>=', $request->date('date_from'));
        }

        if ($request->filled('date_to')) {
            $query->whereDate('expense_date', '<=', $request->date('date_to'));
        }

        return $this->success(ExpenseResource::collection($query->get()));
    }

    public function store(StoreExpenseRequest $request)
    {
        $expense = Expense::create([
            ...$request->validated(),
            'branch_id' => $request->user()->branch_id,
            'user_id' => $request->user()->id,
        ]);

        return $this->success(new ExpenseResource($expense->load('recordedBy')), 'Pengeluaran berhasil dicatat.', 201);
    }

    public function destroy(Request $request, Expense $expense)
    {
        if ($request->user()->role !== UserRole::Owner && $expense->user_id !== $request->user()->id) {
            return $this->error('Anda tidak berhak menghapus pengeluaran ini.', 403);
        }

        $expense->delete();

        return $this->success(null, 'Pengeluaran berhasil dihapus.');
    }
}
