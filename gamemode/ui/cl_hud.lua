print("[FNaF World] Loading HUD System...")
-- Material cache for HUD elements
local matOverlay = nil
local matBiomeTitles = {}
local currentCachedBiome = nil

local function CacheHUDMaterials()
    local biome = GetCurrentBiome()
    if currentCachedBiome == biome and matOverlay then return end
    currentCachedBiome = biome

    matOverlay = Material(OVERLAY_TEXTURE, "noclamp smooth")
    for name, data in pairs(BIOMES) do
        matBiomeTitles[name] = Material(data.title, "noclamp smooth")
    end
end

-- Draw HUD elements (Titles, Overlays)
function FNaFWorld.DrawHUD()
    CacheHUDMaterials()
    local scrW, scrH = ScrW(), ScrH()

    -- Draw current biome title (Top Layer)
    local titleMat = matBiomeTitles[GetCurrentBiome()]
    if titleMat and not titleMat:IsError() then
        local padding = 20
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(titleMat)
        surface.DrawTexturedRect(padding, padding, titleMat:Width() * SPRITE_SCALE, titleMat:Height() * SPRITE_SCALE)
    end

    -- Draw TOKENS: 0 (Bottom Right)
    local padding = 20
    draw.SimpleText(
        "TOKENS: 0",
        PLAYER_NAME_FONT .. "Large",
        scrW - padding,
        scrH - padding,
        color_white,
        TEXT_ALIGN_RIGHT,
        TEXT_ALIGN_BOTTOM
    )
end

-- Draw screen overlay (Scanlines)
function FNaFWorld.DrawOverlay()
    local scrW, scrH = ScrW(), ScrH()
    if matOverlay and not matOverlay:IsError() then
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(matOverlay)
        surface.DrawTexturedRect(0, 0, scrW, scrH)
    end
end

-- Hide default HUD elements
local hideElements = {
    ["CHudHealth"] = true,
    ["CHudBattery"] = true,
    ["CHudAmmo"] = true,
    ["CHudSecondaryAmmo"] = true,
    ["CHudCrosshair"] = true,
    ["CHudDamageIndicator"] = true,
    ["CHudDeathNotice"] = true,
    ["CHudGeiger"] = true,
    ["CHudHintDisplay"] = true,
    ["CHudMenu"] = true,
    ["CHudMessage"] = true,
    ["CHudPoisonDamageIndicator"] = true,
    ["CHudSquadStatus"] = true,
    ["CHudTrain"] = true,
    ["CHudVoiceStatus"] = true,
    ["CHudWeapon"] = true,
    ["CHudWeaponSelection"] = true,
    ["CHudZoom"] = true,
}

hook.Add("HUDShouldDraw", "FNaFWorld_HideHUD", function(name)
    if hideElements[name] then return false end
end)
print("[FNaF World] HUD System Loaded.")
