# Forest Thrones — Complete Game Implementation Plan

> **Engine**: Godot 4.4+ · **Platform**: Mobile (iOS & Android) · **View**: 2.5D Isometric · **Players**: 32 (8 squads of 4)
>
> *"PUBG meets Among Us in a haunted forest — where your squadmate might kidnap you, steal your coins, and sell you to your enemies."*

---

## Master Project Structure

```
ForestThrones/
├── project.godot
├── export_presets.cfg
│
├── assets/
│   ├── sprites/
│   │   ├── tiles/                    # Isometric terrain tiles (128×64)
│   │   ├── resources/                # Harvestable resource sprites
│   │   ├── characters/               # Role sprite sheets (8-dir, all states)
│   │   ├── structures/               # Building sprites (all 10 types + upgrades)
│   │   ├── beasts/                    # Wolf, Raven, Boar, Stag sprites
│   │   ├── weapons/                   # Sword, bow, arrow, trap sprites
│   │   ├── effects/                   # Particles, auras, fire, curse tendrils
│   │   ├── ui/                        # HUD panels, minimap, ransom board, shop
│   │   └── cosmetics/                 # Battle pass skins (post-MVP)
│   ├── audio/
│   │   ├── sfx/                       # Combat, harvest, build, ambient
│   │   ├── music/                     # Phase-based ambient tracks
│   │   └── stings/                    # Legendary moment audio stings
│   ├── tilesets/
│   │   └── forest_tileset.tres
│   ├── fonts/                         # Hand-lettered style typography
│   └── shaders/                       # Custom visual shaders
│
├── scenes/
│   ├── main/
│   │   ├── main.tscn                  # Root scene — game bootstrap
│   │   ├── main.gd
│   │   └── loading_screen.tscn
│   ├── world/
│   │   ├── world.tscn                 # TileMapLayer world
│   │   ├── world.gd
│   │   └── zones/
│   │       ├── zone_data.gd
│   │       └── zone_manager.gd
│   ├── resources/
│   │   ├── resource_node.tscn
│   │   ├── resource_node.gd
│   │   ├── resource_data.gd
│   │   └── resource_spawner.gd
│   ├── lighting/
│   │   ├── day_night_cycle.tscn
│   │   ├── day_night_cycle.gd
│   │   └── point_light_source.tscn
│   ├── camera/
│   │   ├── game_camera.tscn
│   │   └── game_camera.gd
│   ├── minimap/
│   │   ├── minimap.tscn
│   │   ├── minimap.gd
│   │   └── fog_of_war.gdshader
│   ├── player/
│   │   ├── player.tscn
│   │   ├── player.gd
│   │   ├── player_stats.gd
│   │   ├── player_inventory.gd
│   │   ├── player_animation.gd
│   │   └── states/
│   │       ├── player_state_machine.gd
│   │       ├── idle_state.gd
│   │       ├── walk_state.gd
│   │       ├── harvest_state.gd
│   │       ├── combat_state.gd
│   │       ├── build_state.gd
│   │       ├── carry_state.gd
│   │       ├── downed_state.gd
│   │       └── dead_state.gd
│   ├── roles/
│   │   ├── role_data.gd
│   │   ├── archetype_data.gd
│   │   ├── ability_base.gd
│   │   └── archetypes/
│   │       ├── warlord.gd
│   │       ├── regent.gd
│   │       ├── beastlord.gd
│   │       ├── engineer.gd
│   │       ├── witch.gd
│   │       ├── herbalist.gd
│   │       ├── guardian.gd
│   │       ├── berserker.gd
│   │       ├── sapper.gd
│   │       ├── scout.gd
│   │       ├── archer.gd
│   │       └── builder.gd
│   ├── squad/
│   │   ├── squad.tscn
│   │   ├── squad.gd
│   │   └── traitor_token.gd
│   ├── structures/
│   │   ├── structure_base.tscn
│   │   ├── structure_base.gd
│   │   ├── structure_data.gd
│   │   ├── build_system.gd
│   │   ├── build_preview.gd
│   │   ├── fire_system.gd
│   │   └── buildings/
│   │       ├── hut.tscn / hut.gd
│   │       ├── hut_upgraded.tscn / hut_upgraded.gd
│   │       ├── wood_wall.tscn / wood_wall.gd
│   │       ├── stone_wall.tscn / stone_wall.gd
│   │       ├── cage_basic.tscn / cage_basic.gd
│   │       ├── cage_full.tscn / cage_full.gd
│   │       ├── mint.tscn / mint.gd
│   │       ├── watchtower.tscn / watchtower.gd
│   │       ├── workshop.tscn / workshop.gd
│   │       ├── bear_trap.tscn / bear_trap.gd
│   │       └── fire_pit.tscn / fire_pit.gd
│   ├── combat/
│   │   ├── combat_system.gd
│   │   ├── hitbox.tscn / hitbox.gd
│   │   ├── hurtbox.tscn / hurtbox.gd
│   │   ├── weapons/
│   │   │   ├── weapon_base.gd
│   │   │   ├── basic_sword.tscn / basic_sword.gd
│   │   │   ├── upgraded_sword.tscn / upgraded_sword.gd
│   │   │   ├── bow.tscn / bow.gd
│   │   │   ├── advanced_bow.tscn / advanced_bow.gd
│   │   │   └── arrow_projectile.tscn / arrow_projectile.gd
│   │   └── effects/
│   │       ├── hit_flash.gdshader
│   │       ├── knockback.gd
│   │       └── damage_number.tscn
│   ├── capture/
│   │   ├── capture_system.gd
│   │   ├── handcuff_action.gd
│   │   ├── carry_system.gd
│   │   ├── prison_system.gd
│   │   ├── prison_menu.tscn / prison_menu.gd
│   │   ├── lockpick_minigame.tscn / lockpick_minigame.gd
│   │   ├── interrogation_minigame.tscn / interrogation_minigame.gd
│   │   └── forced_labor.gd
│   ├── economy/
│   │   ├── coin_system.gd
│   │   ├── treasury.tscn / treasury.gd
│   │   ├── queen_mint.gd
│   │   ├── ransom_board.tscn / ransom_board.gd
│   │   ├── npc_vendor.tscn / npc_vendor.gd
│   │   ├── vendor_shop_ui.tscn / vendor_shop_ui.gd
│   │   ├── black_market.tscn / black_market.gd
│   │   ├── shipment_crate.tscn / shipment_crate.gd
│   │   └── coin_pickup.tscn / coin_pickup.gd
│   ├── beasts/
│   │   ├── beast_base.tscn / beast_base.gd
│   │   ├── beast_data.gd
│   │   ├── beast_ai.gd
│   │   ├── taming_system.gd
│   │   ├── companion_system.gd
│   │   ├── mutation_wave.gd
│   │   └── types/
│   │       ├── wolf.tscn / wolf.gd
│   │       ├── raven.tscn / raven.gd
│   │       ├── boar.tscn / boar.gd
│   │       └── stag.tscn / stag.gd
│   ├── curse/
│   │   ├── forest_curse.gd
│   │   ├── curse_aura.tscn / curse_aura.gd
│   │   └── curse_effects.gdshader
│   ├── zone_shrink/
│   │   ├── zone_shrink.tscn / zone_shrink.gd
│   │   └── dark_fog_wall.gdshader
│   ├── moments/
│   │   ├── moments_engine.gd
│   │   ├── moment_detector.gd
│   │   ├── cinematic_cut.tscn / cinematic_cut.gd
│   │   ├── clip_recorder.gd
│   │   ├── highlights_reel.tscn / highlights_reel.gd
│   │   └── share_screen.tscn / share_screen.gd
│   ├── progression/
│   │   ├── xp_system.gd
│   │   ├── level_up.tscn / level_up.gd
│   │   ├── battle_pass.tscn / battle_pass.gd
│   │   └── daily_quests.gd
│   ├── matchmaking/
│   │   ├── lobby.tscn / lobby.gd
│   │   ├── matchmaker.gd
│   │   ├── room_code.gd
│   │   └── leaderboard.tscn / leaderboard.gd
│   ├── tutorial/
│   │   ├── practice_island.tscn / practice_island.gd
│   │   └── tutorial_steps.gd
│   └── hud/
│       ├── hud.tscn / hud.gd
│       ├── stat_bars.tscn / stat_bars.gd
│       ├── inventory_panel.tscn / inventory_panel.gd
│       ├── role_indicator.tscn
│       ├── match_timer.tscn
│       ├── kill_feed.tscn
│       ├── traitor_reveal.tscn
│       ├── ransom_ticker.tscn
│       ├── post_match.tscn / post_match.gd
│       └── archetype_select.tscn / archetype_select.gd
│
├── scripts/
│   ├── autoload/
│   │   ├── game_manager.gd
│   │   ├── constants.gd
│   │   ├── event_bus.gd
│   │   ├── network_manager.gd
│   │   └── audio_manager.gd
│   ├── data/
│   │   ├── map_generator.gd
│   │   └── match_timeline.gd
│   └── networking/
│       ├── server.gd
│       ├── client.gd
│       ├── net_state_sync.gd
│       └── net_rpc_definitions.gd
│
├── resources/
│   ├── zone_definitions.tres
│   ├── resource_definitions.tres
│   ├── weapon_definitions.tres
│   ├── structure_definitions.tres
│   ├── beast_definitions.tres
│   ├── shop_inventory.tres
│   └── archetype_definitions.tres
│
└── tests/
    ├── test_map_generation.gd
    ├── test_combat.gd
    ├── test_economy.gd
    ├── test_capture.gd
    └── test_beast_ai.gd
```

---

## High-Fidelity Production & Visual Standards

To elevate *Forest Thrones* from a standard indie prototype to a high-quality, big-budget, commercial-ready mobile game for Apple App Store and Google Play Store, the following production and visual quality standards must be maintained across all development phases:

### 1. 2.5D Isometric Visual & Asset Standards
*   **Asset Resolutions**: 
    *   Target base DPI: 326–460 ppi (Retina/High-Density mobile screens).
    *   Isometric tiles: 256×128 pixel source graphics (scaled down to 128×64 in-game for crisp texture filtering).
    *   Character sprites: 256×256 px frames to capture rich details, accessory attachments, and facial expressions.
    *   Structure sprites: Up to 512×512 px for large landmarks (Cursed Throne, upgraded Huts) to maintain micro-details (wood grains, moss, stone cracks).
*   **Environment Assets**: 
    *   High-fidelity, hand-drawn isometric tiles for the 6 primary zones: Dense Forest, Open Clearing, Riverbed, Rocky Highlands, Swamp, and Cursed Throne.
    *   Visually distinct assets for the 10 structure types (and their upgraded forms) with built-in states for constructed, damaged, upgraded, and burning phases.
*   **Normal Mapping**: All isometric ground tiles, structures, and character sprites must feature custom normal maps (`_n.png`) to interact realistically with Godot's 2D dynamic lighting system. This creates volumetric shadows and highlights when lighting changes (e.g. fire pits, day/night cycles).
*   **Depth Sorting & Y-Sorting**: Godot 4 `TileMapLayer` y-sort rendering must be paired with custom height maps. Large structures (like watchtowers or trees) must use overlapping transparency maps and dynamic sorting anchors to prevent rendering clipping when characters walk behind them.

### 2. High-Quality Animations & Sprite Sheets
*   **Sprite Sheets**: Detailed, hand-painted sprite sheets for the 4 core player roles (King, Queen, Soldier A, Soldier B) and all 12 archetype variants. Each role/archetype requires distinct sheets with 8-directional animations for all states (walking, attacking, harvesting, downed, crawling, and dead) to ensure roles are visually identifiable from any angle.
*   **8-Directional Cycles**: Characters and beasts must have 8-directional sprite sheets for all common actions: `idle`, `walk`, `run`, `wounded_walk`, `critical_walk`, `harvest`, `melee_swing`, `aim_shoot`, `downed_crawl`, and `dead`.
*   **Framerate Targets**: Hand-painted keyframed sprites must target 24–30 FPS animation cycles for fluid combat and movement, avoiding the choppy look of 8–12 frame cycles.
*   **Dynamic Accessory Attachment**: Use skeleton-driven sprite rigging (e.g., Godot's 2D skeletons or custom bone systems) to attach weapons, cosmetic skins, and statuses (like ropes, chains, or bandages) dynamically, ensuring they align perfectly with character animations in all 8 directions.
*   **State Blending**: Smoothly blend sprite-sheet transitions using `AnimationTree` blend spaces (e.g. walk-to-wounded-limp transition) to prevent sudden frame snaps.

### 3. Screen Polish, Shaders, & Game Juice
*   **VFX Textures & Shaders**:
    *   **Custom Particle Textures**: Custom assets for dynamic particles, including flickering fire embers for burning bases, golden coin shimmers for treasury collections, dark animated curse tendrils with a red particle haze for cursed squads, and screen-edge damage vignette overlays.
    *   **Day/Night Transitions**: Color correction shaders adjusting contrast, saturation, and temperature dynamically (warm golden rays at sunset, desaturated moonlit blues at night).
    *   **Vignettes & Overlays**: Pulsing red screen-border vignettes during critical health, dark swirling smoke vignettes when inside the closing Cursed border.
    *   **Combat Feedback**: Screen freeze of 2–3 frames on heavy hits, screen shakes scaled by damage, hit-flash shaders on hurt entities, and particle-based numbers floating upward with physics-based bounces.
*   **Atmospheric Particles (GPU-driven)**:
    *   Dynamic wind-blown grass, floating leaves, fireflies at night, swamp mist, and glowing dust motes around the Cursed Throne.
    *   Building destruction: physical debris sprites scattering with gravity and friction, leaving behind permanent dust overlays.

### 4. UI Skinning & Polish
*   **UI Skinning**: Custom high-resolution textures and panel graphics (aged wood frames, dark iron borders, scroll-style boards, and hand-lettered typefaces) that fully override Godot's default control styles, ensuring the user interface matches the dark, haunted forest aesthetic.
*   **Juice & Micro-Animations**: Tappable UI elements must feature micro-animations (bounce-on-press, hover glows, and smooth transitions) alongside haptic feedback to feel alive.

### 5. High-Fidelity Audio System (Foley & Dynamic Soundscapes)
*   **Dynamic Music System**: The soundtrack must be structured into stem layers (ambient, tension, combat, victory/defeat) that fade in/out based on threat level, player HP, day/night phase, and geographical zone. (Implementation can be completed post-MVP).
*   **Foley System**: Footstep sounds must change based on terrain tiles (grass, stone highlands, swamp mud, water wade). Unique SFX for physical interactions (wood chopping, stone mining, cage latch clicks, metal chains).
*   **Moments Audio Stings**: Triumphant, tragic, or dramatic orchestration layers playing synchronously with the 3-second Legendary Moments cinematic slow-motion effect.

### 6. Production Backend & Scale Infrastructure
*   **Platform Auth**: Integrated native Apple Sign-In and Google Play Games Sign-In with OAuth validation.
*   **Multiplayer Backend**: Replace standalone network client/server definitions with Nakama or PlayFab backend SDKs to manage:
    *   Global matchmaking MMR ladders.
    *   Encrypted cloud saves for Battle Pass progression and player profiles.
    *   Secure in-app purchases (IAP) validation.
*   **Dedicated Servers**: Match servers hosted on auto-scaling server groups (AWS GameLift, Agones on Kubernetes, or Hathora) to ensure low ping (under 60ms) worldwide. (Deployment to be configured post-MVP).

### 7. Mobile Optimization & Device Profiling
*   **Battery & Thermal Control**: High/Medium/Low graphic presets adjusting shadow rendering, particle density, normal mapping, and capping frame rate at 30 or 60 FPS to prevent thermal throttling on mid-range devices.
*   **Safe Areas & Aspect Ratios**: UI anchors that dynamically adjust to prevent overlap with camera notches, speaker slits, and screen corners across modern phone aspect ratios (16:9 to 21:9).

---

## Open Questions (All Phases)

1. **Godot version** — Do you have Godot 4.4 installed? Which exact version?
2. **Project location** — Should the project live at `d:\Game Dev\ForestThrones\`?
3. **Initial map size** — Start with 64×64 for fast iteration, or full 200×200?
4. **Networking** — Use Godot's built-in `MultiplayerAPI` with `ENetMultiplayerPeer` or a third-party solution (e.g., Nakama, Steam)?
5. **Mobile touch input** — Virtual joystick + tap, or tap-to-move pathfinding?

---

# PHASE 1 — MAP & WORLD

> **Deliverable**: Playable isometric world with zone tiles, resource nodes, day/night lighting cycle, and minimap.

---

### 1.1 — Project Foundation & Constants

#### [NEW] project.godot
- Godot 4.4 project configuration
- Window size: 1280×720 (landscape mobile aspect ratio)
- Stretch mode: `canvas_items`, aspect: `expand`
- Autoload singletons: `GameManager`, `Constants`, `EventBus`
- Renderer: `mobile` (for target platform compatibility)
- Input map:
  - `move_up` / `move_down` / `move_left` / `move_right` (WASD + arrow keys)
  - `interact` (E key / tap)
  - `build_mode` (B key)
  - `attack` (left click / tap)
  - `block` (right click / hold)
  - `ability_active` (Q key)
  - `minimap_toggle` (M key)
  - `cancel` (Escape)

#### [NEW] constants.gd
```gdscript
extends Node

# Map
const GRID_SIZE := Vector2i(64, 64)  # Scale to 200×200 for production
const TILE_SIZE := Vector2i(128, 64) # 2:1 isometric diamond

# Enums
enum ZoneType { DROP_ZONE, DENSE_FOREST, OPEN_CLEARING, RIVERBED,
                ROCKY_HIGHLANDS, SWAMP, CURSED_THRONE }
enum ResourceType { WOOD, STONE, FOOD, WATER, METAL, HERBS }
enum DayPhase { DAWN, DAY, DUSK, NIGHT }
enum Role { KING, QUEEN, SOLDIER_A, SOLDIER_B }
enum GameState { LOADING, LOBBY, PLAYING, POST_MATCH }

# Day/Night
const DAY_DURATION := 480.0    # 8 minutes in seconds
const NIGHT_DURATION := 240.0  # 4 minutes in seconds
const FULL_CYCLE := 720.0      # 12 minutes total

# Match
const MATCH_DURATION := 1500.0 # 25 minutes
const ZONE_SHRINK_START := 1020.0 # Minute 17
const ZONE_SHRINK_RATE := 30.0 # 1 tile per 30 seconds
const ZONE_SHRINK_DAMAGE := 2.0 # 2 HP/s
```

#### [NEW] game_manager.gd
- Singleton managing global game state
- `match_time: float` — counts up from 0 to 1500 (25 min)
- `game_state: GameState` — state machine: LOADING → LOBBY → PLAYING → POST_MATCH
- `current_day_time: float` — cycles 0.0 → 1.0 across the 12-min day/night cycle
- `squads: Array[Squad]` — all 8 squads in the match
- `_process(delta)`: advances match timer, emits `EventBus.match_tick` every second
- Match timeline event triggers (mutation waves at min 8/16, crate drops at min 10/20, etc.)

#### [NEW] event_bus.gd
Global signal bus for decoupled communication between all systems:
```gdscript
# World
signal resource_harvested(resource_type, amount, position)
signal zone_entered(player, zone_type)
signal day_phase_changed(phase: Constants.DayPhase)

# Combat
signal player_damaged(attacker, target, damage)
signal player_downed(player)
signal player_killed(player, killer)
signal player_respawned(player)

# Capture
signal player_handcuffed(captor, captive)
signal player_imprisoned(captor, captive, cage)
signal prisoner_escaped(prisoner, method)
signal ransom_posted(captor_squad, prisoner, amount)
signal ransom_paid(payer_squad, prisoner, amount)
signal ransom_outbid(bidder_squad, prisoner, amount)
signal prisoner_executed(executor, prisoner)

# Economy
signal coins_earned(squad, amount, source)
signal coins_spent(squad, amount, target)
signal treasury_destroyed(squad, scatter_amount)
signal treasury_stolen(thief, squad, amount)

# Traitor
signal traitor_activated(player)
signal traitor_revealed(player)
signal traitor_defected(player, new_squad)

# Beasts
signal beast_tamed(player, beast_type)
signal beast_died(beast, cause)
signal beast_sacrifice(beast, saved_player)
signal mutation_wave_started(wave_number)

# Curse
signal forest_curse_triggered(squad, trigger_type)
signal forest_curse_ended(squad)

# Moments
signal legendary_moment(moment_type, involved_players)

# Progression
signal xp_awarded(player, amount, reason)
signal level_up(player, new_level)

# Match
signal match_tick(time_seconds)
signal match_started()
signal match_ended(winning_squad)
signal zone_shrink_started()
signal zone_shrink_tick(new_boundary_radius)
```

---

### 1.2 — Isometric Grid World

#### [NEW] world.tscn
Scene tree:
```
World (Node2D, y_sort_enabled = true)
├── GroundLayer (TileMapLayer)          — Base terrain tiles
├── ObjectLayer (TileMapLayer)          — Trees, rocks, static objects (y-sorted)
├── CanopyLayer (TileMapLayer)          — Overhead canopy (renders above characters)
├── ResourceNodes (Node2D)              — Interactive harvestable Area2D nodes
├── Structures (Node2D, y_sort_enabled) — Player-built structures
├── Entities (Node2D, y_sort_enabled)   — Players, NPCs, beasts
├── Effects (Node2D)                    — Particles, projectiles
├── DayNightCycle                       — CanvasModulate + controller
├── ZoneShrinkOverlay                   — Dark fog wall (activates min 17)
└── GameCamera (Camera2D)               — Smooth-follow camera
```

#### [NEW] world.gd
- `_ready()`: Calls `MapGenerator.generate(self)` to populate all layers
- `get_zone_at(grid_pos: Vector2i) → Constants.ZoneType`
- `get_terrain_at(grid_pos: Vector2i) → int` (tile ID)
- `is_walkable(grid_pos: Vector2i) → bool`
- `get_movement_modifier(grid_pos: Vector2i) → float` (1.0 normal, 0.8 swamp)
- `grid_to_world(grid_pos: Vector2i) → Vector2` (isometric screen position)
- `world_to_grid(world_pos: Vector2) → Vector2i`

#### [NEW] map_generator.gd
Procedural generation within fixed zone boundaries:
- Uses `FastNoiseLite` for organic terrain variation within zones
- Zone layout (scaled to grid size):
  - 8 Drop Zones at edges (equidistant around perimeter, 6×6 tiles each)
  - Dense Forest at center-north and center-south (large regions)
  - 4 Open Clearings at mid-map (10×10 each)
  - Riverbed along east and west edges (3-tile-wide water strips)
  - Rocky Highlands at NW and SE (elevated terrain)
  - Swamp at NE (movement penalty zone)
  - Cursed Throne at dead center (3×3 landmark area)
  - 2 NPC Vendor locations at mid-map with 3-tile neutral radius
- Terrain weights per zone:
  - Dense Forest: 70% dark grass, 20% root tiles, 10% dirt
  - Open Clearing: 80% light grass, 15% flower grass, 5% dirt
  - Rocky Highlands: 60% stone, 30% gravel, 10% dirt
  - Swamp: 70% mud, 20% shallow water, 10% moss
  - Riverbed: 90% water, 10% riverbank
- Resource node placement: calls `ResourceSpawner` per zone with density config

#### [NEW] forest_tileset.tres
- Tile Shape: `Isometric`
- Tile Size: `128×64`
- Tile Layout: `Diamond Down`
- Terrain sets for auto-tiling transitions (grass↔dirt, grass↔stone, land↔water)
- Custom data layers:
  - `zone_type: int` — zone enum
  - `walkable: bool` — navigation passability
  - `resource_spawn_weight: float` — probability of resource nodes
  - `elevation: int` — 0 (ground), 1 (highland) — affects visibility
- Physics layers:
  - Layer 1: Terrain collision (water = blocks, walls = blocks)
  - Layer 2: Structure collision
- Navigation layers: walkable terrain for beast AI pathfinding

#### [NEW] game_camera.gd
- Smooth follow: `position = position.lerp(target.position, 5.0 * delta)`
- Edge panning: when finger/mouse at screen edge, pan camera
- Zoom: pinch-to-zoom on mobile, scroll wheel on desktop (1.0× – 3.0×)
- Bounds: clamped to world map edges
- Shake: `shake(intensity, duration)` for combat hit feedback

---

### 1.3 — Resource Nodes

#### [NEW] resource_data.gd
Custom `Resource` class for resource type definitions:
```gdscript
class_name ResourceData extends Resource

@export var type: Constants.ResourceType
@export var display_name: String
@export var yield_amount: int = 1
@export var harvest_hits: int = 3
@export var harvest_time_per_hit: float = 0.5
@export var respawn_time: float = 60.0
@export var harvest_animation: String  # "chop", "mine", "forage", "collect"
@export var sprite_variants: Array[Texture2D]
@export var valid_zones: Array[Constants.ZoneType]
```

GDD resource specs baked in as `.tres` files:

| Resource | yield | hits | respawn | zones |
|----------|-------|------|---------|-------|
| Wood (tree) | 3 | 5 | 60s | All except Riverbed |
| Stone (outcrop) | 2 | 4 | 90s | Mid-map, Rocky Highlands |
| Food (bush) | 1 | 2 | 45s | Clearings, forest edges |
| Water (river) | 1 | 1 | constant | Riverbed only |
| Metal (ore vein) | 1 | 6 | 120s | Rocky Highlands (rare) |
| Herbs | 1 | 2 | 80s | Swamp, shaded tiles |

#### [NEW] resource_node.tscn
```
ResourceNode (Area2D)
├── Sprite2D                     — Visual (tree/rock/bush, random variant)
├── CollisionShape2D             — Interaction detection area
├── AnimationPlayer              — Shake on hit, deplete, respawn animations
├── InteractPrompt (Label)       — "Tap to harvest" (shows when player in range)
├── ProgressBar                  — Harvest progress (HP remaining)
├── RespawnTimer (Timer)         — Countdown to respawn
└── Particles (GPUParticles2D)   — Wood chips / stone dust / leaf burst on hit
```

#### [NEW] resource_node.gd
State machine: `AVAILABLE → HARVESTING → DEPLETED → RESPAWNING → AVAILABLE`
- `try_harvest(player) → bool`: Checks player is in range, reduces HP, plays hit anim
- `_on_hp_depleted()`: Plays disappear anim, yields resources, starts respawn timer
- `_on_respawn_timer_timeout()`: Plays regrow anim, resets state to AVAILABLE
- Emits `EventBus.resource_harvested(type, amount, global_position)`

#### [NEW] resource_spawner.gd
- `spawn_resources_for_zone(zone: ZoneData, parent: Node2D)`
- Reads density from zone config, places resource nodes at valid grid cells
- Minimum spacing: 2 tiles between same-type nodes
- Random rotation/variant selection for visual variety

---

### 1.4 — Day/Night Lighting Cycle

#### [NEW] day_night_cycle.gd
GDD: 8-min day / 4-min night = 12-min full cycle

```gdscript
var cycle_gradient := Gradient.new()
# 0.0=midnight, 0.17=dawn, 0.33=sunrise, 0.67=sunset, 0.83=dusk, 1.0=midnight
# Colors from GDD: deep forest greens, ember golds, moonlit purples, charcoal shadows

var time_of_day: float = 0.33  # Start at morning
const CYCLE_SPEED := 1.0 / 720.0  # 720 seconds per full cycle

func _process(delta):
    time_of_day = fmod(time_of_day + delta * CYCLE_SPEED, 1.0)
    ambient_light.color = cycle_gradient.sample(time_of_day)
    _update_phase()
    _update_shadows()
    _update_star_overlay()
```

- Color stops: Dawn (warm gold) → Day (full white) → Dusk (orange-purple) → Night (deep blue-grey `Color(0.15, 0.15, 0.35)`)
- Night: stars fade in, vision range reduced (15 tiles → 8 tiles)
- Shadow direction rotates with sun position
- Emits `EventBus.day_phase_changed(phase)` on transitions

#### [NEW] point_light_source.tscn
Reusable light source for Fire Pits, torches, burning structures:
```
PointLightSource (Node2D)
├── PointLight2D            — Warm orange light with animated flicker
├── AnimationPlayer          — Flicker intensity animation
└── Sprite2D                 — Optional flame sprite
```
- `light_color: Color = Color(1.0, 0.7, 0.3)` (warm fire)
- `flicker_range: float = 0.15` (intensity variation)
- `radius: float = 200.0` (pixel radius)
- Critical during night phase — only light sources reveal nearby area

---

### 1.5 — Drop Zones & NPC Vendor Locations

#### [NEW] zone_data.gd
```gdscript
class_name ZoneData extends Resource

@export var zone_type: Constants.ZoneType
@export var display_name: String
@export var grid_rect: Rect2i
@export var terrain_weights: Dictionary  # {tile_id: weight}
@export var resource_types: Array[Constants.ResourceType]
@export var resource_density: float      # nodes per 10 tiles
@export var movement_modifier: float = 1.0
@export var elevation: int = 0
@export var marker_color: Color          # For minimap display
```

#### [NEW] zone_manager.gd
Placement per GDD Section 3:

**8 Drop Zones** — equidistant at map edges:
- Each 6×6 tile area with colored team flag sprite
- Starting positions for squads (equidistant around perimeter)

**2 NPC Vendor Locations** — fixed mid-map:
- Vendor stall sprite with `Area2D` interaction zone
- 3-tile neutral radius with distinct ground tiles (stone paving)
- Placeholder NPC character (non-interactive until Phase 5)

**Cursed Throne** — dead center:
- Large landmark sprite (dark ornate throne, 3×3 tiles)
- `Area2D` for throne interaction (hold for 60s = 50 coins — Phase 5)
- Purple ambient glow particle effect

**Black Market spawn points** — 4 possible random locations (used Phase 5)
**Shipment Crate drop points** — marked on map data (used Phase 5)

---

### 1.6 — Minimap with Fog of War

#### [NEW] minimap.tscn
```
MinimapUI (CanvasLayer, layer = 10)
└── PanelContainer (dark iron/wood frame)
    ├── SubViewportContainer (200×200 pixels)
    │   └── SubViewport
    │       ├── MinimapCamera (Camera2D, orthographic, zoom = 0.1)
    │       └── MinimapIcons (Node2D)
    │           ├── PlayerDot (Sprite2D, green)
    │           ├── SquadDots (Node2D)        — Teammate positions
    │           ├── VendorIcons (Node2D)       — Gold coin markers
    │           └── ThroneIcon (Sprite2D)      — Purple marker at center
    └── FogOverlay (TextureRect + fog_of_war.gdshader)
```

#### [NEW] minimap.gd
- Updates minimap camera to follow player
- Zone color rendering:
  - Dense Forest = `Color(0.1, 0.3, 0.1)` (dark green)
  - Open Clearing = `Color(0.3, 0.6, 0.2)` (light green)
  - Riverbed = `Color(0.2, 0.3, 0.7)` (blue)
  - Rocky Highlands = `Color(0.5, 0.5, 0.5)` (grey)
  - Swamp = `Color(0.3, 0.3, 0.1)` (brown-green)
  - Cursed Throne = `Color(0.5, 0.1, 0.3)` (purple-red)
- Zone shrink boundary circle (red, inactive until min 17)

#### [NEW] fog_of_war.gdshader
Tile-based fog with 3 states:
```glsl
shader_type canvas_item;
uniform sampler2D fog_data;  // R = 0.0 unexplored, 0.5 explored, 1.0 visible
uniform vec4 fog_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform vec4 explored_color : source_color = vec4(0.0, 0.0, 0.0, 0.6);

void fragment() {
    float fog_val = texture(fog_data, UV).r;
    if (fog_val > 0.9) { COLOR = vec4(0.0); }           // Visible = transparent
    else if (fog_val > 0.4) { COLOR = explored_color; }  // Explored = semi-dark
    else { COLOR = fog_color; }                           // Unexplored = opaque
}
```
- Player reveals tiles in radius: 15 tiles (day) / 8 tiles (night)
- Explored tiles persist as semi-transparent
- Updated each frame via `ImageTexture` from a grid data array

---

### 1.7 — Test Player (Phase 1 validation only)

#### [NEW] player.tscn
```
Player (CharacterBody2D)
├── Sprite2D                    — Placeholder character
├── CollisionShape2D            — Physics body (circle at feet)
├── InteractArea (Area2D)       — Detects nearby resource nodes (3-tile radius)
│   └── CollisionShape2D
├── AnimationPlayer             — Walk cycle (8-direction placeholder)
└── PointLight2D                — Small light (visible at night)
```

#### [NEW] player.gd
- 8-directional isometric movement: converts WASD to isometric vectors
  ```gdscript
  var iso_up := Vector2(1, -0.5).normalized()
  var iso_right := Vector2(1, 0.5).normalized()
  ```
- Base speed: 200 px/s, modified by `world.get_movement_modifier(grid_pos)`
- Interact: press E when near resource node → calls `resource_node.try_harvest(self)`
- Basic inventory: `Dictionary` counting resources by type
- Fog of war: reports position to minimap each frame

---

### Phase 1 — Art Assets to Generate

| Asset | Size | Description |
|-------|------|-------------|
| Ground tiles × 5 | 128×64 | Forest grass, dirt, stone, swamp mud, water |
| Tree variants × 3 | 128×192 | Dark forest trees with thick trunks |
| Stone outcrop × 2 | 128×128 | Grey rock formations |
| Berry bush × 2 | 128×96 | Forageable bushes |
| Water source | 128×64 | River tile with flow effect |
| Ore vein | 128×96 | Metal-streaked rock |
| Herb plant | 64×64 | Glowing swamp herbs |
| Cursed Throne | 256×256 | Dark ornate throne landmark |
| NPC Vendor tent | 128×160 | Market stall |
| Drop zone flag | 64×128 | Colored squad banner |
| Player placeholder | 64×64 × 8 | 8-direction walk sprite sheet |

### Phase 1 — Verification

| Test | Method |
|------|--------|
| Grid generates correctly | Run project → world loads with visible terrain |
| Zone layout matches GDD | Walk to each zone → terrain changes correctly |
| Resource nodes work | Tap tree → shake → deplete → wait → respawn |
| Day/night cycles | Watch ambient light transition through all 4 phases |
| Minimap works | Move around → minimap tracks position, fog reveals |
| Camera follows player | Move → camera smoothly follows |
| Movement speed correct | Walk into swamp → speed reduces 20% |

---

# PHASE 2 — CHARACTERS & TRAITOR

> **Deliverable**: All 4 roles with stats, archetype selection, Traitor Token assignment, HP/Hunger/Thirst survival systems.

---

### 2.1 — Player Character Entity

#### [MODIFY] player.tscn
Expand from test player to full character entity:
```
Player (CharacterBody2D)
├── Sprite2D                        — Role-specific sprite (8-dir, all animation states)
├── CollisionShape2D                — Physics body at feet
├── RoleIcon (Sprite2D)             — Floats above head showing role
├── TraitorIcon (Sprite2D)          — Red icon (hidden, shown 30s after activation)
├── InteractArea (Area2D)           — Nearby interaction detection
├── HitboxPivot (Node2D)            — Weapon hitbox attachment point
├── Hurtbox (Area2D)                — Damage reception area
├── AnimationPlayer                 — All animation states
├── AnimationTree                   — State machine blending
├── PlayerStateMachine (Node)       — FSM controller
├── PointLight2D                    — Night visibility light
├── AudioStreamPlayer2D             — Footsteps, grunts
└── NameLabel (Label)               — Player name above character
```

#### [MODIFY] player.gd
Full player controller:
- References `PlayerStats`, `PlayerInventory`, `PlayerAnimation`
- Input handling delegated to current state (`PlayerStateMachine`)
- Role and archetype stored, abilities bound
- Networked: position, state, HP synced via `MultiplayerSynchronizer`

#### [NEW] player_stats.gd
Per GDD Section 8 — Survival Stats:
```gdscript
var hp: float = 100.0          # 0-100, no natural decay
var hunger: float = 100.0      # -1 per 8 seconds
var thirst: float = 100.0      # -1 per 6 seconds

var hp_state: HPState          # HEALTHY/WOUNDED/CRITICAL/DOWNED/DEAD
```

HP state thresholds (GDD Section 9):
| State | HP Range | Effect |
|-------|----------|--------|
| Healthy | 100–41 | Full speed, no visual change |
| Wounded | 40–11 | Speed −20%, visible limp animation |
| Critical | 10–1 | Speed −40%, screen pulses red |
| Downed | 0 | Crawl only (20 px/s), bleeds 1 HP/3s, capturable |
| Dead | — | Respawn at Hut after 15s (King: 30s). No Hut = eliminated |

Hunger/Thirst consequences:
- Hunger at 0: HP drains −1 per 3 seconds
- Thirst at 0: HP drains −1 per 2 seconds (worse)

#### [NEW] player_inventory.gd
```gdscript
var resources: Dictionary = {
    Constants.ResourceType.WOOD: 0,
    Constants.ResourceType.STONE: 0,
    Constants.ResourceType.FOOD: 0,
    Constants.ResourceType.WATER: 0,
    Constants.ResourceType.METAL: 0,
    Constants.ResourceType.HERBS: 0,
}
var coins: int = 0
var equipped_weapon: WeaponBase = null
var items: Array = []  # Bandages, potions, keys, etc.
var max_carry: int = 30  # Modified by Regent archetype (+50%)
```

#### [NEW] player_animation.gd
- Manages `AnimationTree` with `StateMachinePlayback`
- States: `idle`, `walk`, `run`, `harvest_chop`, `harvest_mine`, `harvest_forage`, `attack_melee`, `attack_ranged`, `block`, `downed`, `crawl`, `carried`, `dead`
- 8-directional sprite selection based on movement vector
- Role-specific walk cycles (King = heavy, Scout = quick)
- Wounded state: limp animation blended in
- Critical state: red pulse overlay shader

---

### 2.2 — Player State Machine

#### [NEW] player_state_machine.gd
Finite State Machine pattern:
```gdscript
var states: Dictionary = {}
var current_state: PlayerState

func transition_to(state_name: String, params: Dictionary = {}):
    current_state.exit()
    current_state = states[state_name]
    current_state.enter(params)
```

#### States (each a separate .gd file):

| State | Description | Transitions To |
|-------|-------------|---------------|
| **IdleState** | Standing still, can interact | Walk, Harvest, Combat, Build, Downed |
| **WalkState** | 8-dir isometric movement | Idle, Harvest, Combat, Build, Carry, Downed |
| **HarvestState** | Interacting with resource node | Idle (on complete/cancel) |
| **CombatState** | Attacking/blocking with weapon | Idle, Walk, Downed |
| **BuildState** | Placing structures on grid | Idle (on place/cancel) |
| **CarryState** | Carrying a captured prisoner | Idle (on imprison), Walk (slow, 60% speed) |
| **DownedState** | 0 HP, crawling, bleeds, capturable | Dead (30s), Captured |
| **DeadState** | Waiting for respawn | Idle (on respawn at Hut) |

---

### 2.3 — Roles & Archetypes

#### [NEW] role_data.gd
```gdscript
class_name RoleData extends Resource

@export var role: Constants.Role
@export var display_name: String
@export var base_hp: float = 100.0
@export var hp_modifier: float = 1.0
@export var speed_modifier: float = 1.0
@export var damage_modifier: float = 1.0
@export var respawn_time: float = 15.0
@export var description: String
@export var capture_effect: String  # What happens when this role is captured
@export var available_archetypes: Array[ArchetypeData]
```

Role definitions from GDD Section 4:

| Role | HP Mod | Speed | Damage | Respawn | Unique |
|------|--------|-------|--------|---------|--------|
| King | ×1.3 (130 HP) | ×0.95 | ×1.2 | 30s | Strongest fighter, squad anchor |
| Queen | ×0.8 (80 HP) | ×1.0 | ×0.8 | 15s | Passive coin income, +30% craft speed |
| Soldier A | ×1.1 (110 HP) | ×0.9 | ×1.1 | 15s | Frontline tank, shields others |
| Soldier B | ×0.9 (90 HP) | ×1.15 | ×0.9 | 15s | Scout, speed, ranged, fast build |

#### [NEW] archetype_data.gd
```gdscript
class_name ArchetypeData extends Resource

@export var archetype_name: String
@export var parent_role: Constants.Role
@export var active_ability_name: String
@export var active_ability_description: String
@export var active_cooldown: float
@export var passive_ability_name: String
@export var passive_ability_description: String
@export var icon: Texture2D
```

#### [NEW] ability_base.gd
Base class for all archetype abilities:
```gdscript
class_name AbilityBase extends Node

@export var cooldown: float = 30.0
var is_ready: bool = true
var owner_player: CharacterBody2D

func activate(params: Dictionary = {}) -> bool:
    if not is_ready: return false
    _execute(params)
    is_ready = false
    await get_tree().create_timer(cooldown).timeout
    is_ready = true
    return true

func _execute(_params: Dictionary):
    pass  # Override in subclass
```

#### All 12 Archetype Scripts:

**King Archetypes:**
| Archetype | Active | Passive |
|-----------|--------|---------|
| **Warlord** | Rally Cry: squad within 10 tiles +20% speed+dmg for 8s (45s CD) | War Banner: place flag, +15% squad dmg within 8 tiles |
| **Regent** | Tax Edict: all coin sources +50% for 20s (90s CD) | Stockpile: carry +50% resources |
| **Beastlord** | Tame wild animals. Tamed beast stats +30% | Pack Leader: while companion alive, +15% move speed |

**Queen Archetypes:**
| Archetype | Active | Passive |
|-----------|--------|---------|
| **Engineer** | Overclock: squad builds 50% time for 15s (60s CD) | Trap Master: traps +40% dmg, build 2× faster |
| **Witch** | Hex: target −30% speed −20% dmg for 10s (30s CD) | Curse Ward: once per match auto-remove Forest Curse |
| **Herbalist** | Brew: craft potion from 2 herbs instead of 3, restores 35 HP | Mend: squadmates within 5 tiles of base regen +2 HP/s |

**Soldier A Archetypes:**
| Archetype | Active | Passive |
|-----------|--------|---------|
| **Guardian** | Shield Wall: block 60% melee, cannot attack (hold) | Taunt: every 40s force nearest enemy to attack you for 5s |
| **Berserker** | Frenzy: 6s double attack speed, knockback-immune (2 min CD) | Bloodlust: +5% dmg per kill, stacks to +40% |
| **Sapper** | Demolish: destroy any structure in 3s (20s CD) | Trap Disarm: safely remove enemy bear traps |

**Soldier B Archetypes:**
| Archetype | Active | Passive |
|-----------|--------|---------|
| **Scout** | Flare: reveal enemies within 20 tiles on minimap for 30s | Stealth: invisible on enemy minimap when not attacking |
| **Archer** | Volley: fire 3 arrows in spread (4s CD) | Eagle Eye: +50% ranged dmg at 6+ tile range |
| **Builder** | Rapid Build: all structures 3× faster, can build while moving | Blueprint: copy enemy structure, build for 50% cost |

Each archetype is a separate `.gd` extending `AbilityBase` with `_execute()` implementing the specific ability logic.

---

### 2.4 — Archetype Selection Screen

#### [NEW] archetype_select.tscn
Pre-match UI screen:
```
ArchetypeSelect (Control)
├── Background (TextureRect)       — Dark forest atmospheric background
├── RoleHeader (Label)             — "You are the KING" / "QUEEN" etc.
├── ArchetypeCards (HBoxContainer)
│   ├── Card1 (PanelContainer)     — Archetype icon, name, ability preview
│   ├── Card2 (PanelContainer)
│   └── Card3 (PanelContainer)
├── AbilityPreview (VBoxContainer)  — Detailed ability description
├── ConfirmButton (Button)         — "Lock In" button
└── Timer (Label)                  — 30-second selection countdown
```

#### [NEW] archetype_select.gd
- Displays 3 archetypes for the assigned role
- Card hover: shows detailed active + passive ability descriptions
- 30-second timer: auto-selects first archetype if not chosen
- Emits selection to server, locks choice

---

### 2.5 — Squad & Traitor Token

#### [NEW] squad.gd
```gdscript
class_name Squad extends Node

var squad_id: int
var team_color: Color
var members: Array[Player] = []  # Always 4
var treasury: Treasury
var traitor_player: Player  # Server-only knowledge
var is_eliminated: bool = false
var hut: Hut = null
var structures: Array[StructureBase] = []

func get_king() -> Player
func get_queen() -> Player
func get_alive_count() -> int
func has_hut() -> bool
func is_queen_alive_at_base() -> bool
```

#### [NEW] traitor_token.gd
Per GDD System 1 — The Traitor Token:
```gdscript
# Server assigns exactly 1 Traitor Token per squad at match start
var is_traitor: bool = false
var is_rogue: bool = false  # Activated state
var rogue_timer: float = 0.0
const ICON_REVEAL_DELAY := 30.0  # 30s before squadmates see red icon

func activate_rogue_state():
    is_rogue = true
    rogue_timer = 0.0
    # Unlock abilities: attack squad, steal treasury, sell allies, release prisoners, defect
    EventBus.traitor_activated.emit(owner_player)

func _process(delta):
    if is_rogue:
        rogue_timer += delta
        if rogue_timer >= ICON_REVEAL_DELAY:
            # Show red traitor icon to squadmates
            traitor_icon.visible = true
```

Rogue State abilities:
- Attack own squadmates (friendly fire enabled)
- Steal treasury: 3-second interaction at chest → takes all coins
- Sell squadmate to enemies: carry downed ally to enemy cage
- Release enemy prisoners: open own squad's cage
- Defect to another squad: join enemy squad (if they have <4 members)

---

### 2.6 — HUD: Survival Stat Bars

#### [NEW] stat_bars.tscn
```
StatBars (VBoxContainer)
├── HPBar (TextureProgressBar)      — Red/green, pulse effect at critical
├── HungerBar (TextureProgressBar)  — Orange/brown
├── ThirstBar (TextureProgressBar)  — Blue
└── XPBar (TextureProgressBar)      — Gold (added Phase 8)
```

#### [NEW] stat_bars.gd
- Subscribes to player stat changes
- Smooth animated fill transitions
- Warning flash when stat below 20%
- Critical pulse shader when HP < 10
- Death skull icon when any stat hits 0

---

### Phase 2 — Art Assets

| Asset | Description |
|-------|-------------|
| King sprite sheet | 64×64, 8-dir, idle/walk/attack/down/dead, 3 archetype variants |
| Queen sprite sheet | Same structure as King, lighter build |
| Soldier A sprite sheet | Bulky, shield-bearing, 3 variants |
| Soldier B sprite sheet | Lean, agile, bow-carrying, 3 variants |
| Role icons × 4 | Crown, crafting hammer, shield, eye — float above heads |
| Traitor icon | Red dagger/skull — appears after activation |
| Archetype cards × 12 | Card art for selection screen |
| Stat bar textures | Iron-framed progress bars (HP/Hunger/Thirst) |

### Phase 2 — Verification

| Test | Method |
|------|--------|
| All 4 roles have distinct stats | Spawn each role → verify HP, speed, damage modifiers |
| 8-directional animation works | Move in all directions → sprite faces correctly |
| Hunger decays at −1/8s | Wait → hunger bar drops → at 0 → HP drains |
| Thirst decays at −1/6s | Wait → thirst drains faster than hunger |
| HP states trigger correctly | Take damage → wounded limp → critical pulse → downed crawl |
| Archetype select works | Pre-match → see 3 cards → select → ability bound |
| Traitor Token assigned | Server assigns 1 per squad → only token holder sees it |
| Rogue activation works | Activate → 30s delay → icon appears to squad |

---

# PHASE 3 — BUILDINGS

> **Deliverable**: Grid-based building system, all 10 structures, fire spread, hut migration.

---

### 3.1 — Build Mode & Ghost Preview

#### [NEW] build_system.gd
Autoload or player component for construction:
```gdscript
var is_building: bool = false
var selected_structure: StructureData
var preview_node: BuildPreview

func enter_build_mode(structure_data: StructureData):
    is_building = true
    selected_structure = structure_data
    preview_node.show_preview(structure_data)

func _input(event):
    if is_building and event is InputEventMouseButton:
        var grid_pos = world.world_to_grid(get_global_mouse_position())
        if can_build_at(grid_pos):
            place_structure(grid_pos)

func can_build_at(grid_pos: Vector2i) -> bool:
    # Check: walkable terrain, no existing structure, player has resources
    # Check: within reasonable range of player
    return true

func place_structure(grid_pos: Vector2i):
    # Deduct resources from player inventory
    # Instantiate structure scene at grid position
    # Start build progress (animated construction)
    # Register with squad.structures
```

#### [NEW] build_preview.gd
Ghost preview following cursor:
- Shows semi-transparent structure sprite at cursor position
- Green tint: valid placement
- Red tint: invalid placement (occupied, water, no resources)
- Snaps to isometric grid
- Shows resource cost overlay

---

### 3.2 — Structure Base Class

#### [NEW] structure_data.gd
```gdscript
class_name StructureData extends Resource

@export var structure_name: String
@export var cost: Dictionary  # {ResourceType: amount}
@export var max_hp: float
@export var build_time: float = 3.0
@export var is_flammable: bool = true
@export var is_moveable: bool = false
@export var grid_footprint: Vector2i = Vector2i(1, 1)
@export var scene_path: String
@export var upgrade_to: StructureData  # null if no upgrade
@export var upgrade_cost: Dictionary
@export var requires: StructureData    # Prerequisite structure
```

#### [NEW] structure_base.tscn
```
StructureBase (StaticBody2D)
├── Sprite2D                      — Structure visual (animated construction)
├── CollisionShape2D              — Physical barrier
├── HPBar (ProgressBar)           — Health display
├── AnimationPlayer               — Build progress, damage shake, fire, destroy
├── BuildProgress (ProgressBar)   — Construction progress bar
├── InteractArea (Area2D)         — Player interaction zone
├── FireEffect (GPUParticles2D)   — Fire particle (hidden by default)
├── PointLight2D                  — Light source (Fire Pit, burning)
└── AudioStreamPlayer2D           — Ambient sound (Mint hum, fire crackle)
```

#### [NEW] structure_base.gd
- State machine: `CONSTRUCTING → ACTIVE → DAMAGED → BURNING → DESTROYED`
- `start_construction(builder: Player)`: Animated build, Builder archetype = 3× speed
- `take_damage(amount: float, source)`: Reduces HP, shake animation
- `repair(player: Player, resources: Dictionary)`: Restores HP
- `ignite()`: Starts fire (wood structures only), spreads to adjacent wood structures
- `destroy()`: Remove from world, scatter resources (if treasury)
- Owner squad tracking for permissions

---

### 3.3 — All 10 Building Types

Each building extends `StructureBase` with unique behavior:

#### [NEW] hut.gd
**Cost**: 8 Wood · **HP**: 100 · **Flammable**: Yes · **Moveable**: Yes
- Respawn point: dead players respawn here after 15s (King: 30s)
- Without Hut: death = permanent elimination
- `pick_up()`: Player picks up Hut (3s interaction), loses 30% stored resources, becomes portable
- `place_down(grid_pos)`: Places at new location, starts rebuild animation
- Only 1 Hut per squad

#### [NEW] hut_upgraded.gd
**Cost**: +6 Wood +3 Stone · **HP**: 150
- Respawn in 8s instead of 15s
- Adds 20-slot storage chest (shared by all squad members)
- Storage accessible via interaction UI
- On migration: stored resources count toward 30% loss
- **Required** to build Mint

#### [NEW] wood_wall.gd
**Cost**: 4 Wood · **HP**: 50 · **Flammable**: Yes
- Physical barrier blocking movement
- Can be set on fire (spreads to adjacent wood walls)
- Sapper archetype destroys in 3s

#### [NEW] stone_wall.gd
**Cost**: 6 Stone · **HP**: 150 · **Flammable**: No (fireproof)
- Stronger barrier
- Sapper destroys in 3s; other players: 10 melee hits
- Primary protection for Mint and Cage

#### [NEW] cage_basic.gd
**Cost**: 10 Wood · **HP**: 80
- Holds 1 prisoner
- No ransom option (only Forced Labor + Interrogate)
- Upgrade to full Cage by adding 4 Metal at the structure
- Lock-pick mini-game available to prisoner every 45s

#### [NEW] cage_full.gd
**Cost**: 8 Wood + 4 Metal (or upgrade from Basic) · **HP**: 120
- Holds up to 2 prisoners
- All 4 prison options: Ransom, Forced Labor, Interrogate, Execute
- Iron bar visual with dynamic shadows
- Lock-pick mini-game every 45s for prisoners

#### [NEW] mint.gd
**Cost**: 12 Wood + 8 Stone + 4 Metal · **HP**: 100
- **Requires**: Upgraded Hut
- Doubles Queen coin rate: 1 coin per 10s instead of 20s
- Subtle golden ambient glow when active
- Major raid target — Watchtower can detect nearby Mints
- Destruction = significant economic loss

#### [NEW] watchtower.gd
**Cost**: 10 Wood + 4 Stone · **HP**: 80
- Reveals enemy King positions within 15 tiles on minimap
- Detects nearby enemy Mints
- Elevated placement on highlands = extra range
- Visible to enemies (can be targeted)

#### [NEW] workshop.gd
**Cost**: 10 Wood + 6 Stone · **HP**: 100
- Crafting station for:
  - Upgraded Sword: 4 Metal
  - Bow: 6 Wood + 2 Metal
  - Arrows ×10: 4 Wood
  - Bear Trap: 4 Metal + 2 Wood
  - Healing Potion: 3 Herbs (Herbalist: 2 herbs)
  - Key: 4 Metal
- Crafting UI opens on interaction
- Queen +30% crafting speed bonus

#### [NEW] bear_trap.gd
**Cost**: 4 Metal + 2 Wood (at Workshop) · **Single use**
- Hidden on ground (invisible to enemies)
- Triggered: 20 damage + 5s frozen in place
- Engineer archetype: +40% damage
- Sapper archetype: can safely disarm

#### [NEW] fire_pit.gd
**Cost**: 4 Wood · **HP**: 60
- Cook raw food: Hunger +40 + 30s speed buff (8s cook time)
- Light source at night: vision +6 tiles radius
- PointLight2D with warm flicker animation
- Critical for night survival

---

### 3.4 — Fire Spread System

#### [NEW] fire_system.gd
Autoload managing all fire in the world:
- When a flammable structure is ignited: starts per-tile flame particles
- Spread check every 3 seconds: adjacent wood structures within 2 tiles catch fire
- Fire damage: 5 HP/s to burning structures
- Visual: per-tile flame particles with ember scatter (GPU particles)
- Fire grows visually before damage triggers — early warning
- Burning wood walls emit light (PointLight2D)
- Forest Curse trigger: burning another squad's entire base

---

### 3.5 — Hut Migration System

When zone shrinks (minute 17):
- Player interacts with Hut → "Pick Up?" prompt
- 3-second interaction → Hut becomes inventory item
- 30% of stored resources in Hut chest are lost
- Player moves at 80% speed while carrying Hut
- Place down at new location → 2-second rebuild animation
- Stone walls left behind continue to block enemies

---

### Phase 3 — Art Assets

| Asset | Description |
|-------|-------------|
| Hut (basic + upgraded) | Thatched roof, visible wear, 2 states |
| Wood Wall (intact + burning) | Wooden barricade with fire state |
| Stone Wall | Grey stone wall, cracked on damage |
| Cage (basic + full) | Wood cage / iron bar cage with shadow |
| Mint | Gold-glowing structure with coin animation |
| Watchtower | Tall wooden tower with lookout platform |
| Workshop | Workbench with tools, anvil |
| Bear Trap | Hidden metal jaws |
| Fire Pit | Stone ring with fire, cooking pot |
| Build ghost preview | Semi-transparent versions of all structures |
| Fire particles | Flame, ember, smoke particle textures |
| Construction animation frames | Planks appearing, walls rising |

### Phase 3 — Verification

| Test | Method |
|------|--------|
| Build mode grid snapping works | Press B → ghost snaps to iso grid |
| Resource deduction on build | Build Hut → 8 Wood removed from inventory |
| All 10 structures placeable | Build each type → appears correctly |
| Fire spreads between wood walls | Ignite wall → adjacent walls catch fire |
| Hut migration works | Pick up Hut → move → place down → respawn works at new location |
| Cage holds prisoner (placeholder) | Place cage → interact → prison menu appears |
| Mint doubles coin rate | Build Mint + Queen alive → verify 1 coin/10s |
| Build speed modifiers work | Builder archetype → builds 3× faster |

---

# PHASE 4 — COMBAT & CAPTURE

> **Deliverable**: Melee/ranged combat, downed state, full capture-to-prison flow with all 4 prison options and escape mechanics.

---

### 4.1 — Combat System

#### [NEW] combat_system.gd
Core combat manager:
- Hitbox/Hurtbox architecture: `Hitbox` (Area2D on weapon) overlaps `Hurtbox` (Area2D on player)
- Damage calculation: `base_damage × role_modifier × archetype_bonus × curse_modifier`
- Impact feedback: 2-frame screen freeze, hit flash shader, directional knockback
- Knockback: pushes target 1-2 tiles in hit direction
- Block: reduces incoming melee damage by 60% (Guardian: hold Shield Wall)

#### [NEW] hitbox.gd
```gdscript
@export var damage: float = 15.0
@export var knockback_force: float = 200.0

func _on_area_entered(area: Area2D):
    if area is Hurtbox and area.owner != owner:
        var combat_data = {damage = damage, knockback = knockback_force,
                           direction = (area.global_position - global_position).normalized(),
                           attacker = owner}
        area.take_hit(combat_data)
```

#### [NEW] hurtbox.gd
```gdscript
signal hit_received(combat_data: Dictionary)

func take_hit(combat_data: Dictionary):
    if owner.is_blocking:
        combat_data.damage *= 0.4  # 60% reduction
    hit_received.emit(combat_data)
```

---

### 4.2 — Weapons

#### [NEW] weapon_base.gd
```gdscript
class_name WeaponBase extends Node2D

@export var weapon_data: WeaponData
var can_attack: bool = true
var charge_time: float = 0.0

func normal_attack()      # Override per weapon
func charge_attack()      # Hold + release: 25 dmg + knockback, 6s CD
func block()              # Melee only: hold to reduce damage
```

Weapons from GDD Section 9:

| Weapon | Damage | Range | How to Get |
|--------|--------|-------|------------|
| Basic Sword | 15/hit | Melee | Starting item or NPC 20c |
| Upgraded Sword | 22/hit + knockback | Melee | Workshop: 4 Metal |
| Bow | 8/arrow | 8 tiles | Workshop: 6 Wood + 2 Metal |
| Advanced Bow | 13/arrow, pierces 1 | 12 tiles | Black Market: 40c |
| Charge Attack | 25 + knockback | Any weapon | Built-in, 6s CD |

#### [NEW] arrow_projectile.tscn
```
Arrow (Area2D)
├── Sprite2D            — Arrow sprite
├── CollisionShape2D    — Hit detection
├── TrailParticle        — Trail particle effect
└── Timer               — Max flight time / range limit
```
- Travels in aimed direction at 400 px/s
- Destroys on hit or max range
- Advanced Bow arrows pierce through 1 enemy

---

### 4.3 — HP States & Down System

Integrated into `player_stats.gd`:
- HP state recalculated on every HP change
- State transitions trigger animation changes via `PlayerAnimation`
- **Downed**: Player enters crawl-only mode (20 px/s), bleeds 1 HP/3s
- **Downed timer**: 30 seconds until death if not captured or healed
- Visual: downed players have visible expressions and struggle animations
- Enemies see Downed players as capturable targets

---

### 4.4 — Capture Flow

Per GDD Section 10 — full 5-step capture pipeline:

#### [NEW] capture_system.gd
Orchestrates the full flow:

**Step 1: Down the Enemy** — Reduce HP to 0 → enters Downed state

**Step 2: Handcuff (hold E, 2 seconds)**
```gdscript
func start_handcuff(captor: Player, target: Player):
    if target.hp_state != HPState.DOWNED: return
    # 2-second hold interaction
    # Captor cannot move or attack during handcuff
    # Interruptable if captor takes damage
    await handcuff_timer.timeout
    complete_handcuff(captor, target)
```

**Step 3: Carry to Cage**
- Captor picks up handcuffed player
- Captor speed drops to 60%
- Captor cannot attack while carrying
- Captive shown slung over shoulder (animation)
- Squad must protect the carrier

**Step 4: Imprison (press E at Cage, 1 second)**
- Deposit prisoner into Cage structure
- Prisoner locked inside, cannot attack or leave
- Cage must have available slot (Basic: 1, Full: 2)

**Step 5: Choose Prison Option** — opens PrisonMenu

#### [NEW] prison_menu.tscn
```
PrisonMenu (Control)
├── PrisonerInfo (VBoxContainer)    — Name, role, squad color
├── OptionButtons (VBoxContainer)
│   ├── RansomButton                — Set ransom amount (+ slider)
│   ├── ForcedLaborButton           — Auto-collect resources
│   ├── InterrogateButton           — Mini-game to reveal coin total
│   └── ExecuteButton               — Kill + WARNING: Forest Curse
└── CloseButton
```

**Option 1 — Set Ransom:**
- Slider to set coin amount (20–80 range)
- Posted to ALL 32 players on Ransom Board for 90 seconds
- Any squad can outbid at 50% cost to steal prisoner
- Prisoner's squad can counter-offer (10s for captors to accept/reject)
- On expiry: must execute (triggers Curse) or release

**Option 2 — Forced Labor:**
- Prisoner auto-collects resources at 25% rate for max 3 minutes
- Resources sold at NPC vendor ≈ 15–20 coins
- No player input needed during labor

**Option 3 — Interrogate:**
#### [NEW] interrogation_minigame.tscn
```
InterrogationMinigame (Control)
├── GaugeContainer (HBoxContainer)
│   ├── Gauge1 (TextureProgressBar)  — Fills at speed 1
│   ├── Gauge2 (TextureProgressBar)  — Fills at speed 2
│   └── Gauge3 (TextureProgressBar)  — Fills at speed 3
├── GreenZone indicators
├── Timer (8 seconds total)
└── ResultLabel
```
- Three gauges fill simultaneously at different speeds
- Press interact when each gauge is in green zone (one at a time, left to right)
- All three must land in green within 8 seconds
- **Success**: reveals prisoner's squad coin total
- **Fail**: 30-second cooldown before retry

**Option 4 — Execute:**
- Kills prisoner instantly
- Prisoner loses Hut respawn anchor
- **WARNING**: triggers Forest Curse on executor's squad
- Confirmation dialog: "This will trigger Forest Curse. Are you sure?"

---

### 4.5 — Lock-Pick Escape Mini-Game

#### [NEW] lockpick_minigame.tscn
```
LockpickMinigame (Control)
├── ButtonPrompts (HBoxContainer)
│   ├── Button1 (TextureButton)     — Random symbol
│   ├── Button2 (TextureButton)     — Random symbol
│   └── Button3 (TextureButton)     — Random symbol
├── Timer (2 seconds)
├── CooldownLabel                   — "Next attempt in 45s"
└── ResultLabel
```
- Available every 45 seconds to prisoner
- 3-button prompt appears: press correct sequence in 2 seconds
- **Success**: cage door opens, prisoner escapes
- **Fail**: wait another 45 seconds

Other escape methods:
- **Squad Key**: crafted at Workshop (4 Metal), bring to cage, instant release
- **Traitor Release**: Traitor in Rogue State can open own squad's cage
- **Raven Scout**: tamed Raven distracts guard, reduces vision (Phase 6)

---

### 4.6 — Combat Effects

#### [NEW] hit_flash.gdshader
```glsl
shader_type canvas_item;
uniform float flash_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);

void fragment() {
    vec4 tex = texture(TEXTURE, UV);
    COLOR = mix(tex, flash_color, flash_amount);
    COLOR.a = tex.a;
}
```
- 2-frame white flash on hit
- Brief screen freeze (2 frames) on impact
- Directional knockback dust particle
- Arrow: trail particle + embedded-in-target frame
- Damage number popup floating upward

---

### Phase 4 — Art Assets

| Asset | Description |
|-------|-------------|
| Basic Sword | Melee weapon sprite + swing animation |
| Upgraded Sword | Larger blade, glow effect |
| Bow | Wooden bow + draw animation |
| Advanced Bow | Ornate bow with particle trail |
| Arrow sprites | Normal + advanced with trail |
| Handcuff animation | 2-second binding visual |
| Carry animation | Player carrying prisoner over shoulder |
| Prison mini-game UI | Gauges, buttons, lock-pick prompt |
| Damage numbers font | Floating combat text |
| Hit particles | Dust, sparks, blood-free impact |

### Phase 4 — Verification

| Test | Method |
|------|--------|
| Sword hits deal 15 damage | Attack player → HP reduces by 15 |
| Block reduces damage 60% | Hold block → take hit → verify reduced damage |
| Bow fires at 8-tile range | Aim + fire → arrow travels, hits at range |
| Downed state at 0 HP | Take enough damage → enter crawl mode |
| Full capture flow works | Down → handcuff → carry → cage → menu opens |
| Ransom posts to board | Set ransom → all players see notification |
| Interrogation mini-game works | Play 3-gauge game → success reveals coins |
| Lock-pick escape works | Prisoner clicks sequence → cage opens |
| Execute triggers curse | Execute prisoner → Forest Curse activates |

---

# PHASE 5 — ECONOMY

> **Deliverable**: Coin system, ransom board, NPC vendor, Black Market, treasury, and full economic loop.

---

### 5.1 — Coin System & Queen Mint

#### [NEW] coin_system.gd
Server-authoritative economy manager:
```gdscript
# All coin transactions validated server-side
func earn_coins(squad: Squad, amount: int, source: String):
    squad.treasury.add(amount)
    EventBus.coins_earned.emit(squad, amount, source)

func spend_coins(squad: Squad, amount: int, target: String) -> bool:
    if squad.treasury.balance < amount: return false
    squad.treasury.remove(amount)
    EventBus.coins_spent.emit(squad, amount, target)
    return true
```

#### [NEW] queen_mint.gd
Per GDD Section 7:
```gdscript
const BASE_RATE := 20.0      # 1 coin every 20 seconds
const MINT_RATE := 10.0       # 1 coin every 10 seconds (with Mint)
const TAX_EDICT_MULT := 1.5   # Regent ability: +50%

var mint_timer: float = 0.0

func _process(delta):
    if not squad.is_queen_alive_at_base(): return
    mint_timer += delta
    var rate = MINT_RATE if squad.has_mint() else BASE_RATE
    if squad.has_regent_tax_edict(): rate /= TAX_EDICT_MULT
    if mint_timer >= rate:
        mint_timer = 0.0
        coin_system.earn_coins(squad, 1, "queen_mint")
```

Expected yields per GDD:
- Queen alone: ~45 coins over 15 active minutes
- With Mint (from minute 8): ~90 coins
- With Regent Tax Edict: +50% during 20s windows

---

### 5.2 — Treasury

#### [NEW] treasury.tscn
```
Treasury (StaticBody2D)
├── Sprite2D                — Physical treasure chest (diegetic UI)
├── CollisionShape2D        — Interaction area
├── CoinCounter (Label3D)   — Shows coin count with shimmer animation
├── AnimationPlayer          — Coin deposit sparkle, destruction scatter
└── InteractArea (Area2D)
```

#### [NEW] treasury.gd
- Physical chest placed at squad base
- Any squad member can deposit/withdraw at any time
- **Destruction**: 50% of coins scatter as individual coin pickups within 3-tile radius
  - Coin pickups: auto-collected on contact, despawn after 60 seconds
- **Traitor steal**: Rogue State traitor can steal full contents (3s interaction)
- Hidden from enemies unless Interrogation mini-game succeeds
- HUD coin counter: subtle shimmer animation on increase

#### [NEW] coin_pickup.tscn
```
CoinPickup (Area2D)
├── Sprite2D             — Gold coin sprite
├── AnimationPlayer      — Spin + sparkle trail
├── CollisionShape2D     — Auto-collect on contact
└── DespawnTimer (Timer) — 60 seconds
```
- Physics arc on scatter (2D trajectory)
- Absorption animation into HUD counter on pickup
- Auto-collect: no button press needed

---

### 5.3 — Ransom Board

#### [NEW] ransom_board.tscn
```
RansomBoard (CanvasLayer)
├── BoardPanel (PanelContainer)     — Scroll/tavern notice board aesthetic
│   └── RansomList (VBoxContainer)
│       └── RansomEntry ×N
│           ├── PrisonerName + Role + SquadColor
│           ├── RansomAmount (Label)
│           ├── CountdownTimer (Label) — 90 seconds
│           ├── PayButton              — Pay ransom (own squad member)
│           └── OutbidButton           — Steal prisoner at 50% cost
└── RansomTicker (HBoxContainer)    — Scrolling ticker on HUD showing active ransoms
```

#### [NEW] ransom_board.gd
- Displays ALL active ransoms to all 32 players simultaneously
- Each ransom entry shows: prisoner name, role, capturing squad, amount, 90s countdown
- **Pay ransom**: prisoner's squad pays → prisoner released and teleported to own Hut
- **Outbid**: any squad pays 50% of ransom → steals prisoner to their own cage
- **Counter-offer**: prisoner's squad proposes lower amount, captor has 10s to accept/reject
- **On expiry**: captor must execute (triggers Curse) or release
- Ticker bar at top of HUD scrolls active ransoms like a news feed

---

### 5.4 — NPC Vendor Shop

#### [NEW] npc_vendor.tscn
Expands from Phase 1 placeholder to functional vendor:
```
NPCVendor (CharacterBody2D)
├── Sprite2D              — Merchant character
├── InteractArea (Area2D) — 3-tile neutral zone
├── AnimationPlayer        — Idle, wave, transaction
└── NeutralZone (Area2D)  — No combat allowed within 3 tiles
```

#### [NEW] vendor_shop_ui.tscn
```
VendorShop (Control)
├── ShopTitle ("Merchant's Wares")
├── BuyTab (ScrollContainer)
│   └── ItemGrid
│       ├── Food — 5c
│       ├── Water — 3c
│       ├── Bandage — 8c (HP +25, 3s apply)
│       ├── Basic Sword — 20c
│       └── Arrows ×10 — 10c
├── SellTab (ScrollContainer)
│   └── ItemGrid
│       ├── Wood — 1c each
│       ├── Stone — 1c each
│       ├── Food — 2c each
│       ├── Herbs — 3c each
│       └── Metal — 5c each
├── PlayerCoins (Label)
└── CloseButton
```

---

### 5.5 — Black Market

#### [NEW] black_market.tscn
```
BlackMarket (Node2D)
├── Sprite2D              — Shady merchant stall (appears/disappears)
├── InteractArea (Area2D)
├── SpawnEffect (GPUParticles2D) — Dark smoke on appear
├── DespawnTimer (Timer)   — 3 minutes active
└── AnimationPlayer
```

#### [NEW] black_market.gd
Per GDD: Spawns at random location every 8 minutes. Lasts 3 minutes.
- Spawn at min 8, 16 (2 spawns per match)
- Random location from predefined mid-map positions
- All players notified of spawn location
- Inventory:
  - Metal: 15c
  - Beast Bait: 25c
  - Advanced Sword: 45c
  - Rare Bow: 40c
- Despawns with dark smoke effect after 3 minutes

---

### 5.6 — Shipment Crate

#### [NEW] shipment_crate.tscn
```
ShipmentCrate (StaticBody2D)
├── Sprite2D              — Wooden crate with parachute
├── CollisionShape2D
├── InteractArea (Area2D) — Loot interaction
├── LandingEffect          — Parachute + dust cloud
├── AnimationPlayer
└── BeaconLight (PointLight2D) — Visible glow marking location
```

Per GDD: Drops every 10 min at random visible location. Contains 20–40 coins + 1 rare item.
- Drop at min 10 and 20
- Visible parachute drop animation
- All players see drop location on minimap
- Contested: first squad to interact claims it
- 3-second loot time (interruptable)

---

### Phase 5 — Verification

| Test | Method |
|------|--------|
| Queen generates 1 coin/20s | Verify timer → treasury increases |
| Mint doubles rate to 1 coin/10s | Build Mint → verify doubled rate |
| Treasury scatter on destroy | Destroy chest → coins scatter → auto-pickup |
| Ransom Board shows to all players | Set ransom → verify all players see it |
| Outbid mechanic works | Squad A sets ransom → Squad B outbids at 50% |
| NPC vendor buy/sell works | Buy sword for 20c → verify inventory + coin deduction |
| Black Market spawns on schedule | Wait to min 8 → Black Market appears |
| Shipment Crate drops on schedule | Wait to min 10 → crate drops with parachute |
| Traitor can steal treasury | Activate rogue → interact 3s → steal all coins |

---

# PHASE 6 — LIVING WORLD

> **Deliverable**: Beast AI, taming system, naming, Mutation Waves, Forest Curse system, zone shrink.

---

### 6.1 — Beast AI System

#### [NEW] beast_base.tscn
```
Beast (CharacterBody2D)
├── Sprite2D                    — Beast sprite (animated)
├── CollisionShape2D
├── NavigationAgent2D           — AI pathfinding
├── DetectionArea (Area2D)      — Aggro detection radius
├── AnimationPlayer              — Idle, patrol, aggro, attack, tame, death, mourn
├── HPBar (ProgressBar)
├── NameLabel (Label)           — Shows name after taming
├── BeastAI (Node)              — Behaviour state machine
└── AudioStreamPlayer2D
```

#### [NEW] beast_ai.gd
Behaviour state machine:
```
IDLE_PATROL → AGGRO → ATTACKING → RETURNING
     ↓
   TAMING → COMPANION
                ↓
            GUARDING → INTERCEPTING → DEAD
```

| State | Behaviour |
|-------|-----------|
| IDLE_PATROL | Wander within home zone, random path every 10-15s |
| AGGRO | Player enters detection radius → turn toward, warning animation |
| ATTACKING | Chase and attack player, deal damage, retreat if HP low |
| TAMING | Player performing tame interaction → hold still, tame progress |
| COMPANION | Follow owner, stay within 5 tiles |
| GUARDING | Attack anyone who hits owner |
| INTERCEPTING | Jump in front of killing blow (Wolf special) |
| DEAD | Death sequence, corpse remains 60s, mourning animation |

Navigation: uses Godot's `NavigationAgent2D` with navigation mesh from TileMapLayer

---

### 6.2 — Beast Types

#### [NEW] wolf.gd
- **Tame**: Feed Raw Meat 3 times within 30 seconds
- **Companion ability**: Guards owner, attacks anyone who hits them
- **Special**: Intercepts 1 killing blow per match (Beast Sacrifice)
- **Stats**: HP 60, Damage 12/hit, Speed 250 px/s
- **Beastlord bonus**: +30% stats

#### [NEW] raven.gd
- **Tame**: Leave Metal near nest, wait 10 seconds
- **Companion ability**: Scout — aim and launch, flies 30 tiles in direction, reveals enemies within 5 tiles of path on minimap, returns after 10s
- **Cooldown**: 45 seconds
- **Prison utility**: Can distract guard, reduce vision for 10s

#### [NEW] boar.gd
- **Tame**: Feed Mushrooms (found in swamp)
- **Companion ability**: Chaotic charger — high damage, random targeting
- **WARNING**: Can hit allies (including owner)
- **Stats**: HP 80, Damage 20/charge, Speed 300 px/s (during charge)

#### [NEW] stag.gd
- **Tame**: Stand within 5 tiles without attacking for 30 seconds
- **Companion ability**: Pack animal — carries 20 extra resources for squad
- **Passive**: Non-combat, will flee if attacked
- **Stats**: HP 40, Speed 200 px/s

#### [NEW] taming_system.gd
- Each beast has unique taming requirements
- Taming progress bar visible during interaction
- Successful tame: warm glow burst + floating heart particles
- **Naming**: 8-character name prompt appears after taming
- Name shown above beast on-screen permanently
- Only 1 companion per player

---

### 6.3 — Mutation Waves

#### [NEW] mutation_wave.gd
Per GDD timeline:
- **Wave 1**: Minute 8 — mutated beasts attack all bases simultaneously
- **Wave 2**: Minute 16 — larger wave, cursed squads get extra spawns

```gdscript
func trigger_wave(wave_number: int):
    # Ground crack VFX radiates from forest edge 5 seconds before
    EventBus.mutation_wave_started.emit(wave_number)
    await get_tree().create_timer(5.0).timeout

    var beast_count = 3 + wave_number * 2  # per squad
    for squad in game_manager.squads:
        var extra = 2 if squad.is_cursed else 0
        spawn_mutated_beasts(squad.hut.global_position, beast_count + extra)
```

- Mutated beasts have +50% HP and damage vs normal
- Drop Metal on death (rare resource source)
- Ground crack fissure FX 5 seconds before arrival (visual + audio warning)

---

### 6.4 — Forest Curse System

#### [NEW] forest_curse.gd
Per GDD System 3 — 4 trigger conditions:

| Trigger | Curse Effect (90 seconds) |
|---------|--------------------------|
| Kill 3 enemies in under 60s | All beasts within 200 tiles aggro toward squad |
| Execute an imprisoned player | Squad icons glow red — ALL 32 players see exact minimap position |
| Burn another squad's entire base | Squad takes +20% damage from all sources |
| Hold Cursed Throne + 2 active ransoms | Extra Mutation Wave targeting only this squad |

```gdscript
var active_curses: Dictionary = {}  # {squad_id: {type, timer, effects}}

func trigger_curse(squad: Squad, trigger_type: int):
    var curse = {type = trigger_type, remaining = 90.0, squad = squad}
    active_curses[squad.squad_id] = curse
    _apply_curse_visuals(squad)
    EventBus.forest_curse_triggered.emit(squad, trigger_type)

func _apply_curse_visuals(squad: Squad):
    for member in squad.members:
        # Add dark tendril particles + red haze aura
        var aura = curse_aura_scene.instantiate()
        member.add_child(aura)
```

#### [NEW] curse_aura.tscn
```
CurseAura (Node2D)
├── TendrilParticles (GPUParticles2D)  — Animated dark tendrils
├── RedHaze (GPUParticles2D)           — Red particle fog
└── GlowEffect (PointLight2D)          — Red pulsing glow
```
- Visually distinct from all other effects
- Players can identify cursed squads at a glance
- Witch archetype: Curse Ward passive — once per match auto-removes curse

---

### 6.5 — Zone Shrink

#### [NEW] zone_shrink.gd
Per GDD: starts at minute 17, rate = 1 tile per 30 seconds, 2 HP/s inside.

```gdscript
const SHRINK_START_TIME := 1020.0  # Minute 17
const SHRINK_RATE := 30.0          # seconds per tile
const DAMAGE_PER_SECOND := 2.0

var boundary_radius: float  # Current safe zone radius in tiles
var is_shrinking: bool = false

func _on_match_tick(time: float):
    if time >= SHRINK_START_TIME and not is_shrinking:
        is_shrinking = true
        boundary_radius = max(GRID_SIZE.x, GRID_SIZE.y) / 2.0
        EventBus.zone_shrink_started.emit()

    if is_shrinking:
        boundary_radius -= (1.0 / SHRINK_RATE) * delta_per_tick
        EventBus.zone_shrink_tick.emit(boundary_radius)
        _damage_players_outside()
```

#### [NEW] dark_fog_wall.gdshader
Per GDD: thick animated dark fog wall with internal particle turbulence:
```glsl
shader_type canvas_item;
uniform float boundary_radius;
uniform vec2 center;
uniform float time;

void fragment() {
    float dist = distance(UV * world_size, center);
    float fog = smoothstep(boundary_radius, boundary_radius + fog_thickness, dist);
    // Turbulence using noise
    float noise = texture(noise_tex, UV * 3.0 + vec2(time * 0.1)).r;
    fog *= (0.7 + 0.3 * noise);
    COLOR = vec4(fog_color.rgb, fog * fog_color.a);
}
```

Players inside the zone see:
- Heavy vignette overlay
- Desaturated colors (shader)
- Screen edge damage flash (red pulse)
- 2 HP/s damage

---

### Phase 6 — Art Assets

| Asset | Description |
|-------|-------------|
| Wolf sprite sheet | Patrol, aggro, attack, tame, companion, death, mourn |
| Raven sprite sheet | Perched, fly, scout, return |
| Boar sprite sheet | Idle, charge, attack, tame |
| Stag sprite sheet | Idle, walk, flee, pack carry |
| Mutated beast variants | Glowing eyes, dark aura versions of each beast |
| Taming VFX | Warm glow burst, heart particles |
| Curse aura | Dark tendrils, red haze particles |
| Ground crack FX | Fissure texture for mutation wave warning |
| Dark fog wall | Animated fog texture with turbulence |
| Zone shrink vignette | Screen-edge dark overlay |

### Phase 6 — Verification

| Test | Method |
|------|--------|
| Wolf patrols and aggros | Walk near wolf → warning → attack |
| Taming works per beast type | Feed wolf meat ×3 → tamed → naming prompt |
| Wolf intercepts killing blow | Owner at 1 HP → attack → wolf jumps in front |
| Mutation Wave at minute 8 | Wait → ground cracks → beasts spawn and attack |
| Forest Curse triggers on execute | Execute prisoner → squad gets curse aura |
| Curse lasts 90 seconds | Verify timer → curse effects end |
| Zone shrink at minute 17 | Wait → dark fog closes in → damage outside |
| Raven scout reveals enemies | Launch raven → enemies appear on minimap |

---

# PHASE 7 — MOMENTS ENGINE

> **Deliverable**: Rolling clip buffer, Legendary Moment detection, cinematic slow-motion cuts, post-match highlights reel, share screen.

---

### 7.1 — Rolling Clip Buffer

#### [NEW] clip_recorder.gd
Per GDD: 30-second rolling frame buffer on background thread.

```gdscript
# Captures viewport frames at reduced resolution (480p) to rolling buffer
# On trigger: saves last 15 seconds as video clip
var frame_buffer: Array[Image] = []
var buffer_duration := 30.0
var capture_fps := 15  # Reduced for performance

func _process(_delta):
    if Engine.get_frames_drawn() % (60 / capture_fps) != 0: return
    var frame = get_viewport().get_texture().get_image()
    frame.resize(854, 480)  # 480p for mobile
    frame_buffer.push_back(frame)
    if frame_buffer.size() > buffer_duration * capture_fps:
        frame_buffer.pop_front()

func save_clip(moment_name: String, player_name: String):
    var clip_frames = frame_buffer.slice(-15 * capture_fps)
    # Save as video or image sequence with metadata
    # Queue for export in background thread
```

Performance: runs on background thread, async capture. Disable option in settings for low-end devices.

---

### 7.2 — Legendary Moment Detection

#### [NEW] moment_detector.gd
Listens to EventBus signals and detects moment patterns:

| Moment | Trigger Condition |
|--------|-------------------|
| **The Betrayal** | `EventBus.traitor_activated` |
| **The Great Escape** | `EventBus.prisoner_escaped` during active ransom countdown |
| **Last Stand** | 1 player vs 3+ enemies — survives (tracked via combat events) |
| **Squad Wipe** | One squad eliminates all 4 members of another in 45 seconds |
| **Beast Sacrifice** | `EventBus.beast_sacrifice` (companion dies intercepting killing blow) |
| **Crown Thief** | Traitor steals treasury and survives 60+ more seconds |

```gdscript
func _on_traitor_activated(player):
    trigger_moment("The Betrayal", [player])

func _on_prisoner_escaped(prisoner, method):
    if ransom_board.has_active_ransom(prisoner):
        trigger_moment("The Great Escape", [prisoner])

func trigger_moment(moment_type: String, players: Array):
    EventBus.legendary_moment.emit(moment_type, players)
    cinematic_cut.play(moment_type)
    clip_recorder.save_clip(moment_type, players[0].name)
```

---

### 7.3 — Cinematic Cut

#### [NEW] cinematic_cut.tscn
```
CinematicCut (CanvasLayer, layer = 20)
├── LetterboxTop (ColorRect)         — Black bar top
├── LetterboxBottom (ColorRect)      — Black bar bottom
├── MomentTitle (Label)              — "THE BETRAYAL" text
├── PlayerName (Label)               — Involved player name
├── ColorGradeOverlay (ColorRect)    — Contrast/saturation shift shader
├── AnimationPlayer                  — 3-second cinematic sequence
└── AudioSting (AudioStreamPlayer)   — Dramatic audio sting
```

#### [NEW] cinematic_cut.gd
Per GDD: 3-second cinematic slow-motion:
```gdscript
func play(moment_type: String):
    # 1. Slow motion: Engine.time_scale = 0.3
    # 2. Letterbox bars slide in
    # 3. Color grade shift (contrast boost, saturation lift, DoF blur)
    # 4. Moment title + player name appear
    # 5. Audio sting plays
    # 6. After 3 seconds: restore normal speed
    Engine.time_scale = 0.3
    animation_player.play("cinematic_" + moment_type)
    await animation_player.animation_finished
    Engine.time_scale = 1.0
```

---

### 7.4 — Post-Match Highlights & Share

#### [NEW] highlights_reel.tscn
```
HighlightsReel (Control)
├── Title ("Match Highlights")
├── ClipCarousel (ScrollContainer)    — Horizontal scroll of moment clips
│   └── ClipCard ×N
│       ├── Thumbnail (TextureRect)
│       ├── MomentTitle (Label)
│       ├── PlayerName (Label)
│       └── ShareButton (Button)
├── TraitorReveal (PanelContainer)    — "The Traitor was: [name]"
├── MatchStats (VBoxContainer)
│   ├── WinningSquad
│   ├── TotalCoins
│   ├── KillCount
│   └── CaptureCount
└── ContinueButton
```

#### [NEW] share_screen.tscn
```
ShareScreen (Control)
├── ClipPreview (VideoStreamPlayer / AnimatedTextureRect)
├── QRCode (TextureRect)            — Download QR code embedded
├── ShareButton                     — Native iOS/Android share sheet
├── SaveButton                      — Save to device gallery
└── CloseButton
```

Per GDD: one-tap share via native mobile share sheet with embedded download QR code.

---

### Phase 7 — Verification

| Test | Method |
|------|--------|
| Frame buffer captures correctly | Check buffer fills, verify image quality |
| Betrayal moment triggers | Activate traitor → cinematic plays → clip saved |
| Last Stand detection | 1v3 fight → survive → moment triggers |
| Slow-motion works | Moment triggers → game slows to 0.3× for 3s |
| Letterbox + title display | Cinematic → black bars + title visible |
| Post-match shows highlights | Match ends → highlights reel with clips |
| Share button works (mobile) | Tap share → native share sheet opens |

---

# PHASE 8 — POLISH & LAUNCH PREP

> **Deliverable**: XP system, Battle Pass UI, matchmaking, leaderboard, tutorial, and launch readiness.

---

### 8.1 — XP Award System

#### [NEW] xp_system.gd
Per GDD Section 15 — XP Sources:

| Action | XP |
|--------|-----|
| Participate in any match | 100 |
| Squad wins the match | 300 |
| Last survivor of your squad | 150 |
| Successfully ransom an enemy | 80 |
| Escape from prison | 120 |
| Traitor Token activated | 200 |
| Each Legendary Moment | 100 |
| Daily quest completed (×3/day) | 200 each |

```gdscript
func award_xp(player, amount: int, reason: String):
    player.total_xp += amount
    var new_level = calculate_level(player.total_xp)
    if new_level > player.level:
        player.level = new_level
        EventBus.level_up.emit(player, new_level)
    EventBus.xp_awarded.emit(player, amount, reason)
```

#### [NEW] level_up.tscn
Level-up animation overlay:
- Golden burst particle effect
- Level number increases with scale animation
- Sound effect: triumphant sting
- Brief "Level X!" text display

---

### 8.2 — Battle Pass UI

#### [NEW] battle_pass.tscn
```
BattlePass (Control)
├── SeasonHeader
│   ├── SeasonName ("Season 0: The Cursed Crowning")
│   ├── TimeRemaining (Label)
│   └── CurrentLevel (Label)
├── TrackScroller (ScrollContainer)
│   └── TrackRow (HBoxContainer)
│       └── RewardNode ×50
│           ├── RewardIcon (TextureRect)
│           ├── LevelNumber (Label)
│           ├── FreeLabel / PremiumLabel
│           └── ClaimButton
├── XPBar (TextureProgressBar)
├── PurchaseButton ("Upgrade to Premium — $4.99")
└── PreviewPanel                     — Shows selected reward 3D-ish preview
```

Per GDD Section 16:
- **Free track**: XP boost ×1.1, 2 cosmetics per season, seasonal profile border
- **Premium track** ($4.99/season): 30+ cosmetics (outfits, structure skins, weapon skins, animated effects, beast skins, titles)
- **Rule**: ALL cosmetics visual only. Zero gameplay advantage. Zero pay-to-win.

---

### 8.3 — Matchmaking & Lobby

#### [NEW] lobby.tscn
```
Lobby (Control)
├── Background (animated forest scene)
├── ModeSelect (VBoxContainer)
│   ├── BattleSiege (32p)
│   ├── QuickSkirmish (16p)
│   ├── TreasuryHeist (16p)
│   ├── RankedSiege (32p, MMR)
│   ├── CustomMatch
│   └── PracticeIsland
├── QueueStatus
│   ├── PlayerCount (Label)
│   ├── EstimatedWait (Label)
│   └── CancelButton
├── SquadPanel
│   ├── SquadMember1–4 (avatars + names)
│   └── InviteFriendButton
├── RoomCodeInput (LineEdit)        — For Custom Match
└── SettingsButton
```

#### [NEW] matchmaker.gd
```gdscript
# Client sends match request to server
# Server groups players by mode and region
# Minimum players to start: 8 (2 squads) per GDD risk mitigation
# Target: 32 players for Battle Siege / Ranked
# Squad formation: solo players grouped into squads of 4

func request_match(mode: String, squad_members: Array):
    # Send to matchmaking server
    # Wait for enough players
    # Assign squads (random or pre-formed)
    # Assign roles within each squad
    # Start match countdown
```

Game modes from GDD Section 14:

| Mode | Players | Time | Rules |
|------|---------|------|-------|
| Battle Siege (Main) | 32 (8×4) | 25 min | Full ruleset, all systems |
| Quick Skirmish | 16 (4×4) | 15 min | Smaller map, all systems |
| Treasury Heist | 16 (1+3×4) | 12 min | 1 vault squad + 3 raider squads, no respawn |
| Ranked Siege | 32 (MMR) | 25 min | Same as Battle Siege, seasonal ladder |
| Custom Match | 4–32 | Variable | Host controls all settings |
| Practice Island | 1 | Unlimited | Tutorial, no enemies |

#### [NEW] room_code.gd
- Generate 6-character alphanumeric room codes for Custom Match
- Host can toggle: friendly fire, mode, map size, starting resources, time of day

---

### 8.4 — Leaderboard

#### [NEW] leaderboard.tscn
```
Leaderboard (Control)
├── TabBar (Global / Friends / Personal)
├── SeasonLabel
├── LeaderboardList (ScrollContainer)
│   └── Entry ×100
│       ├── Rank (Label)
│       ├── Avatar (TextureRect)
│       ├── PlayerName (Label)
│       ├── MMR / Wins / Level
│       └── HighlightIfSelf
├── PersonalStats (PanelContainer)
│   ├── TotalMatches
│   ├── WinRate
│   ├── FavoriteRole
│   ├── MostLegendaryMoments
│   └── TraitorActivationRate
└── CloseButton
```

---

### 8.5 — Practice Island Tutorial

#### [NEW] practice_island.tscn
Solo-only tutorial environment — no enemies, learn every mechanic.

#### [NEW] tutorial_steps.gd
10-step guided tutorial per GDD:

| Step | What Player Learns |
|------|-------------------|
| 1 | Movement (8-directional isometric) |
| 2 | Resource gathering (chop tree, mine stone, forage) |
| 3 | Building (place Hut, build walls) |
| 4 | Survival (eat food, drink water, cook at Fire Pit) |
| 5 | Combat (melee attack, block, charge attack) |
| 6 | Ranged combat (bow, arrows, aiming) |
| 7 | Capture flow (down dummy → handcuff → carry → cage) |
| 8 | Economy (treasury, vendor, selling resources) |
| 9 | Beast taming (practice with wolf) |
| 10 | Traitor Token explanation (shown only on first receipt in real match) |

Each step:
- Highlighted objective marker
- Context tooltip with visual guide
- Cannot proceed until completed
- Completions saved to player profile
- Mandatory before first public match (per GDD risk mitigation)

---

### 8.6 — Post-Match Summary

#### [MODIFY] post_match.tscn
Expands highlights reel from Phase 7 with full stats:
```
PostMatch (Control)
├── MatchResult ("VICTORY" / "DEFEAT")
├── TraitorReveal (cinematic reveal animation)
├── HighlightsReel (from Phase 7)
├── XPSummary
│   ├── ActionList (each action + XP earned)
│   ├── TotalXP
│   └── LevelProgress bar
├── CoinSummary (squad total, individual contribution)
├── StatsPanel
│   ├── DamageDealt / DamageTaken
│   ├── ResourcesGathered
│   ├── StructuresBuilt
│   ├── CapturesMade / EscapesMade
│   └── BeastsLost
├── PlayAgainButton
└── MainMenuButton
```

---

### 8.7 — Networking Architecture

#### [NEW] network_manager.gd (Autoload)
Server-authoritative networking per GDD Section 17:
```gdscript
# Uses Godot's MultiplayerAPI with ENetMultiplayerPeer
# Server tick rate: 20 ticks/second minimum
# Client-side prediction for movement
# Server reconciliation on mismatch
# Optimized for mobile: tolerant of packet loss + variable latency

func host_match():
    var peer = ENetMultiplayerPeer.new()
    peer.create_server(PORT, MAX_PLAYERS)
    multiplayer.multiplayer_peer = peer

func join_match(ip: String):
    var peer = ENetMultiplayerPeer.new()
    peer.create_client(ip, PORT)
    multiplayer.multiplayer_peer = peer
```

#### [NEW] net_state_sync.gd
What is synced server → client:
- Player positions, HP, states (via `MultiplayerSynchronizer`)
- Structure HP, states
- Beast positions, states
- Coin totals (squad treasury)
- Ransom board entries
- Day/night time
- Zone shrink boundary
- Match timer
- Curse states

What is client → server (RPCs):
- Movement input
- Attack commands
- Build commands
- Interact commands
- Ability activations
- Chat messages

---

### Phase 8 — Art Assets

| Asset | Description |
|-------|-------------|
| Battle Pass UI art | Season-themed background, reward icons |
| Leaderboard frame | Dark iron aesthetic ranking panel |
| Lobby background | Animated forest scene with fireflies |
| Tutorial UI markers | Highlighted objective arrows, tooltips |
| Level-up VFX | Golden burst particles |
| XP bar texture | Gold-filled progress bar |
| Mode select cards | Art for each game mode |
| Loading screen | Forest Thrones logo with animated fog |

### Phase 8 — Verification

| Test | Method |
|------|--------|
| XP awards correctly | Complete actions → verify XP totals |
| Level-up triggers | Earn enough XP → level-up animation plays |
| Battle Pass displays | Open BP → see reward track, claim buttons |
| Matchmaking groups players | Queue → matched into lobby → game starts |
| Custom room codes work | Generate code → share → friend joins |
| Leaderboard shows data | Check global/friends/personal tabs |
| Tutorial completes all 10 steps | Walk through entire tutorial → all steps clear |
| Networking: 2+ players sync | LAN test → players see each other, combat works |

---

# DEVELOPMENT ORDER & DEPENDENCIES

```mermaid
graph TD
    P1[Phase 1: Map & World] --> P2[Phase 2: Characters & Traitor]
    P2 --> P3[Phase 3: Buildings]
    P2 --> P4[Phase 4: Combat & Capture]
    P3 --> P4
    P4 --> P5[Phase 5: Economy]
    P3 --> P5
    P5 --> P6[Phase 6: Living World]
    P4 --> P6
    P6 --> P7[Phase 7: Moments Engine]
    P7 --> P8[Phase 8: Polish & Launch]
    P5 --> P8
```

Each phase builds on the previous. Complete and test each phase before proceeding.

---

# MVP SCOPE CHECKLIST (Phases 1–7)

Per GDD Section 19 — what the MVP must prove:

- [ ] 8–16 player online mobile match (2–4 squads), server-authoritative
- [ ] All 4 roles + 1 archetype per role
- [ ] Basic map: forest tiles, 4 drop zones, resource nodes, 1 NPC vendor
- [ ] Movement, melee combat, basic bow
- [ ] Gather: wood, stone, food, water
- [ ] Build: Hut, Wood Wall, Cage, Watchtower, Fire Pit
- [ ] Full capture / carry / imprison / ransom flow
- [ ] Traitor Token system — complete and functional
- [ ] Public Ransom Board on HUD
- [ ] Queen passive minting + squad treasury
- [ ] Forest Curse System (3 trigger types)
- [ ] Legendary Moments Engine (4 moment types + clip export)
- [ ] Day/night cycle
- [ ] 1 beast type (Wolf — tameable, nameable)
- [ ] Post-match summary + XP

---

# RISK MITIGATIONS BUILT INTO PLAN

| Risk | Mitigation in Implementation |
|------|------------------------------|
| New players confused | Practice Island tutorial mandatory before first match |
| Traitor toxicity | Traitor actions are mechanics, mute/report system, balanced to ~30% success |
| Prisoner abuse | Forced labor capped at 3 min, escape every 45s, execute = Curse |
| Economy exploits | Server-side only economy, per-match reset, server validates all transactions |
| Matchmaking slow | Launch with 16p lobbies, start match with minimum 8 players |
| Clip recording perf | Background thread, async capture, disable option in settings |
| Mobile rejection | No gore, stylised combat, age rating 12+, submit 2 weeks early |
| Solo dev pace | Consistent art style guide, 1 new theme per 8-week season |

---

> **Total estimated file count**: ~120 scripts, ~40 scenes, ~15 shaders, ~80 art assets
>
> **Start**: Phase 1, Prompt 1.1 — Isometric grid world with depth sorting
