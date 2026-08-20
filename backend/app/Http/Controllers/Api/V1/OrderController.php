<?php

namespace App\Http\Controllers\Api\V1;

use App\Enums\OrderChannel;
use App\Enums\UserRole;
use App\Http\Controllers\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Requests\Order\StoreOrderRequest;
use App\Http\Requests\Order\VoidOrderRequest;
use App\Http\Resources\OrderResource;
use App\Models\Order;
use App\Services\OrderService;
use App\Services\ShiftService;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;

class OrderController extends Controller
{
    use ApiResponses;

    public function __construct(
        private readonly OrderService $orderService,
        private readonly ShiftService $shiftService,
    ) {
    }

    public function index(Request $request)
    {
        $query = Order::query()->with(['cashier', 'items.variants', 'payment'])->orderByDesc('created_at');

        if ($request->user()->role !== UserRole::Owner) {
            $query->where('user_id', $request->user()->id);
        }

        if ($request->filled('channel')) {
            $query->where('channel', $request->string('channel'));
        }

        if ($request->filled('status')) {
            $query->where('status', $request->string('status'));
        }

        if ($request->boolean('is_online')) {
            $query->whereIn('channel', array_map(
                fn (OrderChannel $c) => $c->value,
                array_filter(OrderChannel::cases(), fn (OrderChannel $c) => $c->isOnline()),
            ));
        }

        if ($request->filled('date_from')) {
            $query->whereDate('created_at', '>=', $request->date('date_from'));
        }

        if ($request->filled('date_to')) {
            $query->whereDate('created_at', '<=', $request->date('date_to'));
        }

        return $this->success(OrderResource::collection($query->paginate(100)));
    }

    public function show(Order $order)
    {
        $order->load(['items.variants', 'payment', 'cashier']);

        return $this->success(new OrderResource($order));
    }

    public function store(StoreOrderRequest $request)
    {
        $shift = $this->shiftService->current($request->user());

        if (! $shift) {
            throw ValidationException::withMessages([
                'shift' => 'Anda harus membuka kasir terlebih dahulu sebelum bertransaksi.',
            ]);
        }

        $order = $this->orderService->create($request->validated(), $request->user(), $shift);

        return $this->success(new OrderResource($order), 'Transaksi berhasil disimpan.', 201);
    }

    public function receipt(Order $order)
    {
        $order->load(['items.variants', 'payment', 'cashier', 'branch']);

        return $this->success(new OrderResource($order));
    }

    public function void(VoidOrderRequest $request, Order $order)
    {
        $order = $this->orderService->void($order, $request->validated()['reason']);

        return $this->success(new OrderResource($order), 'Transaksi berhasil dibatalkan.');
    }
}
