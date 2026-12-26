local ADDON_NAME, ns = ...

local pcall = pcall
local type = type
local GetTime = GetTime
local issecretvalue = issecretvalue

local CreateFrame = CreateFrame
local GetCVarBool = GetCVarBool
local IsModifiedClick = IsModifiedClick
local GetNumLootItems = GetNumLootItems
local LootSlot = LootSlot

local tDelay = 0
local LOOT_DEBOUNCE = 0.03
local isLooting = false

local function IsSecret(value)
    return value ~= nil and issecretvalue and issecretvalue(value) or false
end

local function ShouldAutoLoot()
    local defaultOn = false
    if GetCVarBool then
        local ok, val = pcall(GetCVarBool, "autoLootDefault")
        if ok and not IsSecret(val) then
            defaultOn = val and true or false
        end
    end
    local modHeld = false
    if IsModifiedClick then
        local ok, val = pcall(IsModifiedClick, "AUTOLOOTTOGGLE")
        if ok and not IsSecret(val) then
            modHeld = val and true or false
        end
    end
    return defaultOn ~= modHeld
end

local function LootAllFast()
    if isLooting then
        return
    end
    if not ShouldAutoLoot() then
        return
    end
    local now = GetTime and GetTime() or 0
    if (now - tDelay) < LOOT_DEBOUNCE then
        return
    end
    tDelay = now

    if not GetNumLootItems or not LootSlot then
        return
    end
    local okCount, count = pcall(GetNumLootItems)
    if not okCount or IsSecret(count) or type(count) ~= "number" or count <= 0 then
        return
    end

    isLooting = true
    for i = count, 1, -1 do
        pcall(LootSlot, i)
    end
    isLooting = false
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("LOOT_READY")
frame:RegisterEvent("LOOT_CLOSED")
frame:SetScript("OnEvent", function(_, event)
    if event == "LOOT_READY" then
        LootAllFast()
    elseif event == "LOOT_CLOSED" then
        isLooting = false
    end
end)
