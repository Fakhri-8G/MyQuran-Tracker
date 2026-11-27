<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\SurahLog;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class SurahLogController extends Controller
{
    // Menampilkan catatan milik user yang login
    public function index(Request $request)
    {
        $query = $request->user()
            ->surahLogs()
            ->with('target');

        // Filter berdasarkan target jika dikirim
        if ($request->filled('target_id')) {
            $request->validate([
                'target_id' => [
                    'integer',
                    Rule::exists('targets', 'id')
                        ->where('user_id', $request->user()->id),
                ],
            ]);

            $query->where('target_id', $request->target_id);
        }

        $logs = $query->latest()->get();

        return response()->json([
            'message' => 'Catatan berhasil diambil',
            'data' => $logs,
        ]);
    }

    // Menambahkan catatan baru
    public function store(Request $request)
    {
        $validated = $request->validate([
            'target_id' => [
                'required',
                'integer',
                Rule::exists('targets', 'id')
                    ->where('user_id', $request->user()->id),
            ],
            'title' => 'required|string|max:255',
            'notes' => 'nullable|string',
            'image_url' => 'nullable|url|max:255',
            'last_verse' => 'nullable|integer|min:1',
            'reading_date' => 'required|date',
        ]);

        $log = $request->user()
            ->surahLogs()
            ->create($validated);

        return response()->json([
            'message' => 'Catatan berhasil ditambahkan',
            'data' => $log->load('target'),
        ], 201);
    }

    // Menampilkan detail catatan
    public function show(Request $request, string $id)
    {
        $log = $request->user()
            ->surahLogs()
            ->with('target')
            ->findOrFail($id);

        return response()->json([
            'data' => $log,
        ]);
    }

    // Mengubah catatan
    public function update(Request $request, string $id)
    {
        $log = $request->user()
            ->surahLogs()
            ->findOrFail($id);

        $validated = $request->validate([
            'target_id' => [
                'sometimes',
                'required',
                'integer',
                Rule::exists('targets', 'id')
                    ->where('user_id', $request->user()->id),
            ],
            'title' => 'sometimes|required|string|max:255',
            'notes' => 'sometimes|nullable|string',
            'image_url' => 'sometimes|nullable|url|max:255',
            'last_verse' => 'sometimes|nullable|integer|min:1',
            'reading_date' => 'sometimes|required|date',
        ]);

        $log->update($validated);

        return response()->json([
            'message' => 'Catatan berhasil diperbarui',
            'data' => $log->load('target'),
        ]);
    }

    // Menghapus catatan
    public function destroy(Request $request, string $id)
    {
        $log = $request->user()
            ->surahLogs()
            ->findOrFail($id);

        $log->delete();

        return response()->json([
            'message' => 'Catatan berhasil dihapus',
        ]);
    }
}
