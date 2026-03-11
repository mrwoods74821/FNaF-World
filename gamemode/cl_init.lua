print("[FNaF World] Loading Client Init...")
include("shared.lua")

-- =============================================================================
-- CLIENT MODULE LOADER
-- =============================================================================
include("systems/cl_audio.lua")
include("ui/cl_hud.lua")
include("systems/cl_renderer.lua")
include("systems/cl_clouds.lua")
include("systems/cl_birds.lua")
include("systems/cl_npcs.lua")
include("systems/cl_dialogue.lua")
include("systems/cl_quests.lua")

-- The world will be generated once the globals are synced from the server
-- We use a timer to ensure globals are available on the client
timer.Simple(0, function()
    print("[FNaF World] Client synced with Biome: " .. GetCurrentBiome() .. " (Seed: " .. GetGlobalInt("fnaf_seed") .. ")")
    if FNaFWorld and FNaFWorld.GenerateWorld then
        FNaFWorld.GenerateWorld()
    else
        print("[FNaF World] ERROR: GenerateWorld not found!")
    end

    -- Initialize weather and fauna systems
    if FNaFWorld.InitClouds then FNaFWorld.InitClouds() end
    if FNaFWorld.InitBirds then FNaFWorld.InitBirds() end
end)

-- =============================================================================
-- FONT SETUP
-- =============================================================================
surface.CreateFont(PLAYER_NAME_FONT, {
    font = "LCD Solid", -- The internal name from the TTF
    size = 12 * SPRITE_SCALE,
    weight = 500,
    antialias = true,
    shadow = true
})

surface.CreateFont(PLAYER_NAME_FONT .. "Large", {
    font = "LCD Solid",
    size = 18 * SPRITE_SCALE,
    weight = 500,
    antialias = true,
    shadow = true
})

-- =============================================================================
-- MAIN HUD PAINT HOOK
-- =============================================================================
hook.Add("HUDPaint", "FNaFWorld_Main", function()
    -- Clear to black first (Manual Blackout)
    surface.SetDrawColor(0, 0, 0, 255)
    surface.DrawRect(0, 0, ScrW(), ScrH())

    -- Calculate camera once
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local px = ply:GetNWFloat("px", 0)
    local py = ply:GetNWFloat("py", 0)
    local camX = px - ScrW() / 2 + PLAYER_SPRITE_SIZE / 2
    local camY = py - ScrH() / 2 + PLAYER_SPRITE_SIZE / 2

    -- Run components in order
    if FNaFWorld.DrawWorld then FNaFWorld.DrawWorld(camX, camY) end
    if FNaFWorld.DrawNPCs then FNaFWorld.DrawNPCs(camX, camY) end -- NPCs on ground
    if FNaFWorld.DrawClouds then FNaFWorld.DrawClouds(camX, camY) end -- Clouds go over everything
    if FNaFWorld.DrawNametags then FNaFWorld.DrawNametags() end -- Nametags on TOP of everything world-related
    if FNaFWorld.DrawHUD then FNaFWorld.DrawHUD() end -- Tokens/Titles behind dialogue
    if FNaFWorld.DrawDialogue then FNaFWorld.DrawDialogue() end
    if FNaFWorld.DrawQuestNotification then FNaFWorld.DrawQuestNotification() end
    if FNaFWorld.DrawQuestTracker then FNaFWorld.DrawQuestTracker() end
    if FNaFWorld.DrawOverlay then FNaFWorld.DrawOverlay() end -- Scanlines on top
    if FNaFWorld.ProcessAudio then FNaFWorld.ProcessAudio() end
end)

-- Disable standard rendering (This is the most aggressive way)
-- Disable standard rendering
function GM:PreRender()
    -- Clear standard view
end

-- Disable standard scoreboard
function GM:ScoreboardShow() return false end
function GM:ScoreboardHide() return false end

print("[FNaF World] Client Init Loaded.")
