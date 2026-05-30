-- ── Suppress / log HUD screens ──────────────────────────────────────
-- Screens được push trước Level:Loaded nên phải buffer log lại
local screenLog   = {}
local logReady    = false

Hooks:Install('UI:PushScreen', 100, function(hookCtx, screen, priority, parentGraph, stateNodeGuid)
    -- Lấy tên screen 1 lần (dùng cho cả chặn lẫn log)
    local uiScreen   = screen ~= nil and UIGraphAsset(screen) or nil
    local screenName = uiScreen ~= nil and uiScreen.name or nil

    -- ── Ẩn RIÊNG từng node (phương pháp chính, theo VEXT ui-disabling sample) ──
    -- Clone screen, erase các node trong Config.SuppressNodes, rồi Pass(clone).
    -- Giữ nguyên các node còn lại trong cùng screen (Health, Hitindicator…).
    local nodesToRemove = screenName ~= nil and Config.SuppressNodes[screenName] or nil
    if nodesToRemove ~= nil and screen ~= nil then
        local clone       = screen:Clone(screen.instanceGuid)
        local screenClone = UIGraphAsset(clone)
        -- Lặp ngược vì sẽ erase phần tử trong mảng nodes.
        for i = #screenClone.nodes, 1, -1 do
            local node = screenClone.nodes[i]
            if node ~= nil and nodesToRemove[tostring(node.name)] then
                screenClone.nodes:erase(i)
            end
        end
        hookCtx:Pass(screenClone, priority, parentGraph, stateNodeGuid)
        return
    end

    -- Ẩn NGUYÊN screen HUD gốc theo Config.SuppressScreens (phương án blunt).
    -- KHÔNG Return() — sẽ cắt pipeline push và làm mất luôn ESC menu (chung screen graph).
    -- Cho push bình thường rồi pop ngay → toàn bộ node trong screen biến mất, menu vẫn sống.
    local suppressWhole = (screenName ~= nil and Config.SuppressScreens[screenName] == true)

    -- Hoặc khớp substring (VD mọi biến thể *Scoreboard*).
    if not suppressWhole and screenName ~= nil and Config.SuppressScreenContains ~= nil then
        for _, pat in ipairs(Config.SuppressScreenContains) do
            if string.find(screenName, pat, 1, true) then
                suppressWhole = true
                break
            end
        end
    end

    if suppressWhole then
        hookCtx:Pass(screen, priority, parentGraph, stateNodeGuid)
        if ClientUtils ~= nil then
            ClientUtils:PopScreen(1)
        end
        return
    end

    if not Config.DebugScreens then
        hookCtx:Pass(screen, priority, parentGraph, stateNodeGuid)
        return
    end
    local partName = 'nil'
    local guid     = 'nil'
    local nodesStr = ''
    if screen ~= nil then
        if screen.partition ~= nil then
            partName = tostring(screen.partition.name)
        end
        if screen.instanceGuid ~= nil then
            guid = screen.instanceGuid:ToString()
        end
        local typeName = screen.typeInfo ~= nil and screen.typeInfo.name or 'nil'

        local screenNameStr = screenName or 'nil'

        -- Log all node names inside this screen (for research)
        if uiScreen ~= nil and uiScreen.nodes ~= nil then
            local nodeNames = {}
            for _, node in ipairs(uiScreen.nodes) do
                if node ~= nil then
                    table.insert(nodeNames, tostring(node.name))
                end
            end
            if #nodeNames > 0 then
                nodesStr = ' | nodes=' .. table.concat(nodeNames, ',')
            end
        end

        local msg = 'partition=' .. partName .. ' | screenName=' .. screenNameStr .. ' | type=' .. typeName .. ' | guid=' .. guid .. nodesStr
        if logReady then
            WebUI:ExecuteJS('console.log("[CleanHUD] PushScreen: ' .. msg .. '")')
        else
            table.insert(screenLog, msg)
        end
    end
    hookCtx:Pass(screen, priority, parentGraph, stateNodeGuid)
end)

Events:Subscribe('Level:Loaded', function()
    logReady = true
    for _, name in ipairs(screenLog) do
        WebUI:ExecuteJS('console.log("[CleanHUD] PushScreen (pre-load): ' .. name .. '")')
    end
    screenLog = {}
end)

-- ── Suppress original BF3 minimap ───────────────────────────────────
-- Hook riêng cho minimap → không đụng screen stack, ESC menu / Ticket / Compass an toàn.
Hooks:Install('UI:RenderMinimap', 100, function(hookCtx)
    if Config.HideMinimap then
        hookCtx:Return()
        return
    end
    hookCtx:Pass()
end)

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
