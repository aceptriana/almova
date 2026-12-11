<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Trip extends Model
{
    use HasFactory;

    protected $fillable = [
        'trip_code',
        'customer_id',
        'driver_id',
        'driver_name',
        'vehicle_plate',
        'vehicle_model',
        'service_name',
        'fleet_type',
        'pickup_address',
        'pickup_lat',
        'pickup_lng',
        'destination_address',
        'destination_lat',
        'destination_lng',
        'price',
        'payment_method',
        'payment_status',
        'status',
        'rating',
        'date_label',
    ];

    protected $casts = [
        'price' => 'integer',
        'pickup_lat' => 'float',
        'pickup_lng' => 'float',
        'destination_lat' => 'float',
        'destination_lng' => 'float',
    ];

    public function customer()
    {
        return $this->belongsTo(User::class, 'customer_id');
    }

    public function driver()
    {
        return $this->belongsTo(User::class, 'driver_id');
    }
}

