print("[FNaF World] Loading Quest System...")

local questPopupActive = false
local questPopupTimer = 0
local QUEST_POPUP_DURATION = 4.0

local activeQuests = {}

-- Colors from reference image
local COLOR_BG = Color(0, 10, 36) -- Dark blue #000a24
local COLOR_WHITE = Color(255, 255, 255)

function FNaFWorld.ShowQuestNotification(questName)
    questPopupActive = true
    questPopupTimer = CurTime() + QUEST_POPUP_DURATION
    
    -- Track quest
    if questName then
        local found = false
        for _, q in ipairs(activeQuests) do
            if q == questName then found = true break end
        end
        if not found then
            table.insert(activeQuests, questName)
        end
    end

    -- Play audio
    surface.PlaySound("fnafworld/player/quest.wav")
    print("[FNaF World] Quest Received: " .. (questName or "Unknown"))
end

function FNaFWorld.DrawQuestTracker()
    if #activeQuests == 0 then return end

    local scrW, scrH = ScrW(), ScrH()
    local padding = 20
    local lineSpacing = 40

    -- Header
    draw.SimpleText(
        "ACTIVE QUESTS",
        PLAYER_NAME_FONT .. "Large",
        scrW - padding,
        padding,
        COLOR_WHITE,
        TEXT_ALIGN_RIGHT,
        TEXT_ALIGN_TOP
    )

    -- Quest List
    for i, quest in ipairs(activeQuests) do
        draw.SimpleText(
            "- " .. quest,
            PLAYER_NAME_FONT,
            scrW - padding,
            padding + 60 + (i - 1) * lineSpacing,
            COLOR_WHITE,
            TEXT_ALIGN_RIGHT,
            TEXT_ALIGN_TOP
        )
    end
end

function FNaFWorld.DrawQuestNotification()
    if not questPopupActive then return end
    
    if CurTime() > questPopupTimer then
        questPopupActive = false
        return
    end

    local scrW, scrH = ScrW(), ScrH()
    
    -- Dimensions and Position (Center Screen)
    local w = 800
    local h = 60
    local x = (scrW - w) / 2
    local y = (scrH - h) / 2
    
    -- 1. Outer White Border (1px)
    surface.SetDrawColor(COLOR_WHITE)
    surface.DrawOutlinedRect(x, y, w, h, 1)
    
    -- 2. Inner Padding (White, 5px)
    local padding = 5
    surface.DrawOutlinedRect(x + 1, y + 1, w - 2, h - 2, padding)
    
    -- 3. Dark Blue Background
    surface.SetDrawColor(COLOR_BG)
    surface.DrawRect(x + padding + 1, y + padding + 1, w - (padding * 2) - 2, h - (padding * 2) - 2)
    
    -- 4. Text "YOU RECEIVED A QUEST"
    draw.SimpleText(
        "YOU RECEIVED A QUEST !",
        PLAYER_NAME_FONT .. "Large",
        x + w / 2,
        y + h / 2,
        COLOR_WHITE,
        TEXT_ALIGN_CENTER,
        TEXT_ALIGN_CENTER
    )
end

print("[FNaF World] Quest System Loaded.")
