-- =============================================================================
-- PLAYER SPAWN
-- =============================================================================
hook.Add("PlayerSpawn", "FNaFWorld_PlayerSpawn", function(ply)
    ply:SetModel("models/player/kleiner.mdl")
    ply:SetRenderMode(RENDERMODE_NONE)
    ply:SetMoveType(MOVETYPE_NONE)
    ply:SetSolid(SOLID_NONE)
    ply:SetNWInt("dir", DIR_DOWN)
    ply:SetNWBool("moving", false)

    -- Initialize 2D position (centered on the spawn clearing carved at GetWorldCenter())
    local cx, cy = FNaFWorld.GetWorldCenter()
    ply:SetNWFloat("px", cx * TILE_SIZE + (TILE_SIZE - PLAYER_SPRITE_SIZE) / 2)
    ply:SetNWFloat("py", cy * TILE_SIZE + (TILE_SIZE - PLAYER_SPRITE_SIZE) / 2)
    ply:SetJumpPower(0) -- Disable jump sound/logic
end)

-- =============================================================================
-- MOVEMENT PROCESSING (via StartCommand - has valid CUserCmd)
-- =============================================================================
hook.Add("StartCommand", "FNaFWorld_Movement", function(ply, cmd)
    local dt = engine.TickInterval()
    local px = ply:GetNWFloat("px", 0)
    local py = ply:GetNWFloat("py", 0)
    local moved = false
    local dir = ply:GetNWInt("dir", DIR_DOWN)

    local moveX = 0
    local moveY = 0

    if cmd:KeyDown(IN_FORWARD) then
        moveY = -1
        dir = DIR_UP
    elseif cmd:KeyDown(IN_BACK) then
        moveY = 1
        dir = DIR_DOWN
    end

    if cmd:KeyDown(IN_MOVELEFT) then
        moveX = -1
        dir = DIR_LEFT
    elseif cmd:KeyDown(IN_MOVERIGHT) then
        moveX = 1
        dir = DIR_RIGHT
    end

    if moveX ~= 0 or moveY ~= 0 then
        moved = true
        
        -- Normalize diagonal movement speed
        if moveX ~= 0 and moveY ~= 0 then
            local invSqrt2 = 0.70710678118
            moveX = moveX * invSqrt2
            moveY = moveY * invSqrt2
        end

        local nextPX = px + moveX * PLAYER_SPEED * dt
        local nextPY = py + moveY * PLAYER_SPEED * dt

        -- Collision helper
        local function IsColliding(testPX, testPY)
            -- PLAYER HITBOX: 64x64 centered in 80x80 sprite (Freddy's body fits well in 64x64)
            local pw = 64
            local ph = 64
            local pOffsetX = (PLAYER_SPRITE_SIZE - pw) / 2
            local pOffsetY = (PLAYER_SPRITE_SIZE - ph) / 2
            
            local pX1 = testPX + pOffsetX
            local pY1 = testPY + pOffsetY
            local pX2 = pX1 + pw
            local pY2 = pY1 + ph

            -- 1. Grid Collisions (Forest Wall)
            -- Each tile is TILE_SIZE (64), but trees are centered in 80x80 boxes like players.
            -- The renderer centers the 80px tree box on the 64px tile.
            local gridBuffer = 1 -- Boundary check
            for gx = math.floor(pX1 / TILE_SIZE) - gridBuffer, math.floor(pX2 / TILE_SIZE) + gridBuffer do
                for gy = math.floor(pY1 / TILE_SIZE) - gridBuffer, math.floor(pY2 / TILE_SIZE) + gridBuffer do
                    if FNaFWorld.MapGrid and FNaFWorld.MapGrid[gx] and FNaFWorld.MapGrid[gx][gy] == "tree" then
                        -- Calculate the REAL boundary of the tree sprite
                        -- Renderer logic: drawX_centered = tx * TILE_SIZE + (PLAYER_SPRITE_SIZE - treeW) / 2
                        -- where treeW is the visual width.
                        -- For collision, we assume the tree occupies a 72x72 area centered in the 80px box.
                        local colSize = 72
                        local offset = (PLAYER_SPRITE_SIZE - colSize) / 2
                        
                        -- The 80px box itself is centered on the 64px tile:
                        local boxOffset = (TILE_SIZE - PLAYER_SPRITE_SIZE) / 2
                        
                        local tx1 = gx * TILE_SIZE + boxOffset + offset
                        local ty1 = gy * TILE_SIZE + boxOffset + offset
                        local tx2 = tx1 + colSize
                        local ty2 = ty1 + colSize

                        if pX1 < tx2 and pX2 > tx1 and pY1 < ty2 and pY2 > ty1 then
                            return true
                        end
                    end
                end
            end

            -- 2. Prop Collisions
            for _, obj in ipairs(WORLD_OBJECTS) do
                if obj.hasCollision then
                    local isTree = obj.type == "tree" or obj.type == "dead-tree"
                    local colSize = 48 -- Default (Rocks/Stumps)
                    if isTree then colSize = 72 end

                    -- Standard 80px centering logic to match renderer
                    -- Renderer: drawX_centered = obj.x * TILE_SIZE + (PLAYER_SPRITE_SIZE - w) / 2
                    local boxOffset = (TILE_SIZE - PLAYER_SPRITE_SIZE) / 2
                    local offset = (PLAYER_SPRITE_SIZE - colSize) / 2
                    
                    local ox1 = obj.x * TILE_SIZE + boxOffset + offset
                    local oy1 = obj.y * TILE_SIZE + boxOffset + offset
                    local ox2 = ox1 + colSize
                    local oy2 = oy1 + colSize

                    if pX1 < ox2 and pX2 > ox1 and pY1 < oy2 and pY2 > oy1 then
                        return true
                    end
                end
            end

            -- 3. NPC Collisions (Centered on NPC world pos)
            local npcPositions = FNaFWorld.GetNPCPositions()
            local npcColSize = 64 -- Same as player

            for _, pos in ipairs(npcPositions) do
                -- NPCs are placed at (pos.x * TILE_SIZE, pos.y * TILE_SIZE)
                -- Renderer centers them in an 80px box
                local boxOffset = (TILE_SIZE - PLAYER_SPRITE_SIZE) / 2
                local offset = (PLAYER_SPRITE_SIZE - npcColSize) / 2
                
                local nx1 = pos.x * TILE_SIZE + boxOffset + offset
                local ny1 = pos.y * TILE_SIZE + boxOffset + offset
                local nx2 = nx1 + npcColSize
                local ny2 = ny1 + npcColSize

                if pX1 < nx2 and pX2 > nx1 and pY1 < ny2 and pY2 > ny1 then
                    return true
                end
            end

            return false
        end

        -- Try moving X
        if not IsColliding(nextPX, py) then
            px = nextPX
        end

        -- Try moving Y
        if not IsColliding(px, nextPY) then
            py = nextPY
        end

        -- Clamp to world bounds
        px = math.Clamp(px, 0, WORLD_WIDTH * TILE_SIZE - PLAYER_SPRITE_SIZE)
        py = math.Clamp(py, 0, WORLD_HEIGHT * TILE_SIZE - PLAYER_SPRITE_SIZE)

        ply:SetNWFloat("px", px)
        ply:SetNWFloat("py", py)
    end

    ply:SetNWInt("dir", dir)
    ply:SetNWBool("moving", moved)

    -- Suppress Source engine 3D movement
    cmd:ClearMovement()
    cmd:ClearButtons()
end)

-- =============================================================================
-- DISABLE DEFAULT SYSTEMS
-- =============================================================================
hook.Add("PlayerDeathThink", "FNaFWorld_DisableDeathThink", function(ply) return true end)
hook.Add("PlayerShouldTakeDamage", "FNaFWorld_DisableDamage", function() return false end)
hook.Add("GetFallDamage", "FNaFWorld_DisableFallDamage", function() return 0 end)
hook.Add("PlayerNoClip", "FNaFWorld_DisableNoClip", function() return false end)

hook.Add("ShowHelp", "FNaFWorld_DisableHelp", function() end)
hook.Add("ShowTeam", "FNaFWorld_DisableTeam", function() end)
hook.Add("ShowSpare1", "FNaFWorld_DisableSpare1", function() end)
hook.Add("ShowSpare2", "FNaFWorld_DisableSpare2", function() end)
