<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Target;
use Illuminate\Http\Request;

class TargetController extends Controller
{
    // Menampilkan semua target milik user yang login
    public function index(Request $request)
    {
        $targets = $request->user()
            ->targets()
            ->latest()
            ->get();

        return response()->json([
            'message' => 'Daftar target berhasil diambil',
            'data' => $targets,
        ]);
    }

    // Menambahkan target baru
    public function store(Request $request)
    {
        $validated = $request->validate([
            'name' => 'required|string|max:255',
        ]);

        $target = $request->user()
            ->targets()
            ->create($validated);

        return response()->json([
            'message' => 'Target berhasil ditambahkan',
            'data' => $target,
        ], 201);
    }

    // Menampilkan satu target
    public function show(Request $request, string $id)
    {
        $target = $request->user()
            ->targets()
            ->findOrFail($id);

        return response()->json([
            'data' => $target,
        ]);
    }

    // Mengubah target
    public function update(Request $request, string $id)
    {
        $target = $request->user()
            ->targets()
            ->findOrFail($id);

        $validated = $request->validate([
            'name' => 'required|string|max:255',
        ]);

        $target->update($validated);

        return response()->json([
            'message' => 'Target berhasil diperbarui',
            'data' => $target,
        ]);
    }

    // Menghapus target
    public function destroy(Request $request, string $id)
    {
        $target = $request->user()
            ->targets()
            ->findOrFail($id);

        $target->delete();

        return response()->json([
            'message' => 'Target berhasil dihapus',
        ]);
    }
}
