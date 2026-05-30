-- ════════════════════════════════════════════
--   CleanHUD — Shared Config
--   Thay đổi ở đây sẽ apply cho cả client/server
-- ════════════════════════════════════════════

Config = {
    -- Kill Feed
    KillFeedDuration   = 5000,  -- ms trước khi entry tự fade
    KillFeedMaxEntries = 6,     -- số entries hiện cùng lúc tối đa

    -- Debug: log tất cả UI:PushScreen ra console devtools (research HUD screens)
    -- Đã xác định: HudMPScreen chứa node Ammo+Health, HudTDMScreen chứa Minimap+TicketCounter
    DebugScreens       = false,

    -- ── Ẩn node CỤ THỂ trong screen (PHƯƠNG PHÁP CHÍNH) ──────────────
    -- Theo VEXT sample chính thức (ui-disabling): clone screen → nodes:erase()
    -- từng node không muốn → hookCtx:Pass(clone). Giữ NGUYÊN các node còn lại.
    -- ⇒ Ẩn được RIÊNG Ammo mà VẪN giữ Health, Hitindicator, ScoreMessage,
    --    VehicleHealth, award sounds. KHÔNG còn phải pop nguyên screen.
    -- Bật thêm node nào thì thêm dòng đó (tên node = tên log từ DebugScreens).
    -- ⚠️ Cần test in-game xác nhận (P2.8) — trước đây tưởng không ẩn được node lẻ.
    SuppressNodes = {
        ['UI/Flow/Screen/HudMPScreen'] = {
            Ammo   = true,
            Health = true,  -- Phase 3: đã có vignette + số HP WebUI thay thế
        },
        -- Phase 5 Minimap: ['UI/Flow/Screen/HudTDMScreen'] = { Minimap = true }
        --   → ẩn riêng Minimap, VẪN giữ TicketCounter + Compass.
    },

    -- Ẩn NGUYÊN screen HUD gốc tại UI:PushScreen (phương án blunt, dự phòng).
    -- ⚠️ KHÔNG dùng hookCtx:Return() — nó cắt ngang pipeline push, làm hỏng luôn
    --    ESC menu (menu nằm chung screen graph với HUD). Thay vào đó: cho screen
    --    push BÌNH THƯỜNG rồi PopScreen(1) ngay lập tức (xem killfeed.lua).
    -- ⚠️ Pop là MẤT HẾT mọi node trong screen → ưu tiên SuppressNodes ở trên.
    SuppressScreens = {
    },

    -- Ẩn screen theo SUBSTRING tên (string.find). Robust hơn liệt kê tên cứng —
    -- BF3 có nhiều biến thể scoreboard screen (32/16 player, squad…) đều chứa
    -- 'Scoreboard'. Pop nguyên screen (nó CHÍNH là scoreboard → không collateral).
    SuppressScreenContains = {
        'Scoreboard',
    },

    -- ── Scoreboard ──────────────────────────────────────────────────
    ScoreboardInterval = 2.0,   -- giây giữa mỗi lần server broadcast stats

    -- Ẩn minimap gốc qua hook riêng UI:RenderMinimap (sạch, không đụng screen stack,
    -- không ảnh hưởng ESC menu / TicketCounter / Compass).
    HideMinimap = true,
}
