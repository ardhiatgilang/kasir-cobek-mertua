<?php

namespace App\Services;

use App\Enums\OrderStatus;
use App\Enums\PaymentMethod;
use App\Enums\StockMovementType;
use App\Models\CashShift;
use App\Models\Menu;
use App\Models\MenuVariant;
use App\Models\Order;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class OrderService
{
    public function __construct(private readonly MenuService $menuService)
    {
    }

    /**
     * Create a paid order: validates stock & variants, computes totals server-side,
     * persists the order graph, deducts stock, and records the payment.
     *
     * @param  array{channel: string, customer_name: ?string, items: array, payment: array}  $data
     */
    public function create(array $data, User $cashier, CashShift $shift): Order
    {
        return DB::transaction(function () use ($data, $cashier, $shift) {
            $lines = $this->buildLines($data['items']);
            $total = array_sum(array_column($lines, 'subtotal'));

            $order = Order::create([
                'branch_id' => $cashier->branch_id,
                'shift_id' => $shift->id,
                'user_id' => $cashier->id,
                'order_number' => $this->nextOrderNumber($cashier->branch_id),
                'channel' => $data['channel'],
                'customer_name' => $data['customer_name'] ?? null,
                'status' => OrderStatus::Paid,
                'total_amount' => $total,
                'paid_at' => now(),
            ]);

            foreach ($lines as $line) {
                /** @var Menu $menu */
                $menu = $line['menu'];

                $orderItem = $order->items()->create([
                    'menu_id' => $menu->id,
                    'menu_name' => $menu->name,
                    'unit_price' => $menu->price,
                    'quantity' => $line['quantity'],
                    'note' => $line['note'],
                    'subtotal' => $line['subtotal'],
                ]);

                foreach ($line['variants'] as $variant) {
                    $orderItem->variants()->create([
                        'variant_group_name' => $variant->variantGroup->name,
                        'variant_name' => $variant->name,
                        'price_adjustment' => $variant->price_adjustment,
                    ]);
                }

                if ($menu->tracksStock()) {
                    $this->menuService->adjustStock(
                        menu: $menu,
                        quantityChange: -$line['quantity'],
                        type: StockMovementType::Sale,
                        user: $cashier,
                        note: "Terjual via order {$order->order_number}",
                        orderItemId: $orderItem->id,
                    );
                }
            }

            $this->recordPayment($order, $data['payment'], $total);

            return $order->load(['items.variants', 'payment', 'cashier', 'branch']);
        });
    }

    public function void(Order $order, string $reason): Order
    {
        if ($order->status === OrderStatus::Void) {
            throw ValidationException::withMessages([
                'order' => 'Transaksi ini sudah dibatalkan sebelumnya.',
            ]);
        }

        return DB::transaction(function () use ($order, $reason) {
            foreach ($order->items as $item) {
                $menu = $item->menu;
                if ($menu && $menu->tracksStock()) {
                    $this->menuService->adjustStock(
                        menu: $menu,
                        quantityChange: $item->quantity,
                        type: StockMovementType::VoidReturn,
                        user: $order->cashier,
                        note: "Dikembalikan dari void order {$order->order_number}",
                        orderItemId: $item->id,
                    );
                }
            }

            $order->update([
                'status' => OrderStatus::Void,
                'void_reason' => $reason,
            ]);

            return $order->fresh(['items.variants', 'payment']);
        });
    }

    /**
     * Validate items against menu/variant master data and compute line totals.
     */
    private function buildLines(array $items): array
    {
        $lines = [];

        foreach ($items as $item) {
            $menu = Menu::with('variantGroups.variants')->findOrFail($item['menu_id']);

            if (! $menu->is_active) {
                throw ValidationException::withMessages([
                    'items' => "Menu \"{$menu->name}\" sedang tidak aktif.",
                ]);
            }

            $quantity = (int) $item['quantity'];

            if ($menu->tracksStock() && $menu->stock < $quantity) {
                throw ValidationException::withMessages([
                    'items' => "Stok \"{$menu->name}\" tidak cukup (sisa {$menu->stock}).",
                ]);
            }

            $selectedVariantIds = $item['variant_ids'] ?? [];
            $variants = MenuVariant::with('variantGroup')
                ->whereIn('id', $selectedVariantIds)
                ->get();

            foreach ($menu->variantGroups as $group) {
                if ($group->is_required && ! $variants->contains(fn ($v) => $v->variant_group_id === $group->id)) {
                    throw ValidationException::withMessages([
                        'items' => "Pilih salah satu opsi \"{$group->name}\" untuk menu \"{$menu->name}\".",
                    ]);
                }
            }

            foreach ($variants as $variant) {
                if ($variant->variantGroup->menu_id !== $menu->id) {
                    throw ValidationException::withMessages([
                        'items' => 'Varian yang dipilih tidak sesuai dengan menu.',
                    ]);
                }
            }

            $variantAdjustment = (float) $variants->sum('price_adjustment');
            $subtotal = ((float) $menu->price + $variantAdjustment) * $quantity;

            $lines[] = [
                'menu' => $menu,
                'quantity' => $quantity,
                'note' => $item['note'] ?? null,
                'variants' => $variants,
                'subtotal' => $subtotal,
            ];
        }

        return $lines;
    }

    private function recordPayment(Order $order, array $payment, float $total): void
    {
        $method = PaymentMethod::from($payment['method']);
        $receivedAmount = null;
        $changeAmount = null;

        if ($method === PaymentMethod::Cash) {
            $receivedAmount = (float) ($payment['received_amount'] ?? 0);

            if ($receivedAmount < $total) {
                throw ValidationException::withMessages([
                    'payment.received_amount' => 'Uang diterima kurang dari total tagihan.',
                ]);
            }

            $changeAmount = $receivedAmount - $total;
        }

        $order->payment()->create([
            'method' => $method,
            'amount' => $total,
            'received_amount' => $receivedAmount,
            'change_amount' => $changeAmount,
            'paid_at' => now(),
        ]);
    }

    private function nextOrderNumber(?int $branchId): string
    {
        $prefix = 'INV-'.now()->format('Ymd').'-';

        $sequence = Order::where('branch_id', $branchId)
            ->whereDate('created_at', today())
            ->count() + 1;

        do {
            $candidate = $prefix.str_pad((string) $sequence, 4, '0', STR_PAD_LEFT);
            $exists = Order::where('order_number', $candidate)->exists();
            $sequence++;
        } while ($exists);

        return $candidate;
    }
}
