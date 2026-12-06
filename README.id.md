# Koin Rimba

![Godot](https://img.shields.io/badge/Godot-4.7-478cbf?logo=godotengine&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Windows%20%7C%20Linux%20%7C%20macOS%20%7C%20Android-lightgrey)
![License](https://img.shields.io/badge/license-MIT-green)

Arcade tangkap-tangkapan ringan dan spin-off dunia BURU: geser keranjang, tangkap koin dan gading yang jatuh, hindari bom, dan jaga nyawa.

![Judul](shots/title.png)
![Gameplay](shots/game.png)

## Fitur

- Tangkap koin dan gading untuk skor; tangkapan beruntun menaikkan multiplier combo (sampai x5).
- Bom mengurangi satu nyawa, mereset combo, dan menggetarkan layar.
- Hati menambah satu nyawa (maksimal 5); jam pasir memperlambat semuanya selama 4 detik.
- Kecepatan jatuh dan peluang bom meningkat seiring waktu.
- Skor terbaik tersimpan antar sesi (lewat autoload `Scores`).
- Layar judul beranimasi, menu jeda, dan panel game over dengan ulang instan.
- SFX prosedural (lewat autoload `Sfx`) - tanpa file audio.
- Layout landscape 1280x720 dengan kontrol keyboard serta sentuh/drag.

## Kontrol

| Aksi | Kontrol |
| --- | --- |
| Geser keranjang | `A` / `D` atau panah kiri / kanan |
| Geser (sentuh) | Drag jari di layar |
| Geser (mouse) | Tahan tombol kiri mouse lalu drag |
| Jeda | `Esc` atau tombol `II` |

## Menjalankan

1. Buka Godot 4.7, pilih **Import**, lalu pilih `koin-rimba/project.godot`.
2. Tekan **F5**.

Atau dari terminal:

```powershell
godot --path koin-rimba
```

## Struktur Proyek

```
koin-rimba/
├─ project.godot
├─ scenes/
│  ├─ title.tscn          # layar judul beranimasi
│  └─ game.tscn           # scene gameplay
├─ scripts/
│  ├─ title.gd            # koin jatuh, judul bergoyang, menu
│  ├─ game.gd             # keranjang, spawn, skor, HUD, jeda & game over
│  └─ autoload/
│     ├─ sfx.gd           # SFX prosedural
│     └─ scores.gd        # penyimpanan skor terbaik
├─ assets/sprites/        # pixel art keranjang, koin, gading, bom, hati, jam pasir
└─ shots/                 # screenshot untuk README ini
```

## Kredit

- Sprite pixel art di `assets/sprites/` adalah karya orisinal untuk proyek ini.
- SFX disintesis prosedural saat runtime; font UI memakai font bawaan Godot.
- Dibuat dengan Godot Engine 4.7 (MIT License, (c) Juan Linietsky, Ariel Manzur and the Godot community). Bukan produk resmi Godot.

## Lisensi

MIT - lihat [LICENSE](LICENSE).
