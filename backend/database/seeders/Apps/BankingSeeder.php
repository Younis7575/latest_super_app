<?php

namespace Database\Seeders\Apps;

use App\Models\BankingRequest;
use App\Models\User;
use App\Services\WalletService;
use Illuminate\Database\Seeder;

/** Made-up bank activity for the demo customer. Adds up to zero, so balances stay as they were. */
class BankingSeeder extends Seeder
{
    public function run(WalletService $wallet): void
    {
        $customer = User::where('email', 'customer@superapp.test')->first();
        $driver = User::where('email', 'driver@gmail.com')->first();
        if (! $customer || ! $driver || BankingRequest::exists()) {
            return;
        }
        BankingRequest::open($customer, 'deposit', 20, 'Bank transfer', 'Receipt 1001')->review(true);
        foreach ([[$customer, $driver], [$driver, $customer]] as [$from, $to]) {
            $wallet->debit($from, 15, "Transfer to {$to->name}");
            $wallet->credit($to, 15, "Transfer from {$from->name}");
        }
        BankingRequest::open($customer, 'withdrawal', 20, 'Bank transfer', 'Demo Bank 0001')->review(true);
        BankingRequest::open($customer, 'deposit', 50, 'Cash at branch', 'Receipt 1002');
    }
}
