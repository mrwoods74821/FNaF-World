print("[FNaF World] Loading Dialogue System...")

local activeDialogue = nil
local currentLineIdx = 1
local displayedText = ""
local charIndex = 0
local typeTimer = 0
local TYPE_SPEED = 0.03

local DIALOGUE_H = 150
local PADDING = 20

local matArrow = Material("fnafworld/interface/arrow.png", "noclamp smooth") -- Assuming an arrow exists or fallback

local npcPosX, npcPosY = 0, 0
local CLOSE_DIST = 200 -- Distance to automatically close dialogue

function FNaFWorld.StartDialogue(key, x, y)
    if activeDialogue then return end
    
    local data = FNaFWorld.Dialogue[key]
    if not data then return end
    
    activeDialogue = data
    currentLineIdx = 1
    displayedText = ""
    charIndex = 0
    typeTimer = 0
    npcPosX, npcPosY = x, y
    
    print("[FNaF World] Started dialogue: " .. key)
end

function FNaFWorld.IsDialogueActive()
    return activeDialogue ~= nil
end

local function NextLine()
    if not activeDialogue then return end
    
    if charIndex < #activeDialogue.lines[currentLineIdx] then
        -- Fast-forward typewriter
        charIndex = #activeDialogue.lines[currentLineIdx]
        displayedText = activeDialogue.lines[currentLineIdx]
        return
    end

    currentLineIdx = currentLineIdx + 1
    if currentLineIdx > #activeDialogue.lines then
        local finishedDialogue = activeDialogue
        activeDialogue = nil
        print("[FNaF World] Dialogue finished.")

        -- Trigger quest notification if applicable
        if finishedDialogue.isQuest then
            FNaFWorld.ShowQuestNotification(finishedDialogue.questName)
        end
    else
        displayedText = ""
        charIndex = 0
        typeTimer = 0
    end
end

-- Advance dialogue with keys or mouse click
hook.Add("PlayerButtonDown", "FNaFWorld_DialogueInput", function(ply, button)
    if not activeDialogue then return end
    if button == KEY_E or button == KEY_SPACE or button == KEY_ENTER or button == MOUSE_LEFT then
        NextLine()
    end
end)

local cachedPortrait = nil
local cachedPortraitPath = ""

function FNaFWorld.DrawDialogue()
    if not activeDialogue then return end
    
    -- Walk-away check
    local ply = LocalPlayer()
    if IsValid(ply) then
        local px = ply:GetNWFloat("px", 0)
        local py = ply:GetNWFloat("py", 0)
        local pSize = PLAYER_SPRITE_SIZE
        
        -- Center-to-center distance check for symmetry
        local dist = math.sqrt(((px + pSize/2) - npcPosX)^2 + ((py + pSize/2) - npcPosY)^2)
        if dist > CLOSE_DIST then
            activeDialogue = nil
            return
        end
    end

    local dt = FrameTime()
    local scrW, scrH = ScrW(), ScrH()
    
    -- Update typewriter
    if charIndex < #activeDialogue.lines[currentLineIdx] then
        typeTimer = typeTimer + dt
        if typeTimer >= TYPE_SPEED then
            typeTimer = 0
            charIndex = charIndex + 1
            displayedText = string.sub(activeDialogue.lines[currentLineIdx], 1, charIndex)
        end
    end

    -- UI Dimensions
    local x = PADDING
    local y = scrH - DIALOGUE_H - PADDING
    local w = scrW - (PADDING * 2)
    local h = DIALOGUE_H

    -- Main Box
    surface.SetDrawColor(0, 0, 0, 255)
    surface.DrawRect(x, y, w, h)
    
    surface.SetDrawColor(255, 255, 255, 255)
    surface.SetTexture(0)
    draw.NoTexture()
    surface.DrawOutlinedRect(x, y, w, h, 3)

    -- Portrait (No Frame)
    local portraitSize = h - 30
    local pFrameX = x + 15
    local pFrameY = y + 15
    
    -- Draw Portrait Image
    if activeDialogue.portrait then
        if cachedPortraitPath ~= activeDialogue.portrait then
            cachedPortrait = Material(activeDialogue.portrait, "noclamp smooth")
            cachedPortraitPath = activeDialogue.portrait
        end
        
        if cachedPortrait and not cachedPortrait:IsError() then
            surface.SetMaterial(cachedPortrait)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.DrawTexturedRect(pFrameX + 5, pFrameY + 5, portraitSize - 10, portraitSize - 10)
        end
    end

    -- Wrapped Text (Start after portrait)
    local textX = pFrameX + portraitSize + 20
    local textW = w - (textX - x) - 20
    
    local wrapped = string.Explode("\n", fnaf_WrapText(displayedText, textW, PLAYER_NAME_FONT))
    for i, line in ipairs(wrapped) do
        draw.SimpleText(line, PLAYER_NAME_FONT, textX, y + 25 + (i-1) * 30, COLOR_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    -- Arrow Button (Static)
    if charIndex >= #activeDialogue.lines[currentLineIdx] then
        draw.SimpleText(">", PLAYER_NAME_FONT, x + w - 30, y + h - 30, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

-- Helper: Basic word wrapper
function fnaf_WrapText(text, width, font)
    surface.SetFont(font)
    local words = string.Explode(" ", text)
    local lines = {}
    local currentLine = ""

    for _, word in ipairs(words) do
        local testLine = currentLine == "" and word or (currentLine .. " " .. word)
        local w, _ = surface.GetTextSize(testLine)
        
        if w > width then
            table.insert(lines, currentLine)
            currentLine = word
        else
            currentLine = testLine
        end
    end
    table.insert(lines, currentLine)
    
    return table.concat(lines, "\n")
end

-- Disable jumping sound/prediction
hook.Add("CreateMove", "FNaFWorld_DisableJump", function(cmd)
    if cmd:KeyDown(IN_JUMP) then
        cmd:RemoveKey(IN_JUMP)
    end
end)

print("[FNaF World] Dialogue System Loaded.")
