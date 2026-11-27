<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class SurahLog extends Model
{
    protected $fillable = [
        'user_id',
        'target_id',
        'title',
        'notes',
        'image_url',
        'last_verse',
        'reading_date',
    ];

    protected $casts = [
        'reading_date' => 'date',
    ];

    public function target(): BelongsTo
    {
        return $this->belongsTo(Target::class);
    }
}