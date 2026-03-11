print("[FNaF World] Loading Renderer...")
-- =============================================================================
-- MATERIAL CACHE
-- =============================================================================
local matGround = {}
local matSprites = {}
local matDetails = {}
local currentCachedBiome = nil

local function CacheRendererMaterials()
    local biome = GetCurrentBiome()
    if currentCachedBiome == biome and matGrass then return end
    currentCachedBiome = biome

    print("[FNaF World] Caching world materials for all biomes...")

    for name, data in pairs(BIOMES) do
        matGround[data.ground] = Material(data.ground, "noclamp smooth")
    end

    for name, path in pairs(MAP_DETAILS) do
        matDetails[name] = Material(path, "noclamp smooth")
        if name:find("trans") then
            matGround[name] = matDetails[name]
        end
    end

    for dir, frames in pairs(PLAYER_SPRITES) do
        matSprites[dir] = {}
        for i, path in ipairs(frames) do
            matSprites[dir][i] = Material(path, "noclamp smooth")
        end
    end
end

-- =============================================================================
-- ANIMATION STATE
-- =============================================================================
local animTimer = 0
local animFrame = 1

-- =============================================================================
-- 2D WORLD RENDERING
-- =============================================================================
FNaFWorld.NametagQueue = {}

function FNaFWorld.QueueNametag(name, x, y)
    table.insert(FNaFWorld.NametagQueue, {name = name, x = x, y = y})
end

function FNaFWorld.DrawNametags()
    for _, tag in ipairs(FNaFWorld.NametagQueue) do
        draw.SimpleText(
            tag.name,
            PLAYER_NAME_FONT,
            tag.x,
            tag.y,
            color_white,
            TEXT_ALIGN_CENTER,
            TEXT_ALIGN_BOTTOM
        )
    end
end

function FNaFWorld.DrawWorld(camX, camY)
    FNaFWorld.NametagQueue = {} -- Reset for current frame
    CacheRendererMaterials()

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local scrW, scrH = ScrW(), ScrH()
    local dt = FrameTime()

    local px = ply:GetNWFloat("px", 0)
    local py = ply:GetNWFloat("py", 0)
    local dir = ply:GetNWInt("dir", DIR_DOWN)
    local moving = ply:GetNWBool("moving", false)

    -- Update animation
    if moving then
        animTimer = animTimer + dt
        if animTimer >= ANIM_FRAME_TIME then
            animTimer = animTimer - ANIM_FRAME_TIME
            animFrame = (animFrame % 2) + 1
        end
    end

    -- World dimensions in pixels
    local worldW = WORLD_WIDTH * TILE_SIZE
    local worldH = WORLD_HEIGHT * TILE_SIZE

    -- Draw ground tiles
    surface.SetDrawColor(255, 255, 255, 255)

    -- Only draw visible tiles
    local startTX = math.max(0, math.floor(camX / TILE_SIZE))
    local startTY = math.max(0, math.floor(camY / TILE_SIZE))
    local endTX = math.min(WORLD_WIDTH - 1, math.floor((camX + scrW) / TILE_SIZE))
    local endTY = math.min(WORLD_HEIGHT - 1, math.floor((camY + scrH) / TILE_SIZE))

    local defaultGround = GetCurrentGroundTile()

    -- Draw base ground tiles first
    for tx = startTX, endTX do
        for ty = startTY, endTY do
            local drawX = tx * TILE_SIZE - camX
            local drawY = ty * TILE_SIZE - camY
            
            local groundType = (FNaFWorld.GroundGrid and FNaFWorld.GroundGrid[tx]) and FNaFWorld.GroundGrid[tx][ty] or defaultGround
            
            -- If it's a transition, draw a base ground tile first (Fazbear Hills grass)
            if groundType:find("trans") then
                local baseMat = matGround["fnafworld/worlds/grass1.png"]
                if baseMat and not baseMat:IsError() then
                    surface.SetMaterial(baseMat)
                    surface.DrawTexturedRect(drawX, drawY, TILE_SIZE, TILE_SIZE)
                end
                continue 
            end

            local mat = matGround[groundType]
            if mat and not mat:IsError() then
                surface.SetMaterial(mat)
                
                -- Special Case: Make grass2 tile larger (2x2 grid for one texture repeat)
                if groundType:find("grass2") then
                    local uL = (tx % 2) * 0.5
                    local vL = (ty % 2) * 0.5
                    surface.DrawTexturedRectUV(drawX, drawY, TILE_SIZE, TILE_SIZE, uL, vL, uL + 0.5, vL + 0.5)
                else
                    surface.DrawTexturedRect(drawX, drawY, TILE_SIZE, TILE_SIZE)
                end
            end
        end
    end

    -- Draw transition overlays (drawn after base ground for overlap)
    for tx = startTX, endTX do
        for ty = startTY, endTY do
            local groundType = (FNaFWorld.GroundGrid and FNaFWorld.GroundGrid[tx]) and FNaFWorld.GroundGrid[tx][ty] or defaultGround
            if not groundType:find("trans") then continue end

            local mat = matGround[groundType]
            if mat and not mat:IsError() then
                local drawX = tx * TILE_SIZE - camX
                local drawY = ty * TILE_SIZE - camY

                -- Use smaller scale for transitions as requested (0.4x to prevent overlaps)
                local scale = SPRITE_SCALE * 0.4
                local w = mat:Width() * scale
                local h = mat:Height() * scale

                -- Center the transition overlay on the tile
                local drawX_final = drawX + (TILE_SIZE - w) / 2
                local drawY_final = drawY + (TILE_SIZE - h) / 2

                surface.SetMaterial(mat)
                surface.DrawTexturedRect(drawX_final, drawY_final, w, h)
            end
        end
    end

    -- Update Birds
    if FNaFWorld.UpdateBirds then
        local px = ply:GetNWFloat("px", 0) + PLAYER_SPRITE_SIZE / 2
        local py = ply:GetNWFloat("py", 0) + PLAYER_SPRITE_SIZE / 2
        FNaFWorld.UpdateBirds(FrameTime(), px, py)
    end

    -- Draw map details and players (Y-Sorted for depth)
    surface.SetDrawColor(255, 255, 255, 255)
    local drawList = {}
    local floorDetails = {}

    -- Flora types that should always stay on ground
    local floraTypes = { ["flowers"] = true, ["dead-grass"] = true, ["mushroom1"] = true, ["mushroom2"] = true, ["dead-bush"] = true }

    -- Collect visible world objects
    local buffer = 256
    for _, obj in ipairs(WORLD_OBJECTS) do
        local ox = obj.x * TILE_SIZE
        local oy = obj.y * TILE_SIZE
        local drawX = ox - camX
        local drawY = oy - camY

        if drawX > -buffer and drawX < scrW + buffer
            and drawY > -buffer and drawY < scrH + buffer then
            
            if floraTypes[obj.type] then
                -- Flora pass (Drawn first, no Y-sort with player)
                table.insert(floorDetails, {
                    type = "obj",
                    data = obj,
                    drawX = drawX,
                    drawY = drawY
                })
            else
                -- Entity pass (Y-Sorted with depth)
                table.insert(drawList, {
                    type = "obj",
                    sortY = oy + TILE_SIZE, -- Use BOTTOM of tile for sorting
                    data = obj,
                    drawX = drawX,
                    drawY = drawY
                })
            end
        end
    end

    -- Collect visible players
    for _, p in ipairs(player.GetAll()) do
        local ppx = p:GetNWFloat("px", 0)
        local ppy = p:GetNWFloat("py", 0)
        local drawX = ppx - camX
        local drawY = ppy - camY

        if drawX > -PLAYER_SPRITE_SIZE and drawX < scrW + PLAYER_SPRITE_SIZE
            and drawY > -PLAYER_SPRITE_SIZE and drawY < scrH + PLAYER_SPRITE_SIZE then
            
            table.insert(drawList, {
                type = "player",
                sortY = ppy + PLAYER_SPRITE_SIZE, -- Use BOTTOM of player sprite
                data = p,
                drawX = drawX,
                drawY = drawY
            })
        end
    end

    -- Collect sitting birds for Y-sorting
    if FNaFWorld.GetBirds then
        for _, b in ipairs(FNaFWorld.GetBirds()) do
            if b.state == BIRD_STATE_SITTING then
                local drawX = b.x - camX
                local drawY = b.y - camY
                if drawX > -64 and drawX < scrW + 64 and drawY > -64 and drawY < scrH + 64 then
                    table.insert(drawList, {
                        type = "bird",
                        sortY = b.y + 4, -- Foot level for birds
                        data = b,
                        drawX = drawX,
                        drawY = drawY
                    })
                end
            end
        end
    end

    -- DRAW FLOOR DETAILS (Flowers etc)
    for _, item in ipairs(floorDetails) do
        local obj = item.data
        local mat = matDetails[obj.type]
        if mat and not mat:IsError() then
            local scale = SPRITE_SCALE * 0.4
            if obj.type == "dead-grass" then scale = SPRITE_SCALE * 0.8 end
            local w = mat:Width() * scale
            local h = mat:Height() * scale
            local drawX_centered = item.drawX + (PLAYER_SPRITE_SIZE - w) / 2
            local drawY_bottom = item.drawY + PLAYER_SPRITE_SIZE - h
            surface.SetMaterial(mat)
            surface.DrawTexturedRect(drawX_centered, drawY_bottom, w, h)
        end
    end

    -- SORT ENTITIES BY Y
    table.sort(drawList, function(a, b)
        return a.sortY < b.sortY
    end)

    -- DRAW ENTITIES (Trees, Players, Birds, Rocks)
    for _, item in ipairs(drawList) do
        if item.type == "obj" then
            local obj = item.data
            local mat = matDetails[obj.type]
            if mat and not mat:IsError() then
                local w, h
                local isTree = obj.type == "tree" or obj.type == "dead-tree"

                if obj.hasCollision and not isTree then
                    w, h = PLAYER_SPRITE_SIZE, PLAYER_SPRITE_SIZE
                else
                    local scale = SPRITE_SCALE * 0.4
                    if obj.type == "tree" then
                        scale = SPRITE_SCALE * 0.8
                    elseif obj.type == "dead-tree" then
                        scale = SPRITE_SCALE * 0.6
                    end
                    w = mat:Width() * scale
                    h = mat:Height() * scale
                end

                local drawX_centered = item.drawX + (PLAYER_SPRITE_SIZE - w) / 2
                local drawY_bottom = item.drawY + PLAYER_SPRITE_SIZE - h

                surface.SetMaterial(mat)
                surface.DrawTexturedRect(drawX_centered, drawY_bottom, w, h)
            end
        elseif item.type == "player" then
            local p = item.data
            local pdir = p:GetNWInt("dir", DIR_DOWN)
            local pmoving = p:GetNWBool("moving", false)

            local frame = 1
            if p == ply then
                frame = animFrame
            else
                p._lastFrame = p._lastFrame or 1
                if pmoving then
                    p._lastFrame = (math.floor(CurTime() / ANIM_FRAME_TIME) % 2) + 1
                end
                frame = p._lastFrame
            end

            local spriteMat = matSprites[pdir] and matSprites[pdir][frame]
            if spriteMat and not spriteMat:IsError() then
                surface.SetDrawColor(255, 255, 255, 255)
                surface.SetMaterial(spriteMat)
                surface.DrawTexturedRect(item.drawX, item.drawY, PLAYER_SPRITE_SIZE, PLAYER_SPRITE_SIZE)
            else
                draw.RoundedBox(0, item.drawX, item.drawY, PLAYER_SPRITE_SIZE, PLAYER_SPRITE_SIZE, Color(200, 150, 50))
            end

            FNaFWorld.QueueNametag(p:Nick(), item.drawX + PLAYER_SPRITE_SIZE / 2, item.drawY - 12)
        elseif item.type == "bird" then
            local b = item.data
            local mat = FNaFWorld.GetSitMaterial()
            if mat then
                surface.SetMaterial(mat)
                surface.SetDrawColor(255, 255, 255, 255)
                local w = mat:Width() * BIRD_SCALE * SPRITE_SCALE
                local h = mat:Height() * BIRD_SCALE * SPRITE_SCALE
                surface.DrawTexturedRect(item.drawX - w/2, item.drawY - h/2, w, h)
            end
        end
    end

    -- Draw overlay pass for things that should always be on top (flying birds, etc.)
    if FNaFWorld.DrawBirds then
        FNaFWorld.DrawBirds(camX, camY)
    end

    -- Draw world border indicator
    local borderLeft = -camX
    local borderTop = -camY
    local borderRight = worldW - camX
    local borderBottom = worldH - camY

    surface.SetDrawColor(80, 60, 40, 200)
    -- Top
    if borderTop > 0 then surface.DrawRect(0, 0, scrW, borderTop) end
    -- Bottom
    if borderBottom < scrH then surface.DrawRect(0, borderBottom, scrW, scrH - borderBottom) end
    -- Left
    if borderLeft > 0 then surface.DrawRect(0, math.max(0, borderTop), borderLeft, math.min(scrH, borderBottom) - math.max(0, borderTop)) end
    -- Right
    if borderRight < scrW then surface.DrawRect(borderRight, math.max(0, borderTop), scrW - borderRight, math.min(scrH, borderBottom) - math.max(0, borderTop)) end
end

-- CAMERA OVERRIDE - Lock to top-down 2D
hook.Add("CalcView", "FNaFWorld_View", function(ply, pos, angles, fov)
    local view = {}
    view.origin = Vector(0, 0, 1000)
    view.angles = Angle(90, 0, 0)
    view.fov = fov
    view.drawviewer = false
    return view
end)

-- INPUT: Map arrow keys to movement buttons
hook.Add("CreateMove", "FNaFWorld_Input", function(cmd)
    if input.IsKeyDown(KEY_UP) then cmd:SetButtons(bit.bor(cmd:GetButtons(), IN_FORWARD)) end
    if input.IsKeyDown(KEY_DOWN) then cmd:SetButtons(bit.bor(cmd:GetButtons(), IN_BACK)) end
    if input.IsKeyDown(KEY_LEFT) then cmd:SetButtons(bit.bor(cmd:GetButtons(), IN_MOVELEFT)) end
    if input.IsKeyDown(KEY_RIGHT) then cmd:SetButtons(bit.bor(cmd:GetButtons(), IN_MOVERIGHT)) end
end)

-- DISABLE 3D RENDERING
hook.Add("PostRender", "FNaFWorld_Blackout", function()
    -- Only blackout if we're not drawing anything else
    -- But usually RenderScene override is better.
end)

hook.Add("ShouldDrawLocalPlayer", "FNaFWorld_HidePlayer", function() return false end)
print("[FNaF World] Renderer Loaded.")
