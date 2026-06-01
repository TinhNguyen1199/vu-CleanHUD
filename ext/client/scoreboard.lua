-- ════════════════════════════════════════════
--   CleanHUD — Client Scoreboard
--   Nhận stats từ server, gắn cờ "me", đẩy lên WebUI.
--   Tab giữ = mở (edge-trigger qua InputManager).
-- ════════════════════════════════════════════

-- ── Nhận data từ server ─────────────────────────────────────────────
NetEvents:Subscribe('CleanHUD:Scoreboard', function(data)
    if data == nil then return end

    -- Gắn cờ player local để JS highlight đúng hàng (so tên, giống killfeed)
    local localPlayer = PlayerManager:GetLocalPlayer()
    local myName = localPlayer ~= nil and localPlayer.name or nil
    if myName ~= nil and data.players ~= nil then
        for _, pl in ipairs(data.players) do
            pl.me = (pl.name == myName)
        end
    end

    WebUI:ExecuteJS('Scoreboard.update(' .. json.encode(data) .. ')')
end)

-- ── Tab giữ để mở ───────────────────────────────────────────────────
-- Dùng level-detect IsKeyDown + tự track edge qua `tabOpen`.
-- (WentKeyDown/WentKeyUp tỏ ra kích lại mỗi frame khi giữ Tab → show() gọi
--  liên tục → re-render → hàng tên nháy. Cách này show()/hide() đúng 1 lần.)
local tabOpen = false
Events:Subscribe('Engine:Update', function()
    local down = InputManager:IsKeyDown(InputDeviceKeys.IDK_Tab)
    if down and not tabOpen then
        tabOpen = true
        WebUI:ExecuteJS('Scoreboard.show()')
    elseif not down and tabOpen then
        tabOpen = false
        WebUI:ExecuteJS('Scoreboard.hide()')
    end
end)
