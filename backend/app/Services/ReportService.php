<?php

namespace App\Services;

use App\Enums\OrderStatus;
use App\Models\CashShift;
use App\Models\Expense;
use App\Models\Order;
use App\Models\OrderItem;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;

class ReportService
{
    /**
     * Omzet & jumlah transaksi per periode (day/week/month).
     */
    public function sales(Carbon $from, Carbon $to, string $groupBy = 'day'): array
    {
        $format = match ($groupBy) {
            'month' => '%Y-%m',
            'week' => '%x-W%v',
            default => '%Y-%m-%d',
        };

        return Order::query()
            ->where('status', OrderStatus::Paid)
            ->whereBetween('paid_at', [$from, $to])
            ->selectRaw("DATE_FORMAT(paid_at, '{$format}') as period")
            ->selectRaw('COUNT(*) as transaction_count')
            ->selectRaw('SUM(total_amount) as total_revenue')
            ->groupBy('period')
            ->orderBy('period')
            ->get()
            ->map(fn ($row) => [
                'period' => $row->period,
                'transaction_count' => (int) $row->transaction_count,
                'total_revenue' => (float) $row->total_revenue,
            ])
            ->toArray();
    }

    /**
     * Ranking menu terlaris berdasarkan jumlah terjual.
     */
    public function bestSellers(Carbon $from, Carbon $to, int $limit = 10): array
    {
        return OrderItem::query()
            ->join('orders', 'orders.id', '=', 'order_items.order_id')
            ->where('orders.status', OrderStatus::Paid)
            ->whereBetween('orders.paid_at', [$from, $to])
            ->selectRaw('order_items.menu_name')
            ->selectRaw('SUM(order_items.quantity) as total_quantity')
            ->selectRaw('SUM(order_items.subtotal) as total_revenue')
            ->groupBy('order_items.menu_name')
            ->orderByDesc('total_quantity')
            ->limit($limit)
            ->get()
            ->map(fn ($row) => [
                'menu_name' => $row->menu_name,
                'total_quantity' => (int) $row->total_quantity,
                'total_revenue' => (float) $row->total_revenue,
            ])
            ->toArray();
    }

    /**
     * Breakdown omzet per channel (dine-in / takeaway / online).
     */
    public function byChannel(Carbon $from, Carbon $to): array
    {
        return Order::query()
            ->where('status', OrderStatus::Paid)
            ->whereBetween('paid_at', [$from, $to])
            ->select('channel')
            ->selectRaw('COUNT(*) as transaction_count')
            ->selectRaw('SUM(total_amount) as total_revenue')
            ->groupBy('channel')
            ->get()
            ->map(fn ($row) => [
                'channel' => $row->channel,
                'transaction_count' => (int) $row->transaction_count,
                'total_revenue' => (float) $row->total_revenue,
            ])
            ->toArray();
    }

    /**
     * Ringkasan hari ini vs kemarin untuk halaman Dashboard kasir.
     */
    public function dashboardSummary(): array
    {
        $today = $this->totalsBetween(now()->startOfDay(), now()->endOfDay());
        $yesterday = $this->totalsBetween(now()->subDay()->startOfDay(), now()->subDay()->endOfDay());

        $expenseToday = (float) Expense::whereDate('expense_date', now()->toDateString())->sum('amount');
        $expenseYesterday = (float) Expense::whereDate('expense_date', now()->subDay()->toDateString())->sum('amount');

        return [
            'transaction_count_today' => $today['transaction_count'],
            'transaction_count_yesterday' => $yesterday['transaction_count'],
            'revenue_today' => $today['total_revenue'],
            'revenue_yesterday' => $yesterday['total_revenue'],
            'expense_today' => $expenseToday,
            'expense_yesterday' => $expenseYesterday,
        ];
    }

    private function totalsBetween(Carbon $from, Carbon $to): array
    {
        $row = Order::query()
            ->where('status', OrderStatus::Paid)
            ->whereBetween('paid_at', [$from, $to])
            ->selectRaw('COUNT(*) as transaction_count')
            ->selectRaw('COALESCE(SUM(total_amount), 0) as total_revenue')
            ->first();

        return [
            'transaction_count' => (int) $row->transaction_count,
            'total_revenue' => (float) $row->total_revenue,
        ];
    }

    /**
     * Ringkasan untuk halaman Dashboard Owner: omzet, transaksi, porsi
     * terjual, dan rata-rata per transaksi, dibandingkan dengan periode
     * sebelumnya, plus data grafik (per jam untuk "today", per hari untuk
     * "month").
     */
    public function ownerDashboard(string $period, ?Carbon $date = null): array
    {
        [$from, $to, $prevFrom, $prevTo, $deltaLabel] = $this->resolvePeriod($period, $date);

        $current = $this->periodTotals($from, $to);
        $previous = $this->periodTotals($prevFrom, $prevTo);

        return [
            'period' => $period,
            'delta_label' => $deltaLabel,
            'total_revenue' => $current['revenue'],
            'revenue_delta_percent' => $previous['revenue'] > 0
                ? round((($current['revenue'] - $previous['revenue']) / $previous['revenue']) * 100)
                : null,
            'total_transactions' => $current['transactions'],
            'transaction_delta' => $current['transactions'] - $previous['transactions'],
            'total_items_sold' => $current['items'],
            'items_delta' => $current['items'] - $previous['items'],
            'avg_per_transaction' => $current['transactions'] > 0 ? $current['revenue'] / $current['transactions'] : 0,
            'chart' => $period === 'month' ? $this->sales($from, $to, 'day') : $this->hourlySales($from, $to),
        ];
    }

    private function resolvePeriod(string $period, ?Carbon $date = null): array
    {
        $base = $date ?? now();

        if ($period === 'month') {
            return [
                $base->copy()->startOfMonth(),
                $base->copy()->endOfMonth(),
                $base->copy()->subMonthNoOverflow()->startOfMonth(),
                $base->copy()->subMonthNoOverflow()->endOfMonth(),
                'dari bulan lalu',
            ];
        }

        return [
            $base->copy()->startOfDay(),
            $base->copy()->endOfDay(),
            $base->copy()->subDay()->startOfDay(),
            $base->copy()->subDay()->endOfDay(),
            'dari kemarin',
        ];
    }

    private function periodTotals(Carbon $from, Carbon $to): array
    {
        $row = Order::query()
            ->where('status', OrderStatus::Paid)
            ->whereBetween('paid_at', [$from, $to])
            ->selectRaw('COUNT(*) as transaction_count')
            ->selectRaw('COALESCE(SUM(total_amount), 0) as total_revenue')
            ->first();

        $items = OrderItem::query()
            ->join('orders', 'orders.id', '=', 'order_items.order_id')
            ->where('orders.status', OrderStatus::Paid)
            ->whereBetween('orders.paid_at', [$from, $to])
            ->sum('order_items.quantity');

        return [
            'transactions' => (int) $row->transaction_count,
            'revenue' => (float) $row->total_revenue,
            'items' => (int) $items,
        ];
    }

    private function hourlySales(Carbon $from, Carbon $to): array
    {
        $rows = Order::query()
            ->where('status', OrderStatus::Paid)
            ->whereBetween('paid_at', [$from, $to])
            ->selectRaw("DATE_FORMAT(paid_at, '%H:00') as period")
            ->selectRaw('COUNT(*) as transaction_count')
            ->selectRaw('SUM(total_amount) as total_revenue')
            ->groupBy('period')
            ->get()
            ->keyBy('period');

        $points = [];
        for ($hour = 0; $hour < 24; $hour++) {
            $label = sprintf('%02d:00', $hour);
            $row = $rows->get($label);
            $points[] = [
                'period' => $label,
                'transaction_count' => $row ? (int) $row->transaction_count : 0,
                'total_revenue' => $row ? (float) $row->total_revenue : 0.0,
            ];
        }

        return $points;
    }

    /**
     * Rekap tiap sesi shift kasir dalam rentang tanggal.
     */
    public function shifts(Carbon $from, Carbon $to): \Illuminate\Support\Collection
    {
        return CashShift::query()
            ->with('user:id,name')
            ->whereBetween('opened_at', [$from, $to])
            ->orderByDesc('opened_at')
            ->get();
    }
}
