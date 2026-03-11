-- Procedural Map Generation for FNaF World

function FNaFWorld.GenerateWorld()
    WORLD_OBJECTS = {} -- Reset the world objects
    FNaFWorld.GroundGrid = {} -- Reset ground grid
    FNaFWorld.MapGrid = {} -- Reset logic grid

    -- Use the synced global seed
    local seed = GetGlobalInt("fnaf_seed", 12345)
    math.randomseed(seed)

    -- Base biomes
    local hillsData = BIOMES["Fazbear Hills"]
    local woodsData = BIOMES["Choppy's Woods"]
    
    local splitX = 60
    local transitionX = 59

    local grid = {}
    for x = 0, WORLD_WIDTH - 1 do
        grid[x] = {}
        FNaFWorld.MapGrid[x] = {}
        FNaFWorld.GroundGrid[x] = {}
        for y = 0, WORLD_HEIGHT - 1 do
            grid[x][y] = "tree" -- Start with a solid forest
            FNaFWorld.MapGrid[x][y] = "tree"
            
            -- Set ground tile based on split
            if x < transitionX then
                FNaFWorld.GroundGrid[x][y] = hillsData.ground
            elseif x == transitionX then
                -- Vertical transition (Woods on right)
                FNaFWorld.GroundGrid[x][y] = "grass_trans_2"
            else
                FNaFWorld.GroundGrid[x][y] = woodsData.ground
            end
        end
    end

    -- Helper: Carve a circular clearing
    local function CarveClearing(cx, cy, radius)
        for x = cx - radius, cx + radius do
            for y = cy - radius, cy + radius do
                local dist = math.sqrt((x - cx)^2 + (y - cy)^2)
                if dist <= radius then
                    if x >= 1 and x < WORLD_WIDTH - 1 and y >= 1 and y < WORLD_HEIGHT - 1 then
                        grid[x][y] = "empty"
                        FNaFWorld.MapGrid[x][y] = "empty"
                    end
                end
            end
        end
    end

    -- Helper: Carve a path between two points
    local function CarvePathBetween(x1, y1, x2, y2)
        local curX, curY = x1, y1
        while math.abs(curX - x2) > 0 or math.abs(curY - y2) > 0 do
            -- Carve current position (2x2 brush)
            for x = math.floor(curX), math.floor(curX) + 1 do
                for y = math.floor(curY), math.floor(curY) + 1 do
                    if x >= 1 and x < WORLD_WIDTH - 1 and y >= 1 and y < WORLD_HEIGHT - 1 then
                        grid[x][y] = "empty"
                        FNaFWorld.MapGrid[x][y] = "empty"
                    end
                end
            end

            -- Move towards target with a bit of "drift"
            local moveX = 0
            local moveY = 0
            
            if math.random() < 0.75 then
                if math.abs(curX - x2) > math.abs(curY - y2) then
                    moveX = (x2 > curX) and 1 or -1
                else
                    moveY = (y2 > curY) and 1 or -1
                end
            else
                local dir = math.random(1, 4)
                if dir == 1 then moveY = -1
                elseif dir == 2 then moveY = 1
                elseif dir == 3 then moveX = -1
                elseif dir == 4 then moveX = 1
                end
            end

            curX = math.Clamp(curX + moveX, 2, WORLD_WIDTH - 3)
            curY = math.Clamp(curY + moveY, 2, WORLD_HEIGHT - 3)
        end
    end

    -- 1. Create the spawn clearing
    local centerX, centerY = FNaFWorld.GetWorldCenter()
    CarveClearing(centerX, centerY, 3)

    -- 2. Create hubs
    local hubs = {}
    
    -- Hills Hubs (Left)
    for i = 1, 25 do
        local hx = math.random(10, splitX - 10)
        local hy = math.random(10, WORLD_HEIGHT - 10)
        local tooClose = false
        for _, other in ipairs(hubs) do
            if math.sqrt((hx - other.x)^2 + (hy - other.y)^2) < 20 then tooClose = true break end
        end
        if not tooClose then
            local r = math.random(2, 3)
            table.insert(hubs, {x = hx, y = hy, r = r})
            CarveClearing(hx, hy, r)
            CarvePathBetween(hx, hy, centerX, centerY)
        end
    end

    -- Woods Hubs (Right)
    local woodsCenterX = splitX + 20
    local woodsCenterY = centerY
    CarveClearing(woodsCenterX, woodsCenterY, 4) -- Main Woods hub
 
    for i = 1, 10 do
        local hx = math.random(splitX + 5, WORLD_WIDTH - 10)
        local hy = math.random(10, WORLD_HEIGHT - 10)
        local tooClose = false
        for _, other in ipairs(hubs) do
            if math.sqrt((hx - other.x)^2 + (hy - other.y)^2) < 15 then tooClose = true break end
        end
        if not tooClose then
            local r = math.random(3, 4)
            table.insert(hubs, {x = hx, y = hy, r = r})
            CarveClearing(hx, hy, r)
            CarvePathBetween(hx, hy, woodsCenterX, woodsCenterY)
        end
    end

    -- 3. Biome Connections (Entrances)
    CarvePathBetween(centerX, centerY - 3, woodsCenterX, woodsCenterY - 3)
    CarvePathBetween(centerX, centerY + 3, woodsCenterX, woodsCenterY + 3)

    -- 3. Populate Objects (Two-pass generation to prevent overlaps)
    
    -- PASS 1: Main Grid Trees
    for x = 0, WORLD_WIDTH - 1 do
        for y = 0, WORLD_HEIGHT - 1 do
            local type = grid[x][y]
            if type == "tree" then
                -- Only place trees on even tiles to ensure spacing and prevent overlap
                if x % 2 == 0 and y % 2 == 0 then
                    local treeType = (x < splitX) and "tree" or "dead-tree"
                    table.insert(WORLD_OBJECTS, { type = treeType, x = x, y = y, hasCollision = true })
                end
            end
        end
    end

    -- PASS 2: Scattered Props (Checking against Main Trees)
    for x = 0, WORLD_WIDTH - 1 do
        for y = 0, WORLD_HEIGHT - 1 do
            local currentBiomeData = (x < transitionX) and hillsData or woodsData
            local p = currentBiomeData.props
            local distToSpawn = math.sqrt((x - centerX)^2 + (y - centerY)^2)

            if grid[x][y] == "empty" then
                -- Protection for spawn and NPCs
                if x < splitX then
                    if distToSpawn <= 2.5 then continue end
                    local npcPositions = FNaFWorld.GetNPCPositions()
                    local nearNPC = false
                    for _, pos in ipairs(npcPositions) do
                        if math.sqrt((x - pos.x)^2 + (y - pos.y)^2) < 1.8 then nearNPC = true break end
                    end
                    if nearNPC then continue end
                end

                if distToSpawn > 4 then
                    local inAnyHub = false
                    for _, hub in ipairs(hubs) do
                        if math.sqrt((x - hub.x)^2 + (y - hub.y)^2) < hub.r - 2 then inAnyHub = true break end
                    end

                    local rand = math.random()
                    
                    -- PROXIMITY CHECK: Don't overlap ANY tree or prop (Scan ALL objects)
                    local tooClose = false
                    for _, obj in ipairs(WORLD_OBJECTS) do
                        local d = math.sqrt((x - obj.x)^2 + (y - obj.y)^2)
                        if d < 2.5 then tooClose = true break end
                    end
                    if tooClose then continue end

                    -- Biome-specific flower spawning
                    if rand < 0.04 then
                        table.insert(WORLD_OBJECTS, { type = p.flower, x = x, y = y, hasCollision = false })
                    elseif inAnyHub or (x > splitX and rand < 0.08) then
                        -- Hub props or scattered woods props
                        if rand < 0.12 then 
                            local rType = math.random(1, 4) -- 4 types now including a few extra trees
                            local propType = p.rock
                            if rType == 2 then propType = p.stump 
                            elseif rType >= 3 then propType = p.tree end
                            table.insert(WORLD_OBJECTS, { type = propType, x = x, y = y, hasCollision = true })
                        end
                    end
                end
            end
        end
    end

    -- Sort by Y primarily for depth, then by type priority
    local priorities = { ["flowers"] = 1, ["dead-grass"] = 1, ["mushroom1"] = 1, ["rock1"] = 2, ["rock2"] = 2, ["stump"] = 2, ["tree"] = 3, ["dead-tree"] = 3 }
    table.sort(WORLD_OBJECTS, function(a, b)
        if a.y ~= b.y then
            return a.y < b.y
        end
        return (priorities[a.type] or 2) < (priorities[b.type] or 2)
    end)

    print(string.format("[FNaF World] Multi-Biome Map Generated (Seed %d): Hills + Choppy's Woods.", seed))
end
