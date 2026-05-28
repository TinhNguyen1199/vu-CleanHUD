-- Polls local player weapon ammo at 10/s, sends diffs to WebUI

local INTERVAL   = 0.1
local elapsed    = 0
local lastSent   = {}
local webUIReady = false

-- Guard: Engine:Update fires before WebUI scripts are loaded.
-- Only start sending after Level:Loaded (confirmed ready by killfeed debug).
Events:Subscribe('Level:Loaded', function()
    webUIReady = true
    lastSent   = {}
end)

Events:Subscribe('Level:Destroy', function()
    webUIReady = false
    lastSent   = {}
end)

local function sameAsLast(d)
    return d.visible   == lastSent.visible
       and d.current   == lastSent.current
       and d.reserve   == lastSent.reserve
       and d.weapon    == lastSent.weapon
       and d.reloading == lastSent.reloading
end

Events:Subscribe('Engine:Update', function(dt)
    if not webUIReady then return end
    elapsed = elapsed + dt
    if elapsed < INTERVAL then return end
    elapsed = 0

    local player = PlayerManager:GetLocalPlayer()
    if player == nil then return end

    local inVehicle  = (player.inVehicle == true)
    local hasSoldier = (player.soldier ~= nil)
    local visible    = hasSoldier and not inVehicle

    local current   = 0
    local reserve   = 0
    local weapon    = ''
    local reloading = false

    if visible then
        local soldier = player.soldier
        reloading = (soldier.isReloading == true)
        local wc = soldier.weaponsComponent
        if wc ~= nil then
            local w = wc.currentWeapon
            if w ~= nil then
                current = w.primaryAmmo   or 0
                reserve = w.secondaryAmmo or 0
                weapon  = w.name          or ''
            end
        end
    end

    local d = {
        visible   = visible,
        current   = current,
        reserve   = reserve,
        weapon    = weapon,
        reloading = reloading,
    }

    if sameAsLast(d) then return end
    lastSent = d

    WebUI:ExecuteJS('Ammo.update(' .. json.encode(d) .. ')')
end)
