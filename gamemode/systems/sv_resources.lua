-- =============================================================================
-- RESOURCE DOWNLOADING
-- =============================================================================

-- Register PNG assets for all biomes for download
resource.AddFile("materials/" .. OVERLAY_TEXTURE)

for _, data in pairs(BIOMES) do
    if data.ground then
        resource.AddFile("materials/" .. data.ground)
    end
    if data.title then
        resource.AddFile("materials/" .. data.title)
    end
    if data.music then
        resource.AddFile("sound/" .. data.music)
    end
end

resource.AddFile("resource/fonts/LcdSolid-VPzB.ttf")
resource.AddFile("sound/" .. MOVE_SOUND)

-- Register map details for download
for _, path in pairs(MAP_DETAILS) do
    resource.AddFile("materials/" .. path)
end
for _, frames in pairs(PLAYER_SPRITES) do
    for _, path in ipairs(frames) do
        resource.AddFile("materials/" .. path)
    end
end
