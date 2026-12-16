# Game Design Document (GDD) — ZProjectB

> Tài liệu khung để chốt phạm vi thiết kế game sinh tồn zombie bản đồ rộng trước khi mở rộng tính năng.

## 1. Tổng quan (High Concept)
- **Thể loại:** 2D Top-Down Open-World Zombie Survival (Pixel Art 16×16)
- **Vòng lặp cốt lõi (Core Loop):** Khám phá bản đồ rộng → Loot tài nguyên & vũ khí → Sinh tồn (HP / Hunger / Stamina / Đêm tối) → Xây dựng & gia cố căn cứ → Sống sót qua các đợt Zombie / Horde ngày càng mạnh.
- **Trải nghiệm mục tiêu:** Căng thẳng khi trời tối, tự do khám phá nhiều biome & khu vực POI, tiếng súng mang rủi ro thu hút zombie.

## 2. Thế giới & Bản đồ Rộng (Hybrid Chunk Streaming)
- **Kích thước Chunk:** `32×32` tiles (`512×512` px).
- **Biomes hiện có trong bộ asset:**
  - `Overgrown Suburbs` (Green): Cây cỏ, nhà dân, mật độ zombie trung bình.
  - `Dead Pine Forest` (Dark-Green): Rừng rậm, nhiều gỗ/đá, tầm nhìn hẹp.
  - `Scorched Wasteland` (Bleak-Yellow): Hoang mạc hậu tận thế, nhiều xe bỏ hoang & zombie nguy hiểm.
- **Danh sách POI thủ công dự kiến (`src/world/pois/` + `data/pois/`):**
  - [x] `starter_camp`: Trại sinh tồn ban đầu tại Chunk `(0, 0)`.
  - [ ] `gas_station`: Trạm xăng (nhiều xe, thùng nhiên liệu, loot trung bình).
  - [ ] `residential_block`: Khu nhà dân (thức ăn đóng hộp, băng gạc).
  - [ ] `police_checkpoint`: Trạm kiểm soát (súng lục, shotgun, đạn, mũ bảo hộ).

## 3. Thực thể & Chiến đấu
- **Nhân vật chính:** Di chuyển 4 hướng, chạy nhanh (Stamina + phát tiếng ồn), cận chiến (Bat/Punch), súng (Pistol/Shotgun/Rifle + băng đạn + nạp đạn), trang bị mũ bảo hộ (Helmet).
- **Chủng loại Zombie:**
  - `Zombie_Small` (Runner): Nhanh, máu thấp, nhạy tiếng ồn.
  - `Zombie_Big` (Brute): Chậm, máu trâu, sát thương phá công trình cao.
  - `Zombie_Axe` (Armed Walker): Cân bằng, tầm đánh dài hơn.

## 4. Hệ thống Sinh tồn & Căn cứ
- **Chỉ số:** Máu (HP), Đói (Hunger), Thể lực (Stamina).
- **Kho đồ (Inventory):** Lưới ô + Thanh Hotbar 5 ô, hỗ trợ chuyển đồ với Container/Xe.
- **Chế tạo (Crafting):** Chế tạo băng gạc, tường gỗ, cổng gỗ, tường gia cố (`CraftingRecipeData`).
- **Xây dựng (Building):** Đặt tường gỗ / tường gia cố / cổng theo lưới `16×16`, lưu delta vào từng Chunk.

## 5. Lộ trình Milestone đề xuất
- **Milestone 1 (Core Vertical Slice):** Hoàn thiện TileSet autotile + Combat cận chiến/bắn súng + Loot Container + Inventory UI.
- **Milestone 2 (Survival Loop):** Chế tạo + Xây căn cứ + Chu kỳ Ngày/Đêm ảnh hưởng độ hung hãn của Zombie + Save/Load full slot.
- **Milestone 3 (Open-World Content):** Thêm 5–8 POI thủ công, Minimap Fog-of-War, thời tiết mưa/sương mù, cân bằng âm thanh & tối ưu hiệu năng.
