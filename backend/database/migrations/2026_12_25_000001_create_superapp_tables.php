<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('settings', function (Blueprint $t) {
            $t->id();
            $t->string('group')->default('app');
            $t->string('key')->unique();
            $t->string('label');
            $t->text('value')->nullable();
            $t->string('help')->nullable();
            $t->timestamps();
        });
        // The mini apps on the home screen. `slug` decides which Flutter module opens.
        Schema::create('vendor_types', function (Blueprint $t) {
            $t->id();
            $t->string('name');
            $t->string('description')->nullable();
            $t->string('slug')->unique();
            $t->string('color', 7)->default('#212121');
            $t->string('logo')->nullable();
            $t->boolean('has_banners')->default(false);
            $t->boolean('is_active')->default(true);
            $t->unsignedInteger('sort')->default(0);
            $t->timestamps();
        });
        Schema::create('categories', function (Blueprint $t) {
            $t->id();
            $t->foreignId('vendor_type_id')->constrained()->cascadeOnDelete();
            $t->foreignId('parent_id')->nullable()->constrained('categories')->cascadeOnDelete();
            $t->string('name');
            $t->string('photo')->nullable();
            $t->string('color', 7)->default('#212121');
            $t->boolean('is_active')->default(true);
            $t->unsignedInteger('sort')->default(0);
            $t->timestamps();
        });
        Schema::create('vendors', function (Blueprint $t) {
            $t->id();
            $t->foreignId('vendor_type_id')->constrained()->restrictOnDelete();
            $t->string('name');
            $t->text('description')->nullable();
            $t->string('phone')->nullable();
            $t->string('email')->nullable();
            $t->string('address')->nullable();
            $t->decimal('latitude', 10, 7)->nullable();
            $t->decimal('longitude', 10, 7)->nullable();
            $t->string('logo')->nullable();
            $t->string('feature_image')->nullable();
            $t->decimal('base_delivery_fee', 12, 2)->default(0);
            $t->decimal('delivery_fee', 12, 2)->default(0);
            $t->boolean('charge_per_km')->default(false);
            $t->decimal('delivery_range', 10, 2)->default(50);
            $t->decimal('tax', 5, 2)->default(0);
            $t->decimal('commission', 5, 2)->default(0);
            $t->decimal('min_order', 12, 2)->nullable();
            $t->decimal('max_order', 12, 2)->nullable();
            $t->boolean('pickup')->default(true);
            $t->boolean('delivery')->default(true);
            $t->boolean('is_open')->default(true);
            $t->boolean('allow_schedule_order')->default(false);
            $t->string('prepare_time')->nullable();
            $t->string('delivery_time')->nullable();
            $t->boolean('featured')->default(false);
            $t->boolean('is_active')->default(false);
            $t->timestamps();
        });
        Schema::table('users', function (Blueprint $t) {
            $t->string('phone')->nullable()->unique()->after('email');
            $t->string('country_code', 5)->nullable();
            $t->string('role')->default('client')->index();
            $t->string('type')->nullable();
            $t->foreignId('vendor_id')->nullable()->constrained()->nullOnDelete();
            $t->string('code')->nullable()->unique();
            $t->foreignId('referred_by')->nullable()->constrained('users')->nullOnDelete();
            $t->string('photo')->nullable();
            $t->string('driver_type')->nullable();
            $t->boolean('is_online')->default(false);
            $t->boolean('is_active')->default(true);
            $t->text('device_token')->nullable();
            $t->string('deletion_reason')->nullable();
            $t->softDeletes();
        });
        Schema::create('otps', function (Blueprint $t) {
            $t->id();
            $t->string('phone')->index();
            $t->string('code');
            $t->string('verification_token')->nullable();
            $t->unsignedTinyInteger('attempts')->default(0);
            $t->timestamp('verified_at')->nullable();
            $t->timestamp('expires_at');
            $t->timestamps();
        });
        Schema::create('partner_documents', function (Blueprint $t) {
            $t->id();
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->string('path');
            $t->string('status')->default('pending');
            $t->timestamps();
        });
        Schema::create('onboardings', function (Blueprint $t) {
            $t->id();
            $t->string('title');
            $t->text('description')->nullable();
            $t->string('photo')->nullable();
            $t->string('type')->default('customer');
            $t->boolean('is_active')->default(true);
            $t->unsignedInteger('sort')->default(0);
            $t->timestamps();
        });
        Schema::create('faqs', function (Blueprint $t) {
            $t->id();
            $t->string('title');
            $t->text('body');
            $t->string('type')->default('customer');
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('pages', function (Blueprint $t) {
            $t->id();
            $t->string('slug')->unique();
            $t->string('title');
            $t->longText('body')->nullable();
            $t->timestamps();
        });
        Schema::create('cancellation_reasons', function (Blueprint $t) {
            $t->id();
            $t->string('reason');
            $t->string('type')->default('order');
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('banners', function (Blueprint $t) {
            $t->id();
            $t->string('name');
            $t->string('link')->nullable();
            $t->string('photo')->nullable();
            $t->foreignId('vendor_type_id')->nullable()->constrained()->cascadeOnDelete();
            $t->foreignId('category_id')->nullable()->constrained()->nullOnDelete();
            $t->foreignId('vendor_id')->nullable()->constrained()->nullOnDelete();
            $t->boolean('featured')->default(true);
            $t->boolean('is_active')->default(true);
            $t->unsignedInteger('sort')->default(0);
            $t->timestamps();
        });
        Schema::create('category_vendor', function (Blueprint $t) {
            $t->foreignId('category_id')->constrained()->cascadeOnDelete();
            $t->foreignId('vendor_id')->constrained()->cascadeOnDelete();
            $t->primary(['category_id', 'vendor_id']);
        });
        Schema::create('menus', function (Blueprint $t) {
            $t->id();
            $t->foreignId('vendor_id')->constrained()->cascadeOnDelete();
            $t->string('name');
            $t->string('photo')->nullable();
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('products', function (Blueprint $t) {
            $t->id();
            $t->foreignId('vendor_id')->constrained()->cascadeOnDelete();
            $t->foreignId('category_id')->nullable()->constrained()->nullOnDelete();
            $t->foreignId('subcategory_id')->nullable()->constrained('categories')->nullOnDelete();
            $t->string('name');
            $t->string('barcode')->nullable();
            $t->text('description')->nullable();
            $t->decimal('price', 12, 2);
            $t->decimal('discount_price', 12, 2)->default(0);
            $t->string('capacity')->nullable();
            $t->string('unit')->nullable();
            $t->string('package_count')->nullable();
            $t->unsignedInteger('available_qty')->nullable();
            $t->json('photos')->nullable();
            $t->boolean('featured')->default(false);
            $t->boolean('plus_option')->default(true);
            $t->boolean('deliverable')->default(true);
            $t->boolean('digital')->default(false);
            $t->boolean('age_restricted')->default(false);
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('menu_product', function (Blueprint $t) {
            $t->foreignId('menu_id')->constrained()->cascadeOnDelete();
            $t->foreignId('product_id')->constrained()->cascadeOnDelete();
            $t->primary(['menu_id', 'product_id']);
        });
        Schema::create('tags', function (Blueprint $t) {
            $t->id();
            $t->string('name');
            $t->foreignId('vendor_type_id')->nullable()->constrained()->nullOnDelete();
            $t->unsignedInteger('in_order')->default(0);
            $t->timestamps();
        });
        Schema::create('product_tag', function (Blueprint $t) {
            $t->foreignId('product_id')->constrained()->cascadeOnDelete();
            $t->foreignId('tag_id')->constrained()->cascadeOnDelete();
            $t->primary(['product_id', 'tag_id']);
        });
        Schema::create('services', function (Blueprint $t) {
            $t->id();
            $t->foreignId('vendor_id')->constrained()->cascadeOnDelete();
            $t->foreignId('category_id')->constrained()->restrictOnDelete();
            $t->foreignId('subcategory_id')->nullable()->constrained('categories')->nullOnDelete();
            $t->string('name');
            $t->text('description')->nullable();
            $t->decimal('price', 12, 2);
            $t->decimal('discount_price', 12, 2)->nullable();
            $t->string('duration')->default('fixed');
            $t->boolean('location')->default(true);
            $t->boolean('age_restricted')->default(false);
            $t->json('photos')->nullable();
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        // Choices such as size or extras; belong to a product or a service.
        Schema::create('option_groups', function (Blueprint $t) {
            $t->id();
            $t->foreignId('product_id')->nullable()->constrained()->cascadeOnDelete();
            $t->foreignId('service_id')->nullable()->constrained()->cascadeOnDelete();
            $t->string('name');
            $t->boolean('multiple')->default(false);
            $t->boolean('required')->default(false);
            $t->unsignedInteger('max_options')->nullable();
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('options', function (Blueprint $t) {
            $t->id();
            $t->foreignId('option_group_id')->constrained()->cascadeOnDelete();
            $t->string('name');
            $t->string('description')->nullable();
            $t->decimal('price', 12, 2)->default(0);
            $t->string('photo')->nullable();
            $t->timestamps();
        });
        Schema::create('favourites', function (Blueprint $t) {
            $t->id();
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->foreignId('product_id')->constrained()->cascadeOnDelete();
            $t->unique(['user_id', 'product_id']);
            $t->timestamps();
        });
        Schema::create('flash_sales', function (Blueprint $t) {
            $t->id();
            $t->string('name');
            $t->foreignId('vendor_type_id')->constrained()->cascadeOnDelete();
            $t->timestamp('expires_at');
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('flash_sale_product', function (Blueprint $t) {
            $t->foreignId('flash_sale_id')->constrained()->cascadeOnDelete();
            $t->foreignId('product_id')->constrained()->cascadeOnDelete();
            $t->primary(['flash_sale_id', 'product_id']);
        });
        Schema::create('coupons', function (Blueprint $t) {
            $t->id();
            $t->string('code')->unique();
            $t->string('description')->nullable();
            $t->string('photo')->nullable();
            $t->string('color', 7)->nullable();
            $t->foreignId('vendor_type_id')->nullable()->constrained()->nullOnDelete();
            $t->foreignId('vendor_id')->nullable()->constrained()->cascadeOnDelete();
            $t->decimal('discount', 12, 2);
            $t->boolean('percentage')->default(false);
            $t->boolean('for_delivery')->default(false);
            $t->decimal('min_order_amount', 12, 2)->nullable();
            $t->decimal('max_coupon_amount', 12, 2)->nullable();
            $t->unsignedInteger('times')->nullable();
            $t->date('expires_on');
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('payment_methods', function (Blueprint $t) {
            $t->id();
            $t->string('name');
            $t->string('slug')->unique();
            $t->text('instruction')->nullable();
            $t->string('photo')->nullable();
            $t->boolean('is_cash')->default(false);
            $t->boolean('use_taxi')->default(true);
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('delivery_addresses', function (Blueprint $t) {
            $t->id();
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->string('name');
            $t->string('description')->nullable();
            $t->string('address');
            $t->string('city')->nullable();
            $t->string('state')->nullable();
            $t->string('country')->nullable();
            $t->decimal('latitude', 10, 7);
            $t->decimal('longitude', 10, 7);
            $t->boolean('is_default')->default(false);
            $t->softDeletes();
            $t->timestamps();
        });
        Schema::create('package_types', function (Blueprint $t) {
            $t->id();
            $t->string('name');
            $t->string('description')->nullable();
            $t->string('photo')->nullable();
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('package_type_pricings', function (Blueprint $t) {
            $t->id();
            $t->foreignId('vendor_id')->constrained()->cascadeOnDelete();
            $t->foreignId('package_type_id')->constrained()->cascadeOnDelete();
            $t->unsignedInteger('max_booking_days')->default(7);
            $t->decimal('size_price', 12, 2)->default(0);
            $t->decimal('price_per_kg', 12, 2)->default(0);
            $t->decimal('distance_price', 12, 2)->default(0);
            $t->decimal('price_per_km', 12, 2)->default(0);
            $t->boolean('field_required')->default(true);
            $t->unique(['vendor_id', 'package_type_id']);
            $t->timestamps();
        });
        Schema::create('vehicle_types', function (Blueprint $t) {
            $t->id();
            $t->string('name');
            $t->string('slug')->unique();
            $t->string('photo')->nullable();
            $t->decimal('base_fare', 12, 2);
            $t->decimal('distance_fare', 12, 2);
            $t->decimal('time_fare', 12, 2);
            $t->decimal('min_fare', 12, 2);
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('car_makes', function (Blueprint $t) {
            $t->id();
            $t->string('name');
            $t->timestamps();
        });
        Schema::create('car_models', function (Blueprint $t) {
            $t->id();
            $t->foreignId('car_make_id')->constrained()->cascadeOnDelete();
            $t->string('name');
            $t->timestamps();
        });
        Schema::create('vehicles', function (Blueprint $t) {
            $t->id();
            $t->foreignId('driver_id')->constrained('users')->cascadeOnDelete();
            $t->foreignId('car_model_id')->constrained()->restrictOnDelete();
            $t->foreignId('vehicle_type_id')->constrained()->restrictOnDelete();
            $t->string('reg_no');
            $t->string('color');
            $t->string('photo')->nullable();
            $t->boolean('is_active')->default(false);
            $t->boolean('verified')->default(false);
            $t->timestamps();
        });
        Schema::create('orders', function (Blueprint $t) {
            $t->id();
            $t->string('code')->unique();
            $t->string('verification_code');
            $t->string('type');
            $t->string('status')->default('pending')->index();
            $t->string('payment_status')->default('pending');
            $t->foreignId('user_id')->constrained()->restrictOnDelete();
            $t->foreignId('vendor_id')->nullable()->constrained()->restrictOnDelete();
            $t->foreignId('driver_id')->nullable()->constrained('users')->nullOnDelete();
            $t->foreignId('delivery_address_id')->nullable()->constrained()->nullOnDelete();
            $t->foreignId('payment_method_id')->nullable()->constrained()->nullOnDelete();
            $t->foreignId('coupon_id')->nullable()->constrained()->nullOnDelete();
            $t->foreignId('package_type_id')->nullable()->constrained()->nullOnDelete();
            $t->text('note')->nullable();
            $t->string('cancel_reason')->nullable();
            $t->string('photo')->nullable();
            $t->json('attachments')->nullable();
            $t->decimal('sub_total', 12, 2)->default(0);
            $t->decimal('discount', 12, 2)->default(0);
            $t->decimal('delivery_fee', 12, 2)->default(0);
            $t->decimal('tax', 12, 2)->default(0);
            $t->decimal('tax_rate', 5, 2)->default(0);
            $t->decimal('tip', 12, 2)->default(0);
            $t->decimal('commission', 12, 2)->default(0);
            $t->decimal('total', 12, 2)->default(0);
            $t->string('pickup_date')->nullable();
            $t->string('pickup_time')->nullable();
            $t->string('weight')->nullable();
            $t->string('length')->nullable();
            $t->string('height')->nullable();
            $t->string('width')->nullable();
            $t->boolean('payer')->default(true);
            $t->timestamps();
        });
        Schema::create('order_products', function (Blueprint $t) {
            $t->id();
            $t->foreignId('order_id')->constrained()->cascadeOnDelete();
            $t->foreignId('product_id')->constrained()->restrictOnDelete();
            $t->unsignedInteger('quantity');
            $t->decimal('price', 12, 2);
            $t->string('options')->nullable();
            $t->timestamps();
        });
        Schema::create('order_services', function (Blueprint $t) {
            $t->id();
            $t->foreignId('order_id')->constrained()->cascadeOnDelete();
            $t->foreignId('service_id')->constrained()->restrictOnDelete();
            $t->unsignedInteger('hours')->default(1);
            $t->decimal('price', 12, 2);
            $t->string('options')->nullable();
            $t->timestamps();
        });
        Schema::create('order_stops', function (Blueprint $t) {
            $t->id();
            $t->foreignId('order_id')->constrained()->cascadeOnDelete();
            $t->foreignId('delivery_address_id')->constrained()->restrictOnDelete();
            $t->string('name')->nullable();
            $t->string('phone')->nullable();
            $t->string('note')->nullable();
            $t->boolean('verified')->default(false);
            $t->json('attachments')->nullable();
            $t->timestamps();
        });
        Schema::create('order_statuses', function (Blueprint $t) {
            $t->id();
            $t->foreignId('order_id')->constrained()->cascadeOnDelete();
            $t->string('name');
            $t->string('reason')->nullable();
            $t->timestamps();
        });
        Schema::create('taxi_orders', function (Blueprint $t) {
            $t->id();
            $t->foreignId('order_id')->unique()->constrained()->cascadeOnDelete();
            $t->foreignId('vehicle_type_id')->constrained()->restrictOnDelete();
            $t->decimal('pickup_latitude', 10, 7);
            $t->decimal('pickup_longitude', 10, 7);
            $t->string('pickup_address');
            $t->decimal('dropoff_latitude', 10, 7);
            $t->decimal('dropoff_longitude', 10, 7);
            $t->string('dropoff_address');
            $t->decimal('base_fare', 12, 2);
            $t->decimal('distance_fare', 12, 2);
            $t->decimal('time_fare', 12, 2);
            $t->decimal('trip_distance', 10, 2);
            $t->decimal('trip_time', 10, 2);
            $t->json('rejected_by')->nullable();
            $t->timestamps();
        });
        Schema::create('wallets', function (Blueprint $t) {
            $t->id();
            $t->foreignId('user_id')->unique()->constrained()->cascadeOnDelete();
            $t->string('address')->unique();
            $t->decimal('balance', 14, 2)->default(0);
            $t->timestamps();
        });
        Schema::create('wallet_transactions', function (Blueprint $t) {
            $t->id();
            $t->foreignId('wallet_id')->constrained()->cascadeOnDelete();
            $t->foreignId('payment_method_id')->nullable()->constrained()->nullOnDelete();
            $t->decimal('amount', 14, 2);
            $t->boolean('is_credit');
            $t->string('reason')->nullable();
            $t->string('ref')->unique();
            $t->string('status')->default('successful');
            $t->timestamps();
        });
        Schema::create('loyalty_points', function (Blueprint $t) {
            $t->id();
            $t->foreignId('user_id')->unique()->constrained()->cascadeOnDelete();
            $t->decimal('points', 14, 2)->default(0);
            $t->timestamps();
        });
        Schema::create('loyalty_point_reports', function (Blueprint $t) {
            $t->id();
            $t->foreignId('loyalty_point_id')->constrained()->cascadeOnDelete();
            $t->foreignId('order_id')->nullable()->constrained()->nullOnDelete();
            $t->decimal('points', 14, 2);
            $t->decimal('amount', 14, 2);
            $t->boolean('is_credit');
            $t->timestamps();
        });
        Schema::create('reviews', function (Blueprint $t) {
            $t->id();
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->foreignId('order_id')->constrained()->cascadeOnDelete();
            $t->foreignId('vendor_id')->nullable()->constrained()->cascadeOnDelete();
            $t->foreignId('driver_id')->nullable()->constrained('users')->cascadeOnDelete();
            $t->foreignId('client_id')->nullable()->constrained('users')->cascadeOnDelete();
            $t->unsignedTinyInteger('rating');
            $t->text('review')->nullable();
            $t->timestamps();
        });
        Schema::create('product_reviews', function (Blueprint $t) {
            $t->id();
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->foreignId('order_id')->constrained()->cascadeOnDelete();
            $t->foreignId('product_id')->constrained()->cascadeOnDelete();
            $t->unsignedTinyInteger('rating');
            $t->text('review')->nullable();
            $t->unique(['user_id', 'order_id', 'product_id']);
            $t->timestamps();
        });
        Schema::create('earnings', function (Blueprint $t) {
            $t->id();
            $t->foreignId('user_id')->nullable()->unique()->constrained()->cascadeOnDelete();
            $t->foreignId('vendor_id')->nullable()->unique()->constrained()->cascadeOnDelete();
            $t->decimal('amount', 14, 2)->default(0);
            $t->timestamps();
        });
        Schema::create('payment_accounts', function (Blueprint $t) {
            $t->id();
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->foreignId('vendor_id')->nullable()->constrained()->cascadeOnDelete();
            $t->string('name');
            $t->string('number');
            $t->string('instructions')->nullable();
            $t->boolean('is_active')->default(true);
            $t->timestamps();
        });
        Schema::create('payouts', function (Blueprint $t) {
            $t->id();
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->foreignId('vendor_id')->nullable()->constrained()->cascadeOnDelete();
            $t->foreignId('payment_account_id')->constrained()->cascadeOnDelete();
            $t->decimal('amount', 14, 2);
            $t->string('status')->default('pending');
            $t->string('note')->nullable();
            $t->timestamps();
        });
    }

    public function down(): void
    {
        Schema::disableForeignKeyConstraints();
        foreach (['payouts', 'payment_accounts', 'earnings', 'product_reviews', 'reviews', 'loyalty_point_reports', 'loyalty_points', 'wallet_transactions', 'wallets', 'taxi_orders', 'order_statuses', 'order_stops', 'order_services', 'order_products', 'orders', 'vehicles', 'car_models', 'car_makes', 'vehicle_types', 'package_type_pricings', 'package_types', 'delivery_addresses', 'payment_methods', 'coupons', 'flash_sale_product', 'flash_sales', 'favourites', 'options', 'option_groups', 'services', 'product_tag', 'tags', 'menu_product', 'products', 'menus', 'category_vendor', 'banners', 'cancellation_reasons', 'pages', 'faqs', 'onboardings', 'partner_documents', 'otps', 'vendors', 'categories', 'vendor_types', 'settings'] as $table) {
            Schema::dropIfExists($table);
        }
        Schema::enableForeignKeyConstraints();
    }
};
