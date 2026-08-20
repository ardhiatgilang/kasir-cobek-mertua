<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Resources\CashShiftResource;
use App\Services\ReportService;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;

class ReportController extends Controller
{
    use ApiResponses;

    public function __construct(private readonly ReportService $reportService)
    {
    }

    public function dashboardSummary()
    {
        return $this->success($this->reportService->dashboardSummary());
    }

    public function ownerDashboard(Request $request)
    {
        $period = $request->string('period', 'today')->value();
        $period = in_array($period, ['today', 'month'], true) ? $period : 'today';
        $date = $request->filled('date') ? Carbon::parse($request->string('date')) : null;

        return $this->success($this->reportService->ownerDashboard($period, $date));
    }

    public function sales(Request $request)
    {
        [$from, $to] = $this->resolveRange($request);
        $groupBy = $request->string('group_by', 'day')->value();

        return $this->success($this->reportService->sales($from, $to, $groupBy));
    }

    public function bestSellers(Request $request)
    {
        [$from, $to] = $this->resolveRange($request);
        $limit = (int) $request->integer('limit', 10);

        return $this->success($this->reportService->bestSellers($from, $to, $limit));
    }

    public function byChannel(Request $request)
    {
        [$from, $to] = $this->resolveRange($request);

        return $this->success($this->reportService->byChannel($from, $to));
    }

    public function shifts(Request $request)
    {
        [$from, $to] = $this->resolveRange($request);

        return $this->success(CashShiftResource::collection($this->reportService->shifts($from, $to)));
    }

    private function resolveRange(Request $request): array
    {
        $from = $request->filled('date_from')
            ? Carbon::parse($request->string('date_from'))->startOfDay()
            : now()->startOfMonth();

        $to = $request->filled('date_to')
            ? Carbon::parse($request->string('date_to'))->endOfDay()
            : now()->endOfDay();

        return [$from, $to];
    }
}
