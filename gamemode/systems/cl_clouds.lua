print("[FNaF World] Loading Cloud System...")

local matCloud = nil
local clouds = {}

-- Initialize a single cloud with random properties in WORLD SPACE
local function CreateCloud()
    local dirRad = math.Rand(0, math.pi * 2)
    local worldW = WORLD_WIDTH * TILE_SIZE
    local worldH = WORLD_HEIGHT * TILE_SIZE
    
    return {
        x = math.random(0, worldW),
        y = math.random(0, worldH),
        vx = math.cos(dirRad) * math.Rand(CLOUD_SPEED_MIN, CLOUD_SPEED_MAX),
        vy = math.sin(dirRad) * math.Rand(CLOUD_SPEED_MIN, CLOUD_SPEED_MAX),
        scale = math.Rand(CLOUD_SCALE_MIN, CLOUD_SCALE_MAX) * SPRITE_SCALE,
        opacity = math.random(CLOUD_OPACITY * 0.7, CLOUD_OPACITY)
    }
end

-- Initialize the cloud system
function FNaFWorld.InitClouds()
    matCloud = Material(CLOUD_TEXTURE, "noclamp smooth")
    clouds = {}
    for i = 1, CLOUD_COUNT do
        table.insert(clouds, CreateCloud())
    end
end

-- Update and render clouds (Now world space, needs cam coordinates)
function FNaFWorld.DrawClouds(camX, camY)
    if not matCloud or matCloud:IsError() then return end

    local scrW, scrH = ScrW(), ScrH()
    local dt = FrameTime()
    
    local worldW = WORLD_WIDTH * TILE_SIZE
    local worldH = WORLD_HEIGHT * TILE_SIZE

    surface.SetMaterial(matCloud)

    for _, cloud in ipairs(clouds) do
        -- Update position in world space
        cloud.x = cloud.x + cloud.vx * dt
        cloud.y = cloud.y + cloud.vy * dt

        -- Handle world wrapping
        local padding = 256 * cloud.scale
        if cloud.x < -padding then cloud.x = worldW + padding
        elseif cloud.x > worldW + padding then cloud.x = -padding end

        if cloud.y < -padding then cloud.y = worldH + padding
        elseif cloud.y > worldH + padding then cloud.y = -padding end

        -- Calculate draw position relative to camera
        -- Fixed coordinate mapping (no parallax) to make them move staticly with the world
        local drawX = (cloud.x - camX) 
        local drawY = (cloud.y - camY)

        -- Render if visible on screen
        local w = matCloud:Width() * cloud.scale
        local h = matCloud:Height() * cloud.scale
        
        if drawX > -w and drawX < scrW + w and drawY > -h and drawY < scrH + h then
            surface.SetDrawColor(255, 255, 255, cloud.opacity)
            surface.DrawTexturedRect(drawX - w/2, drawY - h/2, w, h)
        end
    end
end

print("[FNaF World] Cloud System Loaded.")
