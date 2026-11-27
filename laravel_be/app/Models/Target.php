<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Target extends Model
{
    protected $fillable = [
        'user_id',
        'name',
    ];

    public function surahLogs(): HasMany
    {
        return $this->hasMany(SurahLog::class);
    }
}