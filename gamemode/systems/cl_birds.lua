print("[FNaF World] Loading Bird System...")

local matSit = nil
local matFly = {}
local birds = {}

BIRD_STATE_SITTING = 1
BIRD_STATE_FLYING = 2

-- Initialize the bird system
function FNaFWorld.InitBirds()
    matSit = Material(BIRD_TEXTURE_SIT, "noclamp smooth")
    for i, path in ipairs(BIRD_TEXTURE_FLY) do
        matFly[i] = Material(path, "noclamp smooth")
    end

    birds = {}
    
    -- Find valid spawn points
    local possibleSpots = {}
    
    -- We'll try many times to find high-quality spawn points
    for i = 1, 500 do 
        local tx = math.random(5, WORLD_WIDTH - 6)
        local ty = math.random(5, WORLD_HEIGHT - 6)
        
        local isInvalid = false
        
        -- 1. Check against WORLD_OBJECTS (Props)
        for _, obj in ipairs(WORLD_OBJECTS) do
            -- Bird should NEVER be on top of collidable props (rocks, stumps, trees)
            -- Flowers (hasCollision = false) are perfectly fine.
            if obj.hasCollision then
                -- Check if coordinate matches
                if obj.x == tx and obj.y == ty then
                    isInvalid = true
                    break
                end
            end
        end
        
        -- 2. Prevent birds from spawning too close to each other
        if not isInvalid then
            for _, spot in ipairs(possibleSpots) do
                local d = math.sqrt((tx - spot.x)^2 + (ty - spot.y)^2)
                if d < 3 then 
                    isInvalid = true 
                    break 
                end
            end
        end

        if not isInvalid then
            table.insert(possibleSpots, {x = tx, y = ty})
        end
    end

    -- Spawn birds
    local spawnedCount = 0
    while spawnedCount < BIRD_COUNT and #possibleSpots > 0 do
        local idx = math.random(1, #possibleSpots)
        local spot = possibleSpots[idx]
        table.remove(possibleSpots, idx)
        
        table.insert(birds, {
            state = BIRD_STATE_SITTING,
            x = spot.x * TILE_SIZE + TILE_SIZE/2,
            y = spot.y * TILE_SIZE + TILE_SIZE/2,
            animTimer = 0,
            animFrame = 1,
            vx = 0,
            vy = 0
        })
        spawnedCount = spawnedCount + 1
    end
    print("[FNaF World] Spawned " .. spawnedCount .. " birds.")
end

-- Find a safe landing spot for a bird
local function FindLandingSpot(px, py)
    local worldW = WORLD_WIDTH * TILE_SIZE
    local worldH = WORLD_HEIGHT * TILE_SIZE
    
    -- Try several times to find a good spot
    for i = 1, 30 do
        local tx = math.random(5, WORLD_WIDTH - 6)
        local ty = math.random(5, WORLD_HEIGHT - 6)
        local worldPX = tx * TILE_SIZE + TILE_SIZE/2
        local worldPY = ty * TILE_SIZE + TILE_SIZE/2
        
        -- Check proximity to player
        local distToPlayer = math.sqrt((worldPX - px)^2 + (worldPY - py)^2)
        if distToPlayer < BIRD_SCARE_DISTANCE * 2 then continue end
        
        -- Check collision with props
        local isInvalid = false
        for _, obj in ipairs(WORLD_OBJECTS) do
            if obj.hasCollision and obj.x == tx and obj.y == ty then
                isInvalid = true
                break
            end
        end
        
        if not isInvalid then
            return worldPX, worldPY
        end
    end
    
    -- Fallback: random edge of map if no spot found (unlikely)
    return math.random(0, worldW), math.random(0, worldH)
end

-- Update all birds
function FNaFWorld.UpdateBirds(dt, px, py)
    for i = 1, #birds do
        local b = birds[i]
        
        if b.state == BIRD_STATE_SITTING then
            -- Scared check
            local dist = math.sqrt((px - b.x)^2 + (py - b.y)^2)
            if dist < BIRD_SCARE_DISTANCE then
                b.state = BIRD_STATE_FLYING
                -- Find a new target to land at
                b.targetX, b.targetY = FindLandingSpot(px, py)
            end
        elseif b.state == BIRD_STATE_FLYING then
            -- Move towards target
            local dx = b.targetX - b.x
            local dy = b.targetY - b.y
            local distToTarget = math.sqrt(dx*dx + dy*dy)
            
            if distToTarget < 5 then
                -- Landing
                b.state = BIRD_STATE_SITTING
                b.x, b.y = b.targetX, b.targetY
                b.vx, b.vy = 0, 0
            else
                -- Normalize and set velocity
                b.vx = (dx / distToTarget) * BIRD_FLY_SPEED
                b.vy = (dy / distToTarget) * BIRD_FLY_SPEED
                
                b.x = b.x + b.vx * dt
                b.y = b.y + b.vy * dt
            end
            
            -- Animation
            b.animTimer = b.animTimer + dt
            if b.animTimer >= BIRD_ANIM_SPEED then
                b.animTimer = 0
                b.animFrame = (b.animFrame % #matFly) + 1
            end
        end
    end
end

-- Draw flying birds (top layer overlay)
function FNaFWorld.DrawBirds(camX, camY)
    local scrW, scrH = ScrW(), ScrH()
    
    for i = 1, #birds do
        local b = birds[i]
        if b.state ~= BIRD_STATE_FLYING then continue end

        local drawX = b.x - camX
        local drawY = b.y - camY
        
        if drawX > -128 and drawX < scrW + 128 and drawY > -128 and drawY < scrH + 128 then
            local mat = matFly[b.animFrame]
            if mat then
                surface.SetMaterial(mat)
                surface.SetDrawColor(255, 255, 255, 255)
                local w = mat:Width() * BIRD_SCALE * SPRITE_SCALE
                local h = mat:Height() * BIRD_SCALE * SPRITE_SCALE
                
                local u1, v1, u2, v2 = 0, 0, 1, 1
                if b.vx < 0 then u1, u2 = 1, 0 end
                
                surface.DrawTexturedRectUV(drawX - w/2, drawY - h/2, w, h, u1, v1, u2, v2)
            end
        end
    end
end

-- Helper for renderer to get birds for Y-sorting
function FNaFWorld.GetBirds()
    return birds
end

function FNaFWorld.GetSitMaterial()
    return matSit
end

print("[FNaF World] Bird System Loaded.")
