-- Polls local player health at 10/s, sends diffs to WebUI
-- Mirror cấu trúc ammo-tracker.lua (cùng guard Level:Loaded / diff-based)

local INTERVAL   = 0.1
local elapsed    = 0
local lastSent   = {}
local webUIReady = false

-- Guard: Engine:Update fires before WebUI scripts are loaded.
Events:Subscribe('Level:Loaded', function()
    webUIReady = true
    lastSent   = {}
end)

Events:Subscribe('Level:Destroy', function()
    webUIReady = false
    lastSent   = {}
end)

local function sameAsLast(d)
    return d.visible == lastSent.visible
       and d.current == lastSent.current
       and d.max     == lastSent.max
end

Events:Subscribe('Engine:Update', function(dt)
    if not webUIReady then return end
    elapsed = elapsed + dt
    if elapsed < INTERVAL then return end
    elapsed = 0

    local player = PlayerManager:GetLocalPlayer()
    if player == nil then return end

    local soldier = player.soldier
    local visible = (soldier ~= nil)

    local current = 0
    local max     = 100

    if visible then
        local hp    = soldier.health    or 0
        local maxHp = soldier.maxHealth or 100
        current = math.floor(hp + 0.5)
        max     = math.floor(maxHp + 0.5)
        if max <= 0 then max = 100 end
    end

    local d = {
        visible = visible,
        current = current,
        max     = max,
    }

    if sameAsLast(d) then return end
    lastSent = d

    WebUI:ExecuteJS('Health.update(' .. json.encode(d) .. ')')
end)
