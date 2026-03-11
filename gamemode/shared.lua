-- Global namespace for shared functions
FNaFWorld = FNaFWorld or {}
print("[FNaF World] Loading Shared...")

-- =============================================================================
-- SHARED MODULE LOADER
-- =============================================================================

-- Core first (constants and definitions)
include("core/sh_config.lua")
include("core/sh_biomes.lua")
include("core/sh_player.lua")
include("core/sh_npcs.lua")
include("core/sh_dialogue.lua")

-- Systems / Map
include("map/sh_map_gen.lua")

print("[FNaF World] Shared Loaded.")

-- =============================================================================
-- SHARED GLOBAL STATE
-- =============================================================================

-- List of decorative objects in the world (populated by GM:GenerateWorld)
WORLD_OBJECTS = WORLD_OBJECTS or {}

-- =============================================================================
-- NETWORKING STRINGS
-- =============================================================================
if SERVER then
    util.AddNetworkString("fnaf_player_pos")
    util.AddNetworkString("fnaf_player_dir")
end
