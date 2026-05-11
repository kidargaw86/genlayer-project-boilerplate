<?php

declare(strict_types=1);

namespace Tests\Feature;

use App\Models\DeliveryAddress;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class UserDeliveryAddressTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->artisan('passport:keys', ['--force' => true]);
        $this->artisan('passport:client', [
            '--personal' => true,
            '--name' => 'Test Personal Access Client',
            '--no-interaction' => true,
        ]);
    }

    public function test_index_returns_empty_list_for_authenticated_user(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->accessToken;

        $response = $this->withToken($token)->getJson(
            '/api/user/delivery-addresses',
        );

        $response->assertStatus(200);
        $response->assertJsonPath('success', true);
        $response->assertJsonPath('data', []);
    }

    public function test_index_returns_addresses_ordered_with_default_first(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->accessToken;

        DeliveryAddress::query()->create([
            'user_id' => $user->id,
            'label' => 'Office',
            'address_line' => 'Bole Road',
            'city' => 'Addis Ababa',
            'phone' => null,
            'is_default' => false,
        ]);
        DeliveryAddress::query()->create([
            'user_id' => $user->id,
            'label' => 'Home',
            'address_line' => 'Kazanchis',
            'city' => 'Addis Ababa',
            'phone' => null,
            'is_default' => true,
        ]);

        $response = $this->withToken($token)->getJson(
            '/api/user/delivery-addresses',
        );

        $response->assertStatus(200);
        $response->assertJsonPath('data.0.label', 'Home');
        $response->assertJsonPath('data.0.is_default', true);
        $response->assertJsonPath('data.1.label', 'Office');
    }

    public function test_store_creates_address_and_can_set_default(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->accessToken;

        $first = $this->withToken($token)->postJson(
            '/api/user/delivery-addresses',
            [
                'label' => 'Home',
                'address_line' => 'Street 1',
                'city' => 'City',
                'is_default' => true,
            ],
        );
        $first->assertStatus(201);
        $first->assertJsonPath('data.is_default', true);

        $second = $this->withToken($token)->postJson(
            '/api/user/delivery-addresses',
            [
                'label' => 'Work',
                'address_line' => 'Street 2',
                'is_default' => true,
            ],
        );
        $second->assertStatus(201);
        $second->assertJsonPath('data.label', 'Work');
        $second->assertJsonPath('data.is_default', true);

        $this->assertDatabaseHas('delivery_addresses', [
            'user_id' => $user->id,
            'label' => 'Home',
            'is_default' => false,
        ]);
    }

    public function test_store_validation_error_matches_contract(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->accessToken;

        $response = $this->withToken($token)->postJson(
            '/api/user/delivery-addresses',
            [
                'label' => '',
                'address_line' => '',
            ],
        );

        $response->assertStatus(422);
        $response->assertJsonPath('success', false);
        $response->assertJsonStructure([
            'errors' => ['label', 'address_line'],
        ]);
    }

    public function test_store_persists_optional_map_coordinates(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->accessToken;

        $response = $this->withToken($token)->postJson(
            '/api/user/delivery-addresses',
            [
                'label' => 'Home',
                'address_line' => '234 Elm Street',
                'city' => 'Austin, TX 78701',
                'latitude' => 30.2672,
                'longitude' => -97.7431,
            ],
        );

        $response->assertStatus(201);
        $this->assertEqualsWithDelta(
            30.2672,
            (float) $response->json('data.latitude'),
            0.0001,
        );
        $this->assertEqualsWithDelta(
            -97.7431,
            (float) $response->json('data.longitude'),
            0.0001,
        );

        $this->assertDatabaseHas('delivery_addresses', [
            'user_id' => $user->id,
            'label' => 'Home',
        ]);
    }

    public function test_store_requires_both_coordinates_when_one_given(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->accessToken;

        $response = $this->withToken($token)->postJson(
            '/api/user/delivery-addresses',
            [
                'label' => 'Home',
                'address_line' => 'Somewhere',
                'latitude' => 9.03,
            ],
        );

        $response->assertStatus(422);
        $response->assertJsonStructure(['errors' => ['longitude']]);
    }

    public function test_first_created_address_becomes_default_when_none_exist(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->accessToken;

        $response = $this->withToken($token)->postJson(
            '/api/user/delivery-addresses',
            [
                'label' => 'Solo',
                'address_line' => 'First street',
            ],
        );

        $response->assertStatus(201);
        $response->assertJsonPath('data.is_default', true);
    }

    public function test_index_excludes_soft_deleted_rows(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->accessToken;

        DeliveryAddress::query()->create([
            'user_id' => $user->id,
            'label' => 'Visible',
            'address_line' => 'A',
            'is_default' => true,
        ]);

        DB::table('delivery_addresses')->insert([
            'user_id' => $user->id,
            'label' => 'Hidden',
            'address_line' => 'B',
            'city' => null,
            'phone' => null,
            'latitude' => null,
            'longitude' => null,
            'is_default' => false,
            'is_deleted' => true,
            'deleted_at' => now(),
            'delete_reason' => 'gone',
            'created_device_info' => null,
            'updated_device_info' => null,
            'deleted_device_info' => null,
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        $response = $this->withToken($token)->getJson(
            '/api/user/delivery-addresses',
        );

        $response->assertStatus(200);
        $response->assertJsonCount(1, 'data');
        $response->assertJsonPath('data.0.label', 'Visible');
    }

    public function test_store_persists_device_info_when_provided(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->accessToken;

        $this->withToken($token)->postJson(
            '/api/user/delivery-addresses',
            [
                'label' => 'With device',
                'address_line' => 'Line',
                'device_info' => [
                    'platform' => 'ios',
                    'app_version' => '1.0.0',
                ],
            ],
        )->assertStatus(201);

        $row = DeliveryAddress::query()->where('label', 'With device')->firstOrFail();
        $this->assertSame('ios', $row->created_device_info['platform'] ?? null);
    }

    public function test_update_modifies_address(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->accessToken;
        $addr = DeliveryAddress::query()->create([
            'user_id' => $user->id,
            'label' => 'Old',
            'address_line' => 'Old line',
            'is_default' => true,
        ]);

        $response = $this->withToken($token)->putJson(
            '/api/user/delivery-addresses/'.$addr->id,
            [
                'label' => 'New',
                'address_line' => 'New line',
                'is_default' => true,
                'device_info' => ['platform' => 'android'],
            ],
        );

        $response->assertStatus(200);
        $response->assertJsonPath('data.label', 'New');
        $addr->refresh();
        $this->assertSame('android', $addr->updated_device_info['platform'] ?? null);
    }

    public function test_destroy_soft_deletes_and_requires_reason(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->accessToken;
        $addr = DeliveryAddress::query()->create([
            'user_id' => $user->id,
            'label' => 'Remove me',
            'address_line' => 'X',
            'is_default' => false,
        ]);

        $missing = $this->withToken($token)->deleteJson(
            '/api/user/delivery-addresses/'.$addr->id,
            [],
        );
        $missing->assertStatus(422);

        $ok = $this->withToken($token)->deleteJson(
            '/api/user/delivery-addresses/'.$addr->id,
            [
                'delete_reason' => 'I moved to another city.',
                'device_info' => ['platform' => 'test'],
            ],
        );
        $ok->assertStatus(200);
        $ok->assertJsonPath('success', true);

        $addr->refresh();
        $this->assertTrue($addr->is_deleted);
        $this->assertSame('I moved to another city.', $addr->delete_reason);
    }

    public function test_destroy_promotes_remaining_address_when_default_deleted(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->accessToken;

        $first = DeliveryAddress::query()->create([
            'user_id' => $user->id,
            'label' => 'Default',
            'address_line' => 'A',
            'is_default' => true,
        ]);
        $second = DeliveryAddress::query()->create([
            'user_id' => $user->id,
            'label' => 'Backup',
            'address_line' => 'B',
            'is_default' => false,
        ]);

        $this->withToken($token)->deleteJson(
            '/api/user/delivery-addresses/'.$first->id,
            ['delete_reason' => 'No longer needed'],
        )->assertStatus(200);

        $second->refresh();
        $this->assertTrue($second->is_default);
    }
}