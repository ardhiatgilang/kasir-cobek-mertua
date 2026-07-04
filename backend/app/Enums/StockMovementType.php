<?php

namespace App\Enums;

enum StockMovementType: string
{
    case Initial = 'initial';
    case Refill = 'refill';
    case Sale = 'sale';
    case Adjustment = 'adjustment';
    case VoidReturn = 'void_return';
}
