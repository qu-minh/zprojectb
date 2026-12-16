# Kiến trúc Dự án — ZProjectB (Open-World Zombie Survival)

Tài liệu này mô tả tiêu chuẩn tổ chức thư mục, luồng dữ liệu, kiến trúc bản đồ rộng (**Hybrid Chunk Streaming**) và quy ước lập trình cho toàn bộ dự án.

---

## 1. Triết lý tổ chức thư mục (Studio Standard)

Dự án kết hợp **3 lớp tách biệt rõ ràng**:

1. **`assets/` (Media Read-Only):** Chứa toàn bộ hình ảnh, âm thanh, font, shader, theme. Các thư mục GIF preview gốc của asset pack đã được đặt `.gdignore` để Godot Editor không bị rác FileSystem.
2. **`data/` (Data-Driven `.tres`):** Chứa các tệp `Resource` cấu hình cân bằng game (vũ khí, vật phẩm, công thức chế tạo, chỉ số zombie, biome, bảng loot, POI). Designer có thể chỉnh sửa trực tiếp trong Inspector mà không đụng code.
3. **`src/` (Feature-First / Co-location):** Scene (`.tscn`) và script (`.gd`) của cùng một tính năng nằm cạnh nhau (`player.tscn` cạnh `player.gd`, `world_chunk.tscn` cạnh `world_chunk.gd`).

### Chi tiết các phân hệ trong `src/`

- **`src/autoload/`**: Chỉ giữ các Global Singleton thực sự cần thiết:
  - `EventBus`: Signal Bus toàn cục giảm phụ thuộc chéo giữa World, Entities, Audio và UI.
  - `GameManager`: Trạng thái tổng thể (`BOOT`, `MAIN_MENU`, `LOADING`, `PLAYING`, `PAUSED`, `GAME_OVER`), seed thế giới, tham chiếu player.
  - `WorldTimeManager`: Đồng hồ sinh tồn 24h, đếm ngày, chu kỳ Ngày/Đêm, thời tiết.
  - `AudioManager`: Quản lý Music, Ambience, UI SFX và pool 2D SFX.
  - `SaveManager`: Hệ thống Save/Load đa slot tối ưu cho Open World (lưu `meta.json` và chỉ lưu delta của chunk đã bị thay đổi).
  - `SceneManager`: Điều phối chuyển scene tập trung.
- **`src/core/`**: Nền tảng dùng chung không phụ thuộc vào scene cụ thể:
  - `constants/`: `GameConstants` (kích thước tile 16px, chunk 32×32, bitmask physics layer, group names) và `GameEnums`.
  - `components/`: Thành phần theo tư duy **Composition-over-Inheritance** (`HealthComponent`, `HungerComponent`, `StaminaComponent`, `HitboxComponent`, `HurtboxComponent`, `InventoryComponent`, `InteractableComponent`, `NoiseEmitterComponent`).
  - `resources/`: Khai báo `class_name` schema cho mọi tài nguyên trong `data/`.
  - `utils/`: `ChunkMath`, `State`, `StateMachine`.
- **`src/world/`**: Kiến trúc bản đồ rộng **Hybrid Chunk Streaming**:
  - `chunks/`: `WorldChunk` (32×32 tiles = 512×512 px) và `ChunkData` (lưu delta thay đổi).
  - `generation/`: `BiomeSampler` (FastNoiseLite), `POIRegistry`, `ChunkGenerator`.
  - `streaming/`: `WorldChunkManager` (load bán kính `load_radius`, unload theo `unload_radius` có hysteresis chống nhấp nháy ở biên chunk, giới hạn số chunk tạo mỗi frame chống giật hình).
  - `pois/`: Các scene POI vẽ thủ công (thị trấn, trạm xăng, căn cứ sinh tồn) sẽ được ghép vào chunk.
  - `environment/`: `DayNightController` (`CanvasModulate`), tương lai thêm `WeatherController`.
- **`src/entities/`**: `player/`, `enemies/`, `interactables/`, `buildables/`, `vehicles/`, `projectiles/`.
- **`src/systems/`**: Các hệ thống logic độc lập (`combat/`, `crafting/`, `building/`, `looting/`, `spawning/`, `save_load/`).
- **`src/ui/`**: `hud/`, `menus/`, `inventory/`, `crafting/`, `map/`, `widgets/`.

---

## 2. Kiến trúc Hybrid Chunk Streaming cho Bản đồ Rộng

```text
Player Position
      │
      ▼
ChunkMath.world_to_chunk()
      │
      ▼
WorldChunkManager
  ├── Trong bán kính load_radius (mặc định 2 => lưới 5x5 chunks):
  │     └── Đưa vào hàng đợi ưu tiên gần Player nhất (MAX_CHUNKS_GENERATED_PER_FRAME = 1)
  │           └── ChunkGenerator.build_chunk():
  │                 1. BiomeSampler -> xác định Biome theo world_seed + (cx, cy)
  │                 2. SaveManager.load_chunk_delta() -> đọc thay đổi cũ (nếu có)
  │                 3. POIRegistry.resolve_poi_for_chunk() -> ghép POI thủ công (Fixed hoặc Procedural)
  │                 4. Sinh địa hình & cây cỏ deterministic theo hash_chunk_seed()
  │
  └── Ngoài bán kính unload_radius (mặc định 3 => hysteresis chống thrashing):
        └── Nếu ChunkData.is_dirty == true -> SaveManager.save_chunk_delta() -> queue_free()
```

### Quy trình thêm một khu vực POI thủ công mới

1. Tạo scene mới trong `src/world/pois/<ten_poi>.tscn` (kích thước gọn trong 512×512 px của một chunk).
2. Tạo file `POIData` mới trong `data/pois/<ten_poi>.tres` (chọn `is_fixed_location = true` nếu muốn cố định tọa độ chunk, hoặc `false` để spawn ngẫu nhiên theo `allowed_biomes` và `spawn_chance`).
3. Thêm `.tres` đó vào mảng `pois` trên node `WorldChunkManager` trong `src/world/world.tscn`.

---

## 3. Bảng 2D Physics Layers chuẩn

| Layer | Tên trong `project.godot` | Constant (`GameConstants`) | Mục đích |
| :---: | :--- | :--- | :--- |
| 1 | `world_walls` | `LAYER_WORLD_WALLS` | Tường nhà, hàng rào, vật cản cố định |
| 2 | `player` | `LAYER_PLAYER` | Thân va chạm của Player |
| 3 | `enemies` | `LAYER_ENEMIES` | Thân va chạm của Zombie |
| 4 | `buildables` | `LAYER_BUILDABLES` | Tường gỗ, cổng, công trình người chơi xây |
| 5 | `vehicles` | `LAYER_VEHICLES` | Xe bỏ hoang / phương tiện |
| 6 | `player_hitbox` | `LAYER_PLAYER_HITBOX` | Vùng gây sát thương của Player |
| 7 | `player_hurtbox` | `LAYER_PLAYER_HURTBOX` | Vùng nhận sát thương của Player |
| 8 | `enemy_hitbox` | `LAYER_ENEMY_HITBOX` | Vùng cắn/đánh của Zombie |
| 9 | `enemy_hurtbox` | `LAYER_ENEMY_HURTBOX` | Vùng nhận sát thương của Zombie |
| 10 | `interactables` | `LAYER_INTERACTABLES` | Thùng đồ, cửa, vật phẩm nhặt |
| 11 | `projectiles` | `LAYER_PROJECTILES` | Đạn bay, vật ném |
| 12 | `noise_sensors` | `LAYER_NOISE_SENSORS` | Cảm biến âm thanh thu hút Zombie |

---

## 4. Quy ước Lập trình (GDScript Style Guide)

- **Tên file & thư mục:** `snake_case` (trừ asset gốc nhập từ pack ngoài giữ nguyên tên để dễ cập nhật).
- **Tên Class & Node:** `PascalCase` (`WorldChunkManager`, `HealthComponent`).
- **Biến, hàm, signal:** `snake_case`; biến nội bộ dùng tiền tố `_` (`_loaded_chunks`).
- **Hằng số:** `SCREAMING_SNAKE_CASE` (`CHUNK_SIZE_TILES`).
- **Static Typing bắt buộc:** Luôn khai báo kiểu rõ ràng cho biến, tham số và kiểu trả về (`func apply_damage(amount: float) -> bool:`).
- **Call Down, Signal Up:** Node cha gọi hàm node con; node con phát signal lên cha (hoặc qua `EventBus` nếu liên hệ thống).
- **Không dùng `class_name` trùng tên Autoload.**
- **Không lưu toàn bộ map vào file Save:** Chỉ ghi các chunk có `ChunkData.is_dirty == true`.
