<?php

namespace App\Enums;

enum OrderChannel: string
{
    case DineIn = 'dine_in';
    case Takeaway = 'takeaway';
    case GoFood = 'gofood';
    case GrabFood = 'grabfood';
    case ShopeeFood = 'shopeefood';
    case Whatsapp = 'whatsapp';

    /**
     * Online channels are settled by the platform itself, so the cashier
     * doesn't pick a payment method — the order is auto-marked as paid
     * via digital wallet at creation time.
     */
    public function isOnline(): bool
    {
        return match ($this) {
            self::GoFood, self::GrabFood, self::ShopeeFood, self::Whatsapp => true,
            default => false,
        };
    }
}
