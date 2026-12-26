<?php

namespace App\Http\Controllers\Api;

use App\Models\Category;
use App\Models\Earning;
use App\Models\Menu;
use App\Models\Order;
use App\Models\PackageTypePricing;
use App\Models\Product;
use App\Models\Service;
use App\Models\Setting;
use App\Models\User;
use App\Models\Vehicle;
use App\Support\Present;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

/** The vendor and driver sections of the app. */
class PartnerController extends ApiController
{
    // ---- vendor: shop ----

    public function vendorDetails(int $id, Request $r)
    {
        $v = $this->myVendor($r);
        abort_unless($v->id === $id, 403, 'This is not your shop');
        $from = now()->startOfWeek();
        $sales = Order::where('vendor_id', $v->id)->where('status', 'delivered')->where('created_at', '>=', $from)
            ->selectRaw('date(created_at) d, sum(total) t')->groupBy('d')->pluck('t', 'd');

        return [
            'vendor' => Present::vendor($v, true),
            // Key spelled the way the app reads it.
            'total_earnig' => (float) (Earning::where('vendor_id', $v->id)->value('amount') ?? 0),
            'total_orders' => $v->orders()->count(),
            'report' => collect(range(0, 6))->map(fn ($i) => ['date' => $from->copy()->addDays($i)->toDateString(), 'value' => (float) ($sales[$from->copy()->addDays($i)->toDateString()] ?? 0)]),
        ];
    }

    public function availability(int $id, Request $r)
    {
        $v = $this->myVendor($r);
        abort_unless($v->id === $id, 403, 'This is not your shop');
        $v->update(['is_open' => $r->has('is_open') ? $this->flag($r->input('is_open')) : ! $v->is_open]);

        return $this->ok($v->is_open ? 'Your shop is open' : 'Your shop is closed', ['vendor' => Present::vendor($v, true)]);
    }

    public function myVendors(Request $r)
    {
        return [Present::vendor($this->myVendor($r), true)];
    }

    public function switchVendor(Request $r)
    {
        $v = $this->myVendor($r);
        abort_unless((int) $r->input('vendor_id') === $v->id, 403, 'This is not your shop');

        return $this->ok('Vendor selected', ['vendor' => Present::vendor($v, true)]);
    }

    /** Drivers this shop may give an order to. */
    public function drivers(Request $r)
    {
        $v = $this->myVendor($r);
        abort_unless($r->query('role', 'driver') === 'driver', 403, 'Not allowed');
        $q = User::where('role', 'driver')->where('is_active', true)->where('is_online', true)
            ->where(fn ($q) => $q->whereNull('driver_type')->orWhere('driver_type', '!=', 'taxi'))
            ->where(fn ($q) => $q->whereNull('vendor_id')->orWhere('vendor_id', $v->id));

        return Present::page($q->paginate(100), fn ($u) => Present::publicUser($u));
    }

    public function documents(Request $r)
    {
        $r->validate(['documents' => 'required|array|max:10', 'documents.*' => 'file|mimes:jpg,jpeg,png,webp,pdf|max:8192']);
        abort_unless(in_array($r->user()->role, ['driver', 'manager'], true), 403, 'Not allowed');
        AuthController::storeDocuments($r, $r->user());

        return $this->ok('Documents sent for review');
    }

    // ---- vendor: products ----

    public function saveProduct(Request $r, ?int $id = null)
    {
        $v = $this->myVendor($r);
        $product = $id ? Product::where('vendor_id', $v->id)->findOrFail($id) : new Product(['vendor_id' => $v->id]);
        $need = $id ? 'sometimes|required' : 'required';
        $d = $r->validate([
            'name' => "{$need}|string|max:255", 'price' => "{$need}|numeric|min:0", 'description' => 'nullable|string',
            'discount_price' => 'nullable|numeric|min:0', 'capacity' => 'nullable', 'unit' => 'nullable|string|max:50', 'package_count' => 'nullable',
            'available_qty' => 'nullable|integer|min:0', 'photos.*' => 'image|max:8192',
        ]);
        $data = collect($d)->only(['name', 'price', 'description', 'discount_price', 'capacity', 'unit', 'package_count', 'available_qty'])->all();
        if (array_key_exists('discount_price', $data)) {
            $data['discount_price'] ??= 0;
        }
        foreach (['is_active', 'deliverable'] as $f) {
            if ($r->has($f)) {
                $data[$f] = $this->flag($r->input($f));
            }
        }
        if ($r->has('category_ids')) {
            $data['category_id'] = $this->category($v->vendor_type_id, $this->ids($r, 'category_ids'));
        }
        if ($r->has('sub_category_ids')) {
            $data['subcategory_id'] = $this->category($v->vendor_type_id, $this->ids($r, 'sub_category_ids'));
        }
        if ($photos = $this->images($r, 'products')) {
            $data['photos'] = $photos;
        }
        $product->fill($data)->save();
        if ($r->has('menu_ids')) {
            $product->menus()->sync(Menu::where('vendor_id', $v->id)->whereIn('id', $this->ids($r, 'menu_ids'))->pluck('id'));
        }
        if ($product->category_id) {
            $v->categories()->syncWithoutDetaching([$product->category_id]);
        }

        return $this->ok($id ? 'Product updated' : 'Product added', ['product' => Present::product(Present::productQuery(Product::query())->findOrFail($product->id), true)]);
    }

    public function deleteProduct(int $id, Request $r)
    {
        $p = Product::where('vendor_id', $this->myVendor($r)->id)->findOrFail($id);
        // Ordered products stay for the order history, just hidden from the shop.
        $p->orderProducts()->exists() ? $p->update(['is_active' => false]) : $p->delete();

        return $this->ok('Product removed');
    }

    // ---- vendor: services ----

    public function services(Request $r)
    {
        $q = Present::serviceQuery(Service::where('vendor_id', $this->myVendor($r)->id))
            ->when($r->query('keyword'), fn ($q, $k) => $q->where('name', 'like', "%{$k}%"))->latest('id');

        return $r->integer('page') > 0
            ? Present::page($q->paginate(self::PER_PAGE), fn ($s) => Present::service($s))
            : $q->get()->map(fn ($s) => Present::service($s));
    }

    public function showService(int $id, Request $r)
    {
        return Present::service(Present::serviceQuery(Service::where('vendor_id', $this->myVendor($r)->id))->findOrFail($id));
    }

    public function saveService(Request $r, ?int $id = null)
    {
        $v = $this->myVendor($r);
        $service = $id ? Service::where('vendor_id', $v->id)->findOrFail($id) : new Service(['vendor_id' => $v->id]);
        $need = $id ? 'sometimes|required' : 'required';
        $d = $r->validate([
            'name' => "{$need}|string|max:255", 'price' => "{$need}|numeric|min:0", 'category_id' => "{$need}|integer", 'subcategory_id' => 'nullable|integer',
            'description' => 'nullable|string', 'discount_price' => 'nullable|numeric|min:0', 'duration' => 'nullable|in:'.implode(',', $this->durations()), 'photos.*' => 'image|max:8192',
        ]);
        $data = collect($d)->except('photos')->filter(fn ($x, $k) => $x !== null || $k === 'description')->all();
        foreach (['category_id', 'subcategory_id'] as $f) {
            if (isset($data[$f])) {
                $data[$f] = $this->category($v->vendor_type_id, [$data[$f]]);
            }
        }
        abort_if(array_key_exists('category_id', $data) && ! $data['category_id'], 400, 'Please select a category');
        foreach (['is_active', 'location'] as $f) {
            if ($r->has($f)) {
                $data[$f] = $this->flag($r->input($f));
            }
        }
        if ($photos = $this->images($r, 'services')) {
            $data['photos'] = $photos;
        }
        $service->fill($data)->save();
        $v->categories()->syncWithoutDetaching([$service->category_id]);

        return $this->ok($id ? 'Service updated' : 'Service added', ['service' => Present::service(Present::serviceQuery(Service::query())->findOrFail($service->id))]);
    }

    public function deleteService(int $id, Request $r)
    {
        $s = Service::where('vendor_id', $this->myVendor($r)->id)->findOrFail($id);
        \App\Models\OrderService::where('service_id', $s->id)->exists() ? $s->update(['is_active' => false]) : $s->delete();

        return $this->ok('Service removed');
    }

    public function durations(): array
    {
        return ['fixed', 'hour', 'day', 'month', 'year'];
    }

    // ---- vendor: parcel prices ----

    public function pricings(Request $r)
    {
        return ['data' => PackageTypePricing::with('packageType')->where('vendor_id', $this->myVendor($r)->id)->get()->map(fn ($p) => Present::pricing($p))];
    }

    public function savePricing(Request $r, ?int $id = null)
    {
        $v = $this->myVendor($r);
        $need = $id ? 'sometimes|required' : 'required';
        $d = $r->validate([
            'package_type_id' => "{$need}|exists:package_types,id", 'max_booking_days' => 'nullable|integer|min:0|max:365',
            'base_price' => "{$need}|numeric|min:0", 'size_price' => "{$need}|numeric|min:0", 'distance_price' => "{$need}|numeric|min:0",
        ]);
        $d = array_filter($d, fn ($x) => $x !== null);
        foreach (['price_per_kg', 'price_per_km', 'field_required', 'is_active', 'auto_assignment'] as $tick) {
            if ($r->has($tick)) {
                $d[$tick] = $this->flag($r->input($tick));
            }
        }
        $p = $id ? PackageTypePricing::where('vendor_id', $v->id)->findOrFail($id) : new PackageTypePricing(['vendor_id' => $v->id]);
        $type = $d['package_type_id'] ?? $p->package_type_id;
        abort_if(PackageTypePricing::where('vendor_id', $v->id)->where('package_type_id', $type)->whereKeyNot($id ?? 0)->exists(), 400, 'You already have a price for this package type');
        $p->fill($d)->save();

        return $this->ok('Price saved', ['data' => Present::pricing($p->fresh('packageType'))]);
    }

    public function deletePricing(int $id, Request $r)
    {
        PackageTypePricing::where('vendor_id', $this->myVendor($r)->id)->findOrFail($id)->delete();

        return $this->ok('Price removed');
    }

    // ---- driver ----

    private function driver(Request $r): User
    {
        abort_unless($r->user()->role === 'driver', 403, 'Only drivers can do this');

        return $r->user();
    }

    public function vehicles(Request $r)
    {
        return $this->driver($r)->vehicles()->with(['carModel.carMake', 'vehicleType'])->get()->map(fn ($v) => Present::vehicle($v));
    }

    public function addVehicle(Request $r)
    {
        $u = $this->driver($r);
        $d = $r->validate(['car_model_id' => 'required|exists:car_models,id', 'vehicle_type_id' => 'required|exists:vehicle_types,id', 'reg_no' => 'required|string|max:50', 'color' => 'required|string|max:50', 'documents.*' => 'file|mimes:jpg,jpeg,png,webp,pdf|max:8192']);
        $auto = Setting::get('auto_approve_partners', '0') === '1';
        $v = $u->vehicles()->create(collect($d)->except('documents')->all() + ['verified' => $auto, 'is_active' => ! $u->vehicles()->exists()]);
        AuthController::storeDocuments($r, $u, $auto ? 'approved' : 'pending');

        return $this->ok('Vehicle added', ['vehicle' => Present::vehicle($v->fresh())]);
    }

    public function activateVehicle(int $id, Request $r)
    {
        $u = $this->driver($r);
        $v = $u->vehicles()->findOrFail($id);
        abort_unless($v->verified, 400, 'This vehicle is waiting for approval');
        abort_if($u->assignedOrders()->exists(), 400, 'Please finish your current order first');
        DB::transaction(function () use ($u, $v) {
            $u->vehicles()->update(['is_active' => false]);
            $v->update(['is_active' => true]);
        });

        return $this->ok('Vehicle selected', ['vehicle' => Present::vehicle($v->fresh())]);
    }

    public function switchType(Request $r)
    {
        $u = $this->driver($r);
        abort_unless(Setting::get('driver_type_switch', '0') === '1', 400, 'Changing driver type is turned off');
        abort_if($u->assignedOrders()->exists(), 400, 'Please finish your current order first');
        $taxi = $this->flag($r->input('is_taxi'));
        abort_if($taxi && ! $u->activeVehicle, 400, 'Please add a vehicle first');
        $u->update(['driver_type' => $taxi ? 'taxi' : 'regular']);

        return $this->ok('Driver type changed', ['user' => Present::user($u->fresh()), 'vehicle' => $u->activeVehicle ? Present::vehicle($u->activeVehicle) : null]);
    }

    // ---- helpers ----

    private function ids(Request $r, string $key): array
    {
        $v = $r->input($key);
        $v = is_string($v) ? (json_decode($v, true) ?? explode(',', $v)) : $v;

        return array_values(array_filter(array_map('intval', (array) $v)));
    }

    /** First id that really belongs to this mini app. */
    private function category(int $vendorTypeId, array $ids): ?int
    {
        return $ids ? Category::where('vendor_type_id', $vendorTypeId)->whereIn('id', $ids)->value('id') : null;
    }
}
