<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Promo;
use Illuminate\Http\Request;

class PromoAdminController extends Controller
{
    public function index()
    {
        $promos = Promo::latest()->paginate(10);
        return view('admin.promos.index', compact('promos'));
    }

    public function store(Request $request)
    {
        $request->validate([
            'code' => 'required|string|max:50|unique:promos,code',
            'title' => 'required|string|max:255',
            'discount_percent' => 'required|integer|min:1|max:100',
            'max_discount' => 'required|numeric|min:1000',
        ]);

        Promo::create([
            'code' => strtoupper($request->code),
            'title' => $request->title,
            'description' => $request->description,
            'discount_percent' => $request->discount_percent,
            'max_discount' => $request->max_discount,
            'valid_until' => $request->valid_until,
            'is_active' => true,
        ]);

        return redirect()->route('admin.promos.index')->with('success', 'Kode promo berhasil ditambahkan.');
    }

    public function toggle($id)
    {
        $promo = Promo::findOrFail($id);
        $promo->is_active = !$promo->is_active;
        $promo->save();

        return redirect()->back()->with('success', 'Status promo berhasil diubah.');
    }

    public function destroy($id)
    {
        $promo = Promo::findOrFail($id);
        $promo->delete();

        return redirect()->route('admin.promos.index')->with('success', 'Promo berhasil dihapus.');
    }
}

