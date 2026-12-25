<?php

namespace App\Http\Controllers\Api;

use App\Models\CarModel;
use App\Models\Otp;
use App\Models\Setting;
use App\Models\User;
use App\Models\Vendor;
use App\Models\VendorType;
use App\Services\Firebase;
use App\Services\Sms;
use App\Support\Present;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;

class AuthController extends ApiController
{
    public function __construct(private Firebase $firebase) {}

    public function login(Request $r)
    {
        $d = $r->validate(['email' => 'required|string', 'password' => 'required|string', 'role' => 'nullable|string']);
        $user = User::where('email', $d['email'])->orWhere('phone', $d['email'])->first();
        abort_unless($user && Hash::check($d['password'], $user->password), 401, 'Email or password is incorrect');
        abort_if(filled($d['role'] ?? null) && $user->role !== $d['role'], 401, 'This account can not sign in here');

        return $this->session($user, $r);
    }

    public function register(Request $r)
    {
        $d = $r->validate($this->person() + ['code' => 'nullable|string']);
        if (Setting::get('otp_gateway') === 'sms') {
            // The app proves the phone with otp/verify just before this.
            abort_unless(Otp::where('phone', $this->phone($d['phone']))->whereNotNull('verified_at')->where('expires_at', '>', now())->delete(), 400, 'Please confirm your phone number first');
        }
        $user = User::create([
            'name' => $d['name'], 'email' => Str::lower($d['email']), 'phone' => $d['phone'], 'password' => $d['password'],
            'country_code' => $d['country_code'] ?? null, 'role' => 'client', 'referred_by' => $this->referrer($d['code'] ?? null),
        ]);

        return $this->session($user, $r, 'Account created successfully');
    }

    public function registerDriver(Request $r)
    {
        $d = $r->validate($this->person() + $this->documentRules() + [
            'referal_code' => 'nullable|string',
            'driver_type' => 'nullable|in:regular,taxi',
            'reg_no' => 'required_if:driver_type,taxi|nullable|string|max:50',
            'color' => 'required_if:driver_type,taxi|nullable|string|max:50',
            'car_model_id' => 'required_if:driver_type,taxi|nullable|exists:car_models,id',
            'vehicle_type_id' => 'required_if:driver_type,taxi|nullable|exists:vehicle_types,id',
        ]);
        $auto = $this->autoApprove();
        DB::transaction(function () use ($d, $r, $auto) {
            $user = User::create([
                'name' => $d['name'], 'email' => Str::lower($d['email']), 'phone' => $d['phone'], 'password' => $d['password'],
                'role' => 'driver', 'driver_type' => $d['driver_type'] ?? 'regular', 'is_active' => $auto,
                'referred_by' => $this->referrer($d['referal_code'] ?? null),
            ]);
            if (($d['driver_type'] ?? null) === 'taxi') {
                $user->vehicles()->create([
                    'car_model_id' => $d['car_model_id'], 'vehicle_type_id' => $d['vehicle_type_id'],
                    'reg_no' => $d['reg_no'], 'color' => $d['color'], 'is_active' => true, 'verified' => $auto,
                ]);
            }
            $this->storeDocuments($r, $user, $auto ? 'approved' : 'pending');
        });

        return $this->ok($this->partnerMessage($auto));
    }

    public function registerVendor(Request $r)
    {
        $d = $r->validate($this->person() + $this->documentRules() + [
            'vendor_name' => 'required|string|max:255',
            'vendor_email' => 'required|email|max:255',
            'vendor_phone' => 'required|string|max:30',
            'vendor_type_id' => ['required', Rule::exists('vendor_types', 'id')->where('is_active', true)],
            'address' => 'nullable|string|max:255',
            'latitude' => 'nullable|numeric|between:-90,90',
            'longitude' => 'nullable|numeric|between:-180,180',
        ]);
        $auto = $this->autoApprove();
        DB::transaction(function () use ($d, $r, $auto) {
            $vendor = Vendor::create([
                'vendor_type_id' => $d['vendor_type_id'], 'name' => $d['vendor_name'], 'email' => $d['vendor_email'], 'phone' => $d['vendor_phone'],
                'address' => $d['address'] ?? '', 'latitude' => $d['latitude'] ?? 0, 'longitude' => $d['longitude'] ?? 0,
                'commission' => (float) Setting::get('vendor_commission', 10), 'is_active' => $auto,
            ]);
            $user = User::create([
                'name' => $d['name'], 'email' => Str::lower($d['email']), 'phone' => $d['phone'], 'password' => $d['password'],
                'role' => 'manager', 'vendor_id' => $vendor->id, 'is_active' => $auto,
            ]);
            $this->storeDocuments($r, $user, $auto ? 'approved' : 'pending');
        });

        return $this->ok($this->partnerMessage($auto));
    }

    /** The doctor form reads success = 1 or 0 from a 200 answer, also when something is wrong. */
    public function registerDoctor(Request $r)
    {
        $v = validator($r->all(), $this->person() + ['profile_pic' => 'nullable|string|max:8000000']);
        if ($v->fails()) {
            return ['success' => 0, 'message' => $v->errors()->first()];
        }
        $d = $v->validated();
        $photo = base64_decode($d['profile_pic'] ?? '', true) ?: '';
        $ext = [IMAGETYPE_JPEG => 'jpg', IMAGETYPE_PNG => 'png', IMAGETYPE_WEBP => 'webp'][@getimagesizefromstring($photo)[2] ?? 0] ?? null;
        $path = null;
        if ($ext) {
            Storage::disk('public')->put($path = 'users/'.Str::uuid().'.'.$ext, $photo);
        }
        $this->professional('doctor', $d['name'], $d, $path);

        return ['success' => 1, 'message' => $this->partnerMessage($this->autoApprove())];
    }

    public function registerLawyer(Request $r)
    {
        $person = $this->person();
        unset($person['name']);
        $d = $r->validate($person + ['first_name' => 'required|string|max:120', 'last_name' => 'nullable|string|max:120']);
        $user = $this->professional('lawyer', trim($d['first_name'].' '.($d['last_name'] ?? '')), $d);

        return $this->ok($this->partnerMessage($this->autoApprove()), ['success' => true, 'data' => Present::publicUser($user)]);
    }

    /** Asked before the doctor form is sent, when nobody is signed in yet. The phone's token is saved at login. */
    public function saveToken()
    {
        return ['success' => 1];
    }

    private function professional(string $type, string $name, array $d, ?string $photo = null): User
    {
        return User::create([
            'name' => $name, 'email' => Str::lower($d['email']), 'phone' => $d['phone'], 'password' => $d['password'],
            'role' => 'client', 'type' => $type, 'photo' => $photo, 'is_active' => $this->autoApprove(),
        ])->refresh();
    }

    public function logout(Request $r)
    {
        $r->user()->currentAccessToken()->delete();

        return $this->ok('Logged out');
    }

    public function verifyPhone(Request $r)
    {
        $d = $r->validate(['phone' => 'required|string']);
        $user = $this->byPhone($d['phone']);
        abort_unless($user, 400, 'There is no account with this phone number');

        return $this->ok('Account found', ['phone' => $user->phone]);
    }

    public function sendOtp(Request $r, Sms $sms)
    {
        $d = $r->validate(['phone' => 'required|string|max:30', 'is_login' => 'nullable']);
        $phone = $this->phone($d['phone']);
        abort_if($this->flag($r->input('is_login')) && ! $this->byPhone($phone), 400, 'There is no account with this phone number');

        $code = (string) random_int(100000, 999999);
        Otp::where('phone', $phone)->delete();
        Otp::create(['phone' => $phone, 'code' => Hash::make($code), 'expires_at' => now()->addMinutes(10)]);
        $sms->send($phone, Setting::get('app_name', 'Super App').": your code is {$code}");

        return $this->ok('Code sent successfully');
    }

    public function verifyOtp(Request $r)
    {
        $d = $r->validate(['phone' => 'required|string', 'code' => 'required|string', 'is_login' => 'nullable']);
        $phone = $this->phone($d['phone']);
        $otp = Otp::where('phone', $phone)->whereNull('verified_at')->where('expires_at', '>', now())->latest('id')->first();
        abort_if(! $otp || $otp->attempts >= 5, 400, 'Code has expired, please request a new one');
        $otp->increment('attempts');
        abort_unless(Hash::check($d['code'], $otp->code), 400, 'Invalid code');

        if ($this->flag($r->input('is_login'))) {
            $otp->delete();
            $user = $this->byPhone($phone);
            abort_unless($user, 400, 'There is no account with this phone number');

            return $this->session($user, $r);
        }
        $token = Str::random(60);
        $otp->update(['verified_at' => now(), 'verification_token' => hash('sha256', $token)]);

        return $this->ok('Phone verified', ['token' => $token]);
    }

    /** Email comes from the verified Google or Apple token, never from the request. */
    public function social(Request $r)
    {
        // The app calls the field firebase_id_token; it holds Google's or Apple's own token.
        $d = $r->validate(['firebase_id_token' => 'required|string', 'provider' => 'nullable|string', 'nonce' => 'nullable|string']);
        $claims = match ($d['provider'] ?? 'google') {
            'google' => $this->firebase->verifyGoogleToken($d['firebase_id_token']),
            'apple' => $this->firebase->verifyAppleToken($d['firebase_id_token'], $d['nonce'] ?? null),
            default => null,
        };
        abort_unless($claims && filled($claims['email'] ?? null) && ($claims['email_verified'] ?? false), 400, 'Social sign in failed');
        $user = User::where('email', Str::lower($claims['email']))->first();
        abort_unless($user, 401, 'Please create an account first');

        return $this->session($user, $r);
    }

    public function qrLogin()
    {
        abort(400, 'QR code login is turned off');
    }

    public function resetPassword(Request $r)
    {
        $d = $r->validate(['phone' => 'required|string', 'password' => 'required|string|min:6', 'verification_token' => 'required|string']);
        $phone = $this->phone($d['phone']);
        $proved = Otp::where('phone', $phone)->where('verification_token', hash('sha256', $d['verification_token']))->where('expires_at', '>', now())->delete() > 0;
        abort_unless($proved, 400, 'Phone verification failed');
        $user = $this->byPhone($phone);
        abort_unless($user, 400, 'There is no account with this phone number');
        $user->update(['password' => $d['password']]);
        $user->tokens()->delete();

        return $this->ok('Password updated, please sign in');
    }

    public function me(Request $r)
    {
        return Present::user($r->user());
    }

    public function updateProfile(Request $r)
    {
        $u = $r->user();
        $d = $r->validate([
            'name' => 'nullable|string|max:255',
            'email' => ['nullable', 'email', 'max:255', Rule::unique('users')->ignore($u->id)],
            'phone' => ['nullable', 'string', 'max:30', Rule::unique('users')->ignore($u->id)],
            'country_code' => 'nullable|string|max:5',
            'photo' => 'nullable|image|max:8192',
        ]);
        $data = collect($d)->only(['name', 'email', 'phone', 'country_code'])->filter(fn ($v) => filled($v))->all();
        if ($r->filled('is_online') && $u->role === 'driver') {
            $data['is_online'] = $this->flag($r->input('is_online'));
        }
        if ($r->hasFile('photo')) {
            $data['photo'] = $r->file('photo')->store('users', 'public');
        }
        $u->update($data);

        return $this->ok('Profile updated', ['user' => Present::user($u->fresh())]);
    }

    public function updatePassword(Request $r)
    {
        $d = $r->validate(['password' => 'required|string', 'new_password' => 'required|string|min:6|confirmed']);
        $u = $r->user();
        abort_unless(Hash::check($d['password'], $u->password), 400, 'Current password is incorrect');
        $u->update(['password' => $d['new_password']]);
        $u->tokens()->whereKeyNot($u->currentAccessToken()->getKey())->delete();

        return $this->ok('Password updated');
    }

    public function deleteAccount(Request $r)
    {
        $d = $r->validate(['password' => 'required|string', 'reason' => 'nullable|string|max:255']);
        $u = $r->user();
        abort_unless(Hash::check($d['password'], $u->password), 400, 'Password is incorrect');
        abort_if($u->assignedOrders()->exists(), 400, 'Please finish your assigned orders first');
        DB::transaction(function () use ($u, $d) {
            $u->tokens()->delete();
            // Orders keep their history; the personal details do not stay.
            $u->update(['name' => 'Deleted user', 'email' => "deleted-{$u->id}@deleted.invalid", 'phone' => null, 'photo' => null, 'device_token' => null, 'is_active' => false, 'is_online' => false, 'deletion_reason' => $d['reason'] ?? null]);
            $u->delete();
        });

        return $this->ok('Account deleted');
    }

    public function syncToken(Request $r)
    {
        $r->user()->update(['device_token' => $this->deviceToken($r)]);

        return $this->ok('Token saved');
    }

    /** The login answer the app expects, for every role. */
    private function session(User $user, Request $r, string $message = 'Login successful')
    {
        $user->refresh();
        abort_if($user->role === 'admin', 401, 'Please use the admin panel');
        abort_unless($user->is_active, 401, 'Your account is waiting for approval or has been turned off');
        if ($token = $this->deviceToken($r)) {
            $user->update(['device_token' => $token]);
        }
        $vehicle = $user->role === 'driver' ? $user->activeVehicle : null;

        return $this->ok($message, [
            'type' => $user->role,
            'token' => $user->createToken('app')->plainTextToken,
            'user' => Present::user($user),
            'vendor' => $user->role === 'manager' && $user->vendor ? Present::vendor($user->vendor, true) : null,
            'vehicle' => $vehicle ? Present::vehicle($vehicle) : null,
        ]);
    }

    private function deviceToken(Request $r): ?string
    {
        $t = $r->input('tokens');

        return is_string($t) ? $t : (is_array($t) ? (string) (reset($t) ?: '') : null);
    }

    private function person(): array
    {
        return [
            'name' => 'required|string|max:255',
            'email' => 'required|email|max:255|unique:users,email',
            'phone' => 'required|string|max:30|unique:users,phone',
            'country_code' => 'nullable|string|max:5',
            'password' => 'required|string|min:6',
        ];
    }

    private function documentRules(): array
    {
        return ['documents' => 'nullable|array|max:10', 'documents.*' => 'file|mimes:jpg,jpeg,png,webp,pdf|max:8192'];
    }

    /** Identity papers: private disk, only the admin panel can open them. */
    public static function storeDocuments(Request $r, User $user, string $status = 'pending'): void
    {
        foreach ($r->file('documents', []) as $file) {
            $user->documents()->create(['path' => $file->store("documents/{$user->id}", 'local'), 'status' => $status]);
        }
    }

    private function autoApprove(): bool
    {
        return Setting::get('auto_approve_partners', '0') === '1';
    }

    private function partnerMessage(bool $auto): string
    {
        return $auto ? 'Account created, you can sign in now' : 'Account created. You can sign in once it has been approved';
    }

    private function referrer(?string $code): ?int
    {
        return filled($code) ? User::where('code', $code)->value('id') : null;
    }

    private function phone(string $p): string
    {
        return '+'.preg_replace('/\D/', '', $p);
    }

    private function byPhone(string $p): ?User
    {
        return User::where('phone', $this->phone($p))->first();
    }
}
