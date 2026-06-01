require('__shared/config')
require('killfeed')
require('ammo-tracker')
require('health-tracker')
require('scoreboard')

-- Đẩy chiều cao màn thật xuống WebUI để scale responsive (rem theo mốc 1080p).
-- WebUI:GetScreenHeight() là nguồn tin cậy hơn window.innerHeight trong Gameface.
local function applyScale()
    if WebUI == nil then return end
    local h = WebUI:GetScreenHeight()
    if h ~= nil and h > 0 then
        WebUI:ExecuteJS('Scale.apply(' .. tostring(h) .. ')')
    end
end

Events:Subscribe('Extension:Loaded', function()
    WebUI:Init()
    WebUI:Show()
    applyScale()
end)

Events:Subscribe('Level:Loaded', function(levelName, gameMode, isDedicatedServer)
    WebUI:Show()
    applyScale()
    WebUI:ExecuteJS('KillFeed.push({killerName:"LEVEL_LOADED",victimName:"OK",weapon:"DEBUG",headshot:false,isMeKill:false,isMeDead:false,isTeamkill:false,isSuicide:false})')
end)
