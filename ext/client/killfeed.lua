-- ── Suppress original BF3 kill feed ─────────────────────────────────
Hooks:Install('UI:CreateKillMessage', 100, function(hookCtx)
    hookCtx:Return()
end)

Hooks:Install('UI:CreateKilledOtherMessage', 100, function(hookCtx)
    hookCtx:Return()
end)

Hooks:Install('UI:CreatedSelfKilledMessage', 100, function(hookCtx)
    hookCtx:Return()
end)

-- ── Listen for server-broadcasted killfeed data ─────────────────────
-- Server sends: {victimName, victimTeam, victimSquad,
--                killerName, killerTeam, killerSquad,
--                weapon, isRoadKill, isHeadShot, isRevive}
NetEvents:Subscribe('Killfeed', function(args)
    local localPlayer = PlayerManager:GetLocalPlayer()
    if localPlayer == nil then return end

    local killerName = args[4]
    local victimName = args[1]
    local weapon     = args[7]
    local isRoadKill = args[8]
    local isHeadShot = args[9]
    local isRevive   = args[10]

    local isSuicide  = (weapon == 'SUICIDE' or weapon == 'IS NO MORE')
    local isTeamkill = (weapon == 'TEAMKILL')
    local isMeKill   = (killerName ~= nil and localPlayer.name ~= nil and killerName == localPlayer.name)
    local isMeDead   = (victimName ~= nil and localPlayer.name ~= nil and victimName == localPlayer.name)

    local data = {
        killerName = killerName,
        victimName = victimName,
        weapon     = weapon,
        headshot   = (isHeadShot == true),
        isMeKill   = isMeKill,
        isMeDead   = isMeDead,
        isTeamkill = isTeamkill,
        isSuicide  = isSuicide,
    }

    local js = 'KillFeed.push(' .. json.encode(data) .. ')'
    print('[CleanHUD] JS: ' .. js)
    WebUI:ExecuteJS(js)
end)
