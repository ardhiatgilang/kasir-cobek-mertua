<?php

namespace App\Services;

use App\Enums\OrderStatus;
use App\Models\CashShift;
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
