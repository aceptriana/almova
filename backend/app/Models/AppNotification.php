<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class AppNotification extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'title',
        'description',
        'icon',
        'target_tab_index',
        'is_read',
    ];

    protected $casts = [
        'is_read' => 'boolean',
        'target_tab_index' => 'integer',
    ];
}

