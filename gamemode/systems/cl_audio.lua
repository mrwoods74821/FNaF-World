print("[FNaF World] Loading Audio System...")
-- Audio state
local bgMusic = nil
local lastMusicPath = nil
local moveSoundTimer = 0
local MOVE_SOUND_INTERVAL = 0.5

-- Handle biome music and movement sounds
function FNaFWorld.ProcessAudio()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local dt = FrameTime()
    local moving = ply:GetNWBool("moving", false)

    -- Handle biome music
    local targetMusic = nil
    local dialogueActive = FNaFWorld.IsDialogueActive and FNaFWorld.IsDialogueActive()
    
    if dialogueActive then
        targetMusic = "fnafworld/npcs/dialogue.wav"
    else
        local biomeName = GetCurrentBiome()
        local biomeData = BIOMES[biomeName]
        if biomeData then
            targetMusic = biomeData.music
        end
    end

    if targetMusic then
        local prefixedMusic = ")" .. targetMusic
        if lastMusicPath ~= targetMusic then
            print("[FNaF World] Music Change: " .. tostring(targetMusic))
            if bgMusic then bgMusic:Stop() end
            
            bgMusic = CreateSound(ply, prefixedMusic)
            if bgMusic then
                bgMusic:PlayEx(0.3, 100)
                print("[FNaF World] Started Music.")
            end
            lastMusicPath = targetMusic
        elseif bgMusic then
            if not bgMusic:IsPlaying() then
                print("[FNaF World] Music stopped, restarting loop...")
                bgMusic:PlayEx(0.3, 100)
            end
        end
    end

    -- Handle movement sound (timer-based for better looping control)
    if moving then
        moveSoundTimer = moveSoundTimer + dt
        if moveSoundTimer >= MOVE_SOUND_INTERVAL then
            ply:EmitSound(MOVE_SOUND, 75, 100, 0.5)
            moveSoundTimer = 0
        end
    else
        moveSoundTimer = MOVE_SOUND_INTERVAL -- Ready for immediate sound on next move
    end
end
print("[FNaF World] Audio System Loaded.")
