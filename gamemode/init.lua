print("[FNaF World] Loading Server Init...")
-- Register all files first
AddCSLuaFile("shared.lua")
AddCSLuaFile("cl_init.lua")
AddCSLuaFile("core/sh_config.lua")
AddCSLuaFile("core/sh_biomes.lua")
AddCSLuaFile("core/sh_player.lua")
AddCSLuaFile("map/sh_map_gen.lua")
AddCSLuaFile("systems/cl_renderer.lua")
AddCSLuaFile("systems/cl_audio.lua")
AddCSLuaFile("ui/cl_hud.lua")
AddCSLuaFile("systems/cl_clouds.lua")
AddCSLuaFile("systems/cl_birds.lua")
AddCSLuaFile("systems/cl_npcs.lua")
AddCSLuaFile("core/sh_npcs.lua")
AddCSLuaFile("systems/cl_dialogue.lua")
AddCSLuaFile("systems/cl_quests.lua")
AddCSLuaFile("core/sh_dialogue.lua")

-- Register audio for download
resource.AddFile("sound/fnafworld/npcs/dialogue.wav")
resource.AddFile("sound/fnafworld/music/world/hills.wav")
resource.AddFile("sound/fnafworld/music/world/winter.wav")
resource.AddFile("sound/fnafworld/music/world/lake.wav")
resource.AddFile("sound/fnafworld/music/world/yard.wav")
resource.AddFile("sound/fnafworld/music/world/circus.wav")
resource.AddFile("sound/fnafworld/music/world/funhouse.wav")
resource.AddFile("sound/fnafworld/music/world/dungeon.wav")
resource.AddFile("sound/fnafworld/player/quest.wav")

-- Load shared core
include("shared.lua")

-- Load server systems
include("systems/sv_resources.lua")
include("systems/sv_movement.lua")

-- =============================================================================
-- SESSION INITIALIZATION
-- =============================================================================

-- Select biome and random seed on server startup
local currentBiome = "Fazbear Hills"
local randomSeed = math.random(1, 1000000)

SetGlobalString("fnaf_biome", currentBiome)
SetGlobalInt("fnaf_seed", randomSeed)

print("[FNaF World] Starting session with Biome: " .. currentBiome .. " (Seed: " .. randomSeed .. ")")

-- Generate the world for the first time
if FNaFWorld and FNaFWorld.GenerateWorld then
    FNaFWorld.GenerateWorld()
else
    print("[FNaF World] ERROR: GenerateWorld not found on server!")
end

print("[FNaF World] Server Init Loaded.")
