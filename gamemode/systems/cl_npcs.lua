print("[FNaF World] Loading NPC System...")

local npcMaterials = {}
local animTimer = 0
local animFrameIndex = 1

local NPC_ANIM_SPEED = 0.4 -- NPCs move a bit slower/faster than birds/players? 

-- Cached positions and materials
local npcPositions = nil
local lastSyncSeed = -1

local function InitNPCSession()
    local currentSeed = GetGlobalInt("fnaf_seed", 0)
    if npcPositions and lastSyncSeed == currentSeed then return end
    
    print("[FNaF World] Syncing NPC positions with seed: " .. currentSeed)
    npcPositions = FNaFWorld.GetNPCPositions()
    lastSyncSeed = currentSeed
end

-- Cached materials
local function CacheNPCMaterials()
    if not FNaFWorld.NPCs then return end
    if #npcMaterials == #FNaFWorld.NPCs then return end
    
    npcMaterials = {} -- Reset to ensure consistency
    for i, npc in ipairs(FNaFWorld.NPCs) do
        npcMaterials[i] = {}
        for _, path in ipairs(npc.mats or {}) do
            local mat = Material(path, "noclamp smooth")
            if mat then
                table.insert(npcMaterials[i], mat)
            end
        end
    end
end

-- Draw nametag for NPCs (similar to players)
local function DrawNPCNameTag(name, x, y)
    local spriteTop = y - (PLAYER_SPRITE_SIZE / 2)
    FNaFWorld.QueueNametag(name, x, spriteTop - 12)
end

function FNaFWorld.DrawNPCs(camX, camY)
    local biome = GetCurrentBiome()
    if biome ~= "Fazbear Hills" and biome ~= "Choppy's Woods" then return end
    if not FNaFWorld.NPCs then return end
    
    InitNPCSession()
    CacheNPCMaterials()
    
    local dt = FrameTime()
    local scrW, scrH = ScrW(), ScrH()
    local centerX = (WORLD_WIDTH * TILE_SIZE) / 2
    local centerY = (WORLD_HEIGHT * TILE_SIZE) / 2

    -- Update global NPC animation timer
    animTimer = animTimer + dt
    if animTimer >= NPC_ANIM_SPEED then
        animTimer = 0
        animFrameIndex = animFrameIndex + 1
    end

    for i, npc in ipairs(FNaFWorld.NPCs) do
        local pos = npcPositions[i]
        if not pos then continue end
        
        local worldX = pos.x * TILE_SIZE
        local worldY = pos.y * TILE_SIZE
        
        local drawX = worldX - camX
        local drawY = worldY - camY
        
        -- Render if on screen
        if drawX > -128 and drawX < scrW + 128 and drawY > -128 and drawY < scrH + 128 then
            local mats = npcMaterials[i]
            if not mats or #mats == 0 then continue end

            local frame = (animFrameIndex - 1) % #mats + 1
            local mat = mats[frame]
            
            if mat and not mat:IsError() then
                surface.SetMaterial(mat)
                surface.SetDrawColor(255, 255, 255, 255)
                
                -- Force same size as player (scaled correctly in config)
                local w = PLAYER_SPRITE_SIZE
                local h = PLAYER_SPRITE_SIZE
                
                -- Face the player (Horizontal Flip - Fredbear Only + Distance Check)
                local flip = false
                if npc.name == "Fredbear" or npc.name == "Fredbear_Woods" then
                    local ply = LocalPlayer()
                    if IsValid(ply) then
                        local px = ply:GetNWFloat("px", 0)
                        local py = ply:GetNWFloat("py", 0)
                        
                        -- Only flip if player is within a reasonable distance (e.g., 500 pixels)
                        local dist = math.sqrt((px - worldX)^2 + (py - worldY)^2)
                        if dist < 500 then
                            if px < worldX then
                                flip = true
                            end
                        end
                    end
                end

                if flip then
                    surface.DrawTexturedRectUV(drawX - w/2, drawY - h/2, w, h, 1, 0, 0, 1)
                else
                    surface.DrawTexturedRect(drawX - w/2, drawY - h/2, w, h)
                end
                
                -- Draw Nametag
                local displayName = npc.name
                if displayName == "Fredbear_Woods" then displayName = "Fredbear" end
                DrawNPCNameTag(displayName, drawX, drawY)
                
                -- INTERACTION CHECK (AABB)
                local ply = LocalPlayer()
                if IsValid(ply) then
                    local px = ply:GetNWFloat("px", 0)
                    local py = ply:GetNWFloat("py", 0)
                    local pSize = PLAYER_SPRITE_SIZE
                    
                    -- NPC interaction box (Centered on worldX, worldY in 80px box)
                    local npcIntSize = 64
                    local boxOffset = (TILE_SIZE - pSize) / 2
                    local offset = (pSize - npcIntSize) / 2
                    
                    local nx = worldX + boxOffset + offset
                    local ny = worldY + boxOffset + offset
                    
                    -- INTERACTION TRIGGER
                    local buffer = 10 
                    local inTriggerZone = px < nx + npcIntSize + buffer and 
                                          px + pSize > nx - buffer and 
                                          py < ny + npcIntSize + buffer and 
                                          py + pSize > ny - buffer

                    if inTriggerZone then
                        if not FNaFWorld.IsDialogueActive() and not npc._dialogueStarted then
                            local dialogueKey = npc.name .. "_Intro"
                            
                            -- Logic for NPC intro/followup
                            if npc.name == "Fredbear" then
                                dialogueKey = npc._introSeen and "Fredbear_Followup" or "Fredbear_Intro"
                                npc._introSeen = true
                            elseif npc.name == "Fredbear_Woods" then
                                dialogueKey = npc._introSeen and "Fredbear_Woods_Followup" or "Fredbear_Woods_Intro"
                                npc._introSeen = true
                            elseif npc.name == "DeeDee" then
                                dialogueKey = npc._introSeen and "DeeDee_Followup" or "DeeDee_Intro"
                                npc._introSeen = true
                            end

                            if FNaFWorld.Dialogue[dialogueKey] then
                                FNaFWorld.StartDialogue(dialogueKey, worldX, worldY)
                                npc._dialogueStarted = true
                            end
                        end
                    else
                        -- Reset instantly when you step away from the buffer
                        npc._dialogueStarted = false
                    end
                end
            end
        end
    end
end

print("[FNaF World] NPC System Loaded.")
