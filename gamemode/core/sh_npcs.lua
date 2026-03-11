print("[FNaF World] Loading NPC Data...")

FNaFWorld.NPCs = {
    {
        name = "Mendo",
        mats = {
            "fnafworld/npcs/friendly/mendo/mendo1.png",
            "fnafworld/npcs/friendly/mendo/mendo2.png"
        },
        x_offset = -4.5, -- Corner-tucked, against trees
        y_offset = -5.5
    },
    {
        name = "DeeDee",
        mats = {
            "fnafworld/npcs/friendly/deedee/deedee1.png",
            "fnafworld/npcs/friendly/deedee/deedee2.png"
        },
        x_offset = 4.5,
        y_offset = -5.5
    },
    {
        name = "Lolbit",
        mats = {
            "fnafworld/npcs/friendly/lolbit/lolbit1.png",
            "fnafworld/npcs/friendly/lolbit/lolbit2.png"
        },
        x_offset = 5.5,
        y_offset = 4.5
    },
    {
        name = "Fredbear",
        mats = {
            "fnafworld/npcs/friendly/fredbear.png"
        },
        x_offset = -5.5,
        y_offset = 4.5
    },
    {
        name = "Fredbear_Woods",
        mats = {
            "fnafworld/npcs/friendly/fredbear.png"
        },
        -- Position in Choppy's Woods (Right side of world)
        -- The transition is at x=60, so we place him further right
        woods_x = 82, 
        woods_y = 48
    }
}

print("[FNaF World] NPC Data Loaded.")

-- Shared logic for NPC positions (used by renderer and map gen)
function FNaFWorld.GetNPCPositions()
    local seed = GetGlobalInt("fnaf_seed", 12345)
    local centerX, centerY = FNaFWorld.GetWorldCenter()
    
    local positions = {}
    
    -- We use a local random generator to avoid messing with global math.randomstate
    local rng = mt and mt.RandomStream and mt.RandomStream(seed + 100)
    -- Gmod doesn't have a built-in RandomStream object by default in shared without a lib, 
    -- but we can use a simpler approach: temporarily set seed, get values, restore? 
    -- Or just use the seed in a deterministic calculation.
    
    for i, npc in ipairs(FNaFWorld.NPCs) do
        local tx, ty
        
        if npc.woods_x then
            tx = npc.woods_x
            ty = npc.woods_y
        else
            -- Deterministic "random" based on seed + index
            local s = seed + i * 1337
            local rawX = 15 + (s % 30)
            local rawY = 15 + ((s * 7) % 30)
            
            tx, ty = math.floor(rawX), math.floor(rawY)

            -- SPIRAL SEARCH for empty tile if we landed on a tree
            if FNaFWorld.MapGrid and FNaFWorld.MapGrid[tx] and FNaFWorld.MapGrid[tx][ty] ~= "empty" then
                local found = false
                -- Spiral outwards to find nearest empty space
                for radius = 1, 15 do
                    for dx = -radius, radius do
                        for dy = -radius, radius do
                            -- Only check the edge of the current square radius
                            if math.abs(dx) == radius or math.abs(dy) == radius then
                                local nx, ny = tx + dx, ty + dy
                                if FNaFWorld.MapGrid[nx] and FNaFWorld.MapGrid[nx][ny] == "empty" then
                                    tx, ty = nx, ny
                                    found = true
                                    break
                                end
                            end
                        end
                        if found then break end
                    end
                    if found then break end
                end
            end
        end

        table.insert(positions, { x = tx, y = ty, name = npc.name })
    end
    
    return positions
end
