# ZProjectB — Open-World 2D Zombie Survival (Godot 4.7)

Dự án game sinh tồn zombie **2D Top-Down Pixel Art (16×16)** bản đồ rộng, thiết kế theo chuẩn kiến trúc studio Godot 4 (**Feature-First + Data-Driven + Component-Based + Hybrid Chunk Streaming**).

## Yêu cầu môi trường

- **Godot Engine:** `4.7.2` (GDScript / GL Compatibility)
- **Độ phân giải gốc Pixel Art:** `480×270` (tỷ lệ 16:9 chuẩn bội số nguyên cho 720p/1080p/1440p/4K), cửa sổ mặc định `960×540` (2×).

## Chạy nhanh

1. Mở Godot `4.7.2` → **Import** → chọn file `project.godot` trong thư mục dự án.
2. Nhấn **F5** để chạy game (`Main` → `MainMenu` → nhấn **Play** để vào `World`).

## Điều khiển mặc định

| Hành động | Phím |
| :--- | :--- |
| Di chuyển | `W A S D` hoặc Phím mũi tên |
| Chạy nhanh (tiêu hao Stamina & phát tiếng ồn) | `Shift` |
| Tấn công / Bắn | `Chuột trái` |
| Nhắm / Hành động phụ | `Chuột phải` |
| Nạp đạn | `R` |
| Tương tác (Loot, Mở cửa, Nhặt đồ) | `E` |
| Mở Túi đồ (Inventory) | `I` hoặc `Tab` |
| Mở Chế tạo (Crafting) | `C` |
| Chế độ Xây dựng (Build Mode) | `B` |
| Mở Bản đồ (Map) | `M` |
| Chọn nhanh Hotbar | `1` – `5` |
| Bật/Tắt Debug Open-World (Chunk, Biome, POI, FPS) | `F3` |
| Tạm dừng (Pause) | `Esc` |

## Cấu trúc thư mục cấp cao

```text
zprojectb/
├── addons/        # Plugin bên thứ 3 (GUT, PhantomCamera, v.v.)
├── assets/        # Tài nguyên tĩnh (art, audio, fonts, shaders, themes)
├── data/          # Dữ liệu game dạng .tres (biomes, items, weapons, enemies, pois, recipes...)
├── docs/          # Tài liệu thiết kế, kiến trúc, license, ảnh/GIF tham khảo (có .gdignore)
├── exports/       # Thư mục build phát hành (bị gitignore, có .gdignore)
├── src/           # Toàn bộ mã nguồn & scene chia theo domain (autoload, core, entities, world, systems, ui, main)
├── tests/         # Automated tests (unit & integration)
└── tools/         # Editor scripts (@tool), công cụ hỗ trợ sản xuất
```

Chi tiết đầy đủ về kiến trúc, quy ước đặt tên, bảng Physics Layers và hướng dẫn mở rộng bản đồ rộng xem tại `docs/ARCHITECTURE.md`.
