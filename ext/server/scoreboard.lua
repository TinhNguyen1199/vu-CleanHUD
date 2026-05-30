-- ════════════════════════════════════════════
--   CleanHUD — Server Scoreboard
--   Gom stats mỗi Config.ScoreboardInterval giây → broadcast cho client
-- ════════════════════════════════════════════

local elapsed     = 0
local levelLoaded = false

Events:Subscribe('Level:Loaded', function()
    levelLoaded = true
end)

Events:Subscribe('Level:Destroy', function()
    levelLoaded = false
end)

-- Map TeamId → side cho UI (1 = US/trái, 2 = RU/phải). Bỏ qua team khác.
local function teamSide(teamId)
    if teamId == TeamId.Team1 then return 1 end
    if teamId == TeamId.Team2 then return 2 end
    return 0
end

local function buildData()
    local players = {}

    for _, p in ipairs(PlayerManager:GetPlayers()) do
        local side = teamSide(p.teamId)
        if side ~= 0 and p.name ~= nil then
            table.insert(players, {
                name   = p.name,
                team   = side,
                score  = p.score  or 0,
                kills  = p.kills  or 0,
                deaths = p.deaths or 0,
                ping   = p.ping   or 0,
                alive  = (p.alive == true),
                sl     = (p.isSquadLeader == true),
            })
        end
    end

    -- Tickets (float → int). -1/âm = mode không dùng ticket.
    local t1 = math.floor(TicketManager:GetTicketCount(TeamId.Team1) or 0)
    local t2 = math.floor(TicketManager:GetTicketCount(TeamId.Team2) or 0)
    if t1 < 0 then t1 = 0 end
    if t2 < 0 then t2 = 0 end

    return {
        players    = players,
        t1         = t1,
        t2         = t2,
        round      = TicketManager:GetCurrentRound() or 1,
        roundCount = TicketManager:GetRoundCount()   or 1,
        count      = PlayerManager:GetPlayerCount()  or #players,
        map        = SharedUtils:GetLevelName()      or '',
        mode       = SharedUtils:GetCurrentGameMode() or '',
    }
end

local function broadcast()
    NetEvents:Broadcast('CleanHUD:Scoreboard', buildData())
end

-- Poll định kỳ
Events:Subscribe('Engine:Update', function(dt)
    if not levelLoaded then return end
    elapsed = elapsed + dt
    if elapsed < Config.ScoreboardInterval then return end
    elapsed = 0
    broadcast()
end)

-- Cập nhật ngay khi có kill (K/D snappy hơn 2s poll)
Events:Subscribe('Player:Killed', function()
    if not levelLoaded then return end
    broadcast()
end)
