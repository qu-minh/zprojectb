# Asset Manifest & Provenance — ZProjectB

## 1. Third-Party Licensed Pixel Art Pack
- **Source:** Post-Apocalyptic Pixel Art Asset Pack by TheLazyStone (`https://thelazystone.itch.io/post-apocalyptic-pixel-art-asset-pack`)
- **Location:** `assets/art/characters/`, `assets/art/enemies/`, `assets/art/objects/` (Buildable, Buildings, Container, Nature, Pickable, Vehicles, Windows), `assets/art/tiles/` (Backgrounds, Brick-Wall, Iron-Fence, Wire-Fence, Roof, Garbage, Buildings), `assets/art/ui/`
- **License:** Free for Non-Commercial Use; Commercial use requires payment (at least \$2 USD); No Redistribution. Full text in `docs/licenses/post_apocalyptic_asset_pack_LICENSE.txt`.

## 2. Project-Generated Pixel Art Assets (Custom Biomes & 36 Landmarks)
- **Custom Biomes Tileset:** `assets/art/tiles/custom_biomes_tileset.png` (256×96, 16×16 grid, procedural GDScript pixel art via `tools/generate_custom_world_assets.gd`)
- **Pixel City Pack (36 Landmarks):** `assets/art/objects/PixelCityPack/`
  - `city_port/` (9 PNGs): `skyscraper_overgrown`, `apartment_ruined`, `suburban_house_red`, `suburban_house_blue`, `city_stadium`, `port_gantry_crane`, `cargo_ship`, `passenger_airplane`, `coastal_lighthouse`
  - `industrial_volcano/` (9 PNGs): `nuclear_cooling_tower`, `industrial_factory`, `fuel_silo_tanks`, `power_pylon`, `radio_tower`, `volcano_active`, `military_watchtower`, `military_tent`, `charred_dead_tree`
  - `arctic/` (9 PNGs): `arctic_hangar`, `arctic_radar_dome`, `arctic_oil_rig`, `snow_log_cabin`, `snow_pine_tree`, `snow_mountain_peak`, `sea_ice_floe`, `arctic_humvee`, `survivor_campfire`
  - `desert_prison/` (9 PNGs): `desert_prison_hq`, `fortress_watchtower`, `oil_pumpjack`, `desert_oil_refinery`, `crashed_airplane_wreck`, `solar_panel_array`, `oasis_palm_cluster`, `desert_sandstone_ruins`, `freight_locomotive`
  - **Pipeline:** AI-drafted 3×3 sheets (`_raw/`, git/godot ignored via `.gdignore`) → deterministic magenta chroma-key removal + edge despill + nearest-neighbor crisp pixel scale via `tools/slice_pixel_packs.gd` → visual inspection & Godot headless integration test.
  - **Kitbash Palette Scene:** `src/world/maps/pixel_asset_palette.tscn`
