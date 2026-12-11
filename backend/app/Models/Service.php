<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Service extends Model
{
    use HasFactory;

    protected $fillable = [
        'slug',
        'name',
        'short_name',
        'badge',
        'vehicle_model',
        'description',
        'specs',
        'price',
        'eta',
        'seats',
        'is_electric',
        'is_premium',
    ];

    protected $casts = [
        'is_electric' => 'boolean',
        'is_premium' => 'boolean',
        'price' => 'integer',
    ];
}

