<?php

namespace App\Filament\Widgets;

use App\Models\Order;
use App\Models\Payout;
use App\Models\Setting;
use App\Models\User;
use App\Models\Vendor;
use App\Models\VendorType;
use Filament\Widgets\StatsOverviewWidget;
use Filament\Widgets\StatsOverviewWidget\Stat;

class Overview extends StatsOverviewWidget
{
    protected function getStats(): array
    {
        $money = fn ($x) => Setting::get('currency', '$').' '.number_format((float) $x, 2);
        $done = Order::where('status', 'delivered');

        return [
            Stat::make('Orders today', Order::whereDate('created_at', today())->count())->description(Order::whereNotIn('status', Order::FINAL)->count().' still open'),
            Stat::make('Sales', $money((clone $done)->sum('total')))->description('Your commission: '.$money((clone $done)->sum('commission'))),
            Stat::make('Customers', User::where('role', 'client')->count()),
            Stat::make('Drivers', User::where('role', 'driver')->count())->description(User::where('role', 'driver')->where('is_online', true)->count().' online'),
            Stat::make('Vendors', Vendor::count())->description(Vendor::where('is_active', false)->count().' waiting for approval'),
            Stat::make('Mini apps on', VendorType::where('is_active', true)->count().' of '.VendorType::count())->description(Payout::where('status', 'pending')->count().' payout requests waiting'),
        ];
    }
}
