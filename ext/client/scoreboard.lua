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

-- ── Tab giữ để mở (edge-trigger, không spam mỗi frame) ──────────────
Events:Subscribe('Engine:Update', function()
    if InputManager:WentKeyDown(InputDeviceKeys.IDK_Tab) then
        WebUI:ExecuteJS('Scoreboard.show()')
    elseif InputManager:WentKeyUp(InputDeviceKeys.IDK_Tab) then
        WebUI:ExecuteJS('Scoreboard.hide()')
    end
end)
