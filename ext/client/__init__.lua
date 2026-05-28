require('__shared/config')
require('killfeed')
require('ammo-tracker')

Events:Subscribe('Extension:Loaded', function()
    WebUI:Init()
    WebUI:Show()
end)

Events:Subscribe('Level:Loaded', function(levelName, gameMode, isDedicatedServer)
    WebUI:Show()
    WebUI:ExecuteJS('KillFeed.push({killerName:"LEVEL_LOADED",victimName:"OK",weapon:"DEBUG",headshot:false,isMeKill:false,isMeDead:false,isTeamkill:false,isSuicide:false})')
end)
