<?php

namespace App\Services;

use App\Enums\OrderStatus;
use App\Enums\PaymentMethod;
use App\Enums\ShiftStatus;
use App\Models\CashShift;
use App\Models\User;
use Illuminate\Validation\ValidationException;

class ShiftService
{
    public function current(User $user): ?CashShift
    {
        return $user->cashShifts()
            ->where('status', ShiftStatus::Open)
            ->latest('opened_at')
            ->first();
    }

    public function open(User $user, float $openingBalance, ?string $note = null): CashShift
    {
        if ($this->current($user)) {
            throw ValidationException::withMessages([
                'shift' => 'Anda masih memiliki shift yang terbuka. Tutup shift itu terlebih dahulu.',
            ]);
        }

        return $user->cashShifts()->create([
            'branch_id' => $user->branch_id,
            'opening_balance' => $openingBalance,
            'opening_note' => $note,
            'opened_at' => now(),
            'status' => ShiftStatus::Open,
        ]);
    }

    public function close(CashShift $shift, float $closingBalanceActual, ?string $note = null): CashShift
    {
        if (! $shift->isOpen()) {
            throw ValidationException::withMessages([
                'shift' => 'Shift ini sudah ditutup.',
            ]);
        }

        $cashSales = $shift->orders()
            ->where('status', OrderStatus::Paid)
            ->whereHas('payment', fn ($q) => $q->where('method', PaymentMethod::Cash))
            ->with('payment')
            ->get()
            ->sum(fn ($order) => (float) $order->payment->amount);

        $closingBalanceSystem = (float) $shift->opening_balance + $cashSales;

        $shift->update([
            'closing_balance_system' => $closingBalanceSystem,
            'closing_balance_actual' => $closingBalanceActual,
            'closing_difference' => $closingBalanceActual - $closingBalanceSystem,
            'closing_note' => $note,
            'closed_at' => now(),
            'status' => ShiftStatus::Closed,
        ]);

        return $shift->fresh();
    }
}
