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
