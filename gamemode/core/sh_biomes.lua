print("[FNaF World] Loading Biomes...")
-- Biome definitions with their respective assets
BIOMES = {
    ["Fazbear Hills"] = { 
        title = "fnafworld/worlds/titles/hills.png", 
        music = "fnafworld/music/world/hills.wav",
        ground = "fnafworld/worlds/grass1.png",
        props = { rock = "rock1", stump = "stump", tree = "tree", flower = "flowers" }
    },
    ["Choppy's Woods"] = { 
        title = "fnafworld/worlds/titles/woods.png", 
        music = "fnafworld/music/world/hills.wav", -- Placeholder music for now
        ground = "fnafworld/worlds/grass2.png",
        props = { rock = "rock1", stump = "stump", tree = "dead-tree", flower = "flowers" }
    },
    ["Dusting Fields"] = { 
        title = "fnafworld/worlds/titles/winter.png", 
        music = "fnafworld/music/world/winter.wav",
        ground = "fnafworld/worlds/snow.png",
        props = { rock = "rock1", stump = "stump", tree = "tree", flower = "dead-grass" } -- Snow covered grass feel
    },
    ["Lilygear Lake"] = { 
        title = "fnafworld/worlds/titles/lake.png", 
        music = "fnafworld/music/world/lake.wav",
        ground = "fnafworld/worlds/grass2.png",
        props = { rock = "rock1", stump = "stump", tree = "tree", flower = "flowers" }
    },
    ["Blacktomb Yard"] = { 
        title = "fnafworld/worlds/titles/hallow.png", 
        music = "fnafworld/music/world/yard.wav",
        ground = "fnafworld/worlds/yard.png",
        props = { rock = "rock2", stump = "stump", tree = "dead-tree", flower = "dead-bush" }
    },
    ["Pinwheel Circus"] = { 
        title = "fnafworld/worlds/titles/circus.png", 
        music = "fnafworld/music/world/circus.wav",
        ground = "fnafworld/worlds/grass1.png",
        props = { rock = "rock1", stump = "stump", tree = "tree", flower = "flowers" }
    },
    ["Pinwheel Funhouse"] = { 
        title = "fnafworld/worlds/titles/circus2.png", 
        music = "fnafworld/music/world/funhouse.wav",
        ground = "fnafworld/worlds/dead.png",
        props = { rock = "rock2", stump = "stump", tree = "dead-tree", flower = "mushroom2" }
    },
    ["Mysterious Mine"] = { 
        title = "fnafworld/worlds/titles/dungeon1.png", 
        music = "fnafworld/music/world/dungeon.wav",
        ground = "fnafworld/worlds/stone.png",
        props = { rock = "rock1", stump = "stump", tree = "rock2", flower = "mushroom1" }
    },
}

-- Map Details Configuration
MAP_DETAILS = {
    ["rock1"] = "fnafworld/worlds/details/rock1.png",
    ["rock2"] = "fnafworld/worlds/details/rock2.png",
    ["stump"] = "fnafworld/worlds/details/stump.png",
    ["tree"] = "fnafworld/worlds/details/tree.png",
    ["dead-tree"] = "fnafworld/worlds/details/dead-tree.png",
    ["flowers"] = "fnafworld/worlds/details/flowers.png",
    ["mushroom1"] = "fnafworld/worlds/details/mushroom1.png",
    ["mushroom2"] = "fnafworld/worlds/details/mushroom2.png",
    ["dead-bush"] = "fnafworld/worlds/details/dead-bush.png",
    ["dead-grass"] = "fnafworld/worlds/details/dead-grass.png",
    
    -- Transitions
    ["grass_trans_1"] = "fnafworld/worlds/transitions/grass-transition1.png",
    ["grass_trans_2"] = "fnafworld/worlds/transitions/grass-transition2.png",
    ["grass_trans_3"] = "fnafworld/worlds/transitions/grass-transition3.png",
    ["grass_trans_4"] = "fnafworld/worlds/transitions/grass-transition4.png",
    ["grass_trans_5"] = "fnafworld/worlds/transitions/grass-transition5.png",
    ["grass_trans_6"] = "fnafworld/worlds/transitions/grass-transition6.png",
}

-- Dynamic getters for current state (synced from server)
function GetCurrentBiome()
    local globalBiome = GetGlobalString("fnaf_biome", "Fazbear Hills")
    
    if CLIENT and globalBiome == "Fazbear Hills" then
        local ply = LocalPlayer()
        if IsValid(ply) then
            local px = ply:GetNWFloat("px", 0)
            local tx = math.floor(px / TILE_SIZE)
            
            -- World 1 Split: Fazbear Hills (Left) / Choppy's Woods (Right)
            if tx >= 60 then
                return "Choppy's Woods"
            end
        end
    end
    
    return globalBiome
end

function GetCurrentGroundTile()
    local biome = BIOMES[GetCurrentBiome()]
    return biome and biome.ground or "fnafworld/worlds/grass1.png"
end

print("[FNaF World] Biomes Loaded.")
