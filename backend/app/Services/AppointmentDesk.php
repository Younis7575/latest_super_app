<?php

namespace App\Services;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\DB;

/**
 * Times, booking and money for doctor and lawyer appointments.
 * Works on DocDoctor/DocAppointment and ConLawyer/ConAppointment, which share these columns:
 * date, start_min, end_min, status, fee, is_paid, settled, slot_key.
 */
class AppointmentDesk
{
    public function __construct(private WalletService $wallet) {}

    /** "9:30 PM" or "21:30" to minutes after midnight. */
    public static function minutes(?string $time): ?int
    {
        if (! preg_match('/^(\d{1,2}):(\d{2})(?::\d{2})?[\s\x{202F}]*([AP]M)?$/iu', trim((string) $time), $m) || $m[1] > 23 || $m[2] > 59) {
            return null;
        }
        $hour = (int) $m[1];
        if ($half = strtoupper($m[3] ?? '')) {
            if ($hour < 1 || $hour > 12) {
                return null;
            }
            $hour = $hour % 12 + ($half === 'PM' ? 12 : 0);
        }

        return $hour * 60 + (int) $m[2];
    }

    /** 570 to "09:30". */
    public static function clock(int $minutes): string
    {
        return sprintf('%02d:%02d', intdiv($minutes, 60), $minutes % 60);
    }

    /** 570 to "09:30 AM". */
    public static function label(int $minutes): string
    {
        return gmdate('h:i A', $minutes * 60);
    }

    /** Start minutes of every slot that fits between two times. */
    public static function cut(string $start, string $end, int $length): array
    {
        $from = self::minutes($start);
        $to = self::minutes($end);

        return $length >= 5 && $from !== null && $to !== null && $to - $from >= $length ? range($from, $to - $length, $length) : [];
    }

    /** Every start must be before its end, and no two may overlap. */
    public static function clash(array $ranges): bool
    {
        usort($ranges, fn ($a, $b) => $a[0] <=> $b[0]);
        foreach ($ranges as $i => [$from, $to]) {
            if ($from >= $to || ($i > 0 && $from < $ranges[$i - 1][1])) {
                return true;
            }
        }

        return false;
    }

    /** Busy [start, end] pairs of a doctor or lawyer on a day. */
    public function busy(Model $person, string $date): array
    {
        return $person->appointments()->where('date', $date)->whereNotNull('slot_key')->get(['start_min', 'end_min'])->map(fn ($a) => [$a->start_min, $a->end_min])->all();
    }

    public static function taken(array $busy, string $date, int $start, int $end): bool
    {
        $past = $date < now()->toDateString() || ($date === now()->toDateString() && $start <= now()->hour * 60 + now()->minute);

        return $past || array_any($busy, fn ($b) => $start < $b[1] && $end > $b[0]);
    }

    /** The person's row is locked, so two customers cannot take the same time. */
    public function reserve(Model $person, string $date, int $start, int $end, array $data): Model
    {
        return DB::transaction(function () use ($person, $date, $start, $end, $data) {
            $person->newQuery()->whereKey($person->getKey())->lockForUpdate()->first();
            abort_if(self::taken($this->busy($person, $date), $date, $start, $end), 409, 'This time has just been taken. Please choose another one');

            return $person->appointments()->create($data + ['date' => $date, 'start_min' => $start, 'end_min' => $end, 'slot_key' => $person->getKey().'|'.$date.'|'.$start]);
        });
    }

    /** Take the fee from the customer's wallet. */
    public function pay(Model $appointment, string $reason): void
    {
        DB::transaction(function () use ($appointment, $reason) {
            $a = $appointment->newQuery()->whereKey($appointment->getKey())->lockForUpdate()->firstOrFail();
            abort_if($a->is_paid || $a->settled, 409, 'This appointment is already paid');
            abort_unless($a->status === $a::NEW, 409, 'This appointment is no longer open');
            if ($a->fee > 0) {
                $this->wallet->debit($a->customer, $a->fee, $reason);
            }
            $a->update(['is_paid' => true]);
        });
        $appointment->refresh();
    }

    /**
     * Change the status if it still is one of $from. Money held for the visit goes to the
     * doctor or lawyer when it is completed, and back to the customer when it does not happen.
     */
    public function move(Model $appointment, array $from, int $to, array $extra = []): void
    {
        DB::transaction(function () use ($appointment, $from, $to, $extra) {
            $a = $appointment->newQuery()->whereKey($appointment->getKey())->lockForUpdate()->firstOrFail();
            abort_unless(in_array($a->status, $from, true), 409, 'This appointment can no longer be changed this way');
            $freed = in_array($to, $a::FREED, true);
            $data = ['status' => $to] + $extra + ($freed ? ['slot_key' => null] : []);
            if ($a->is_paid && ! $a->settled && ($freed || $to === $a::COMPLETED)) {
                if ($a->fee > 0) {
                    $freed ? $this->wallet->credit($a->customer, $a->fee, "Refund, appointment #{$a->id}") : $this->wallet->credit($a->expert(), $a->fee, "Appointment #{$a->id}");
                }
                $data['settled'] = $freed ? 'refunded' : 'paid_out';
            }
            $a->update($data);
        });
        $appointment->refresh();
    }
}
