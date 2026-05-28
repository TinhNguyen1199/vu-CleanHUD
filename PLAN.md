# 🎮 CleanHUD — VU Mod Plan
> Mod thay thế HUD Battlefield 3 bằng giao diện tối giản, hiện đại

**Ngày bắt đầu:** 2026-05-27  
**Trạng thái tổng thể:** 🟡 Planning

---

## ✅ Đánh giá khả thi (Feasibility Check)

| Component | Khả thi | API/Method | Ghi chú |
|-----------|---------|-----------|---------|
| Kill Feed | ✅ **FULL** | `Player:Killed` event + Hook `UI:CreateKillMessage` | Hook để chặn cái gốc |
| Health Bar / Vignette | ✅ **FULL** | `Soldier:HealthAction` event, `SoldierEntity.health` | Poll qua `Engine:Update` |
| Ammo Counter | ✅ **FULL** | `WeaponFiring:UpdateAmmo`, `SoldierWeapon.primaryAmmo` | Cần test data format |
| Scoreboard | ✅ **FULL** | `PlayerManager:GetPlayers()`, `player.kills/deaths/score/ping` | NetEvents server→client |
| Ticket Counter | ✅ **FULL** | `TicketManager:GetTicketCount(team)` | Server-side only |
| Settings Menu | ✅ **FULL** | `SettingsManager:DeclareNumber/Bool/Option` | Native VU settings panel |
| Objective Notifications | ✅ **FULL** | `CapturePoint:Captured/Lost`, `Vehicle:Destroyed` | Dễ implement |
| Minimap (player dots) | ⚠️ **PARTIAL** | `SoldierEntity.worldTransform` + tính map coords thủ công | Cần research level bounds |
| Minimap (map texture) | ⚠️ **RESEARCH** | `fb://` Frostbite textures | Cần tìm GUID minimap texture |
| **Ẩn HUD gốc** | ⚠️ **PARTIAL** | Hook `UI:RenderMinimap`, `UI:CreateKillMessage` | HUD chính (HP/Ammo) cần research thêm |

### 🚨 Rủi ro chính:
1. **Ẩn HUD gốc** — Không có hook trực tiếp cho health bar và ammo gốc. Giải pháp dự phòng: dùng WebUI overlay phủ lên trên
2. **Minimap map texture** — Cần tìm đúng GUID texture cho từng map BF3
3. **Gameface giới hạn** — Không có CSS Grid, `display:inline-block`, không có `<canvas>` WebGL
4. **ExecuteJS 30/s** — Cần throttle update loop, không update quá nhanh

### 🔬 P0.5 Research — Ẩn HUD gốc

**Kết quả:** Không có hook trực tiếp cho health bar / ammo counter. Danh sách hook UI hiện có:
`UI:CreateKillMessage`, `UI:CreateKilledOtherMessage`, `UI:CreatedSelfKilledMessage`,
`UI:DrawEnemyNametag`, `UI:DrawFriendlyNametag`, `UI:DrawSquadNametag`,
`UI:DrawNametags`, `UI:DrawMoreNametags`, `UI:NametagsShouldUpdate`,
`UI:RenderMinimap`, `UI:PushScreen`, `UI:EnableCursorMode`, `UI:InputConceptEvent`

**Hướng giải quyết (ưu tiên thử theo thứ tự):**

**Option A — `UI:PushScreen` hook** *(promising, cần test)*
```lua
-- Chặn toàn bộ HUD screen gốc bằng cách inspect DataContainer name
Hooks:Install('UI:PushScreen', 100, function(hookCtx, screen, priority, parentGraph, stateNodeGuid)
    if screen ~= nil then
        -- print(screen.typeInfo.name) → log trong devtools để tìm tên screen HUD
        -- Nếu tìm được đúng tên (VD: "SoldierHUD") thì:
        -- hookCtx:Return(false)
    end
end)
```
*Cần test trong game: bật logging để xem tất cả screen được push, tìm screen nào là health/ammo HUD*

**Option B — WebUI overlay che HUD gốc** *(fallback chắc chắn)*
```
Đặt div đen/transparent phủ đúng vị trí health bar + ammo gốc
BF3 HUD gốc:
  - Health bar: góc dưới trái, ~220×40px tính từ (0, 1080-80)
  - Ammo:       góc dưới phải, ~160×60px tính từ (1920-180, 1080-80)
```

### 🔬 P0.6 Research — Minimap Texture

**Phát hiện quan trọng:** Không cần GUID! Dùng `fb://` path trực tiếp trong WebUI `<img>`:

```html
<!-- Gameface đọc texture Frostbite qua fb:// protocol -->
<img id="minimap-bg" src="" />
```

```lua
-- Khi level load xong, set src theo map name
Events:Subscribe('Level:Loaded', function(levelName)
    -- levelName VD: "Levels/MP_Subway/MP_Subway"
    local levelDir = levelName:match('(Levels/[^/]+)/')
    if levelDir then
        local path = 'fb://' .. levelDir .. '/UI/MiniMap'
        WebUI:ExecuteJS('Minimap.setTexture("' .. path .. '")')
    end
end)
```

**BF3 Map Internal Names:**
| Internal | Tên map |
|----------|---------|
| `MP_Subway` | Operation Métro |
| `MP_001` | Grand Bazaar |
| `MP_003` | Tehran Highway |
| `MP_007` | Caspian Border |
| `MP_011` | Seine Crossing |
| `MP_012` | Operation Firestorm |
| `MP_013` | Damavand Peak |
| `MP_017` | Noshahr Canals |
| `MP_018` | Kharg Island |

*Lưu ý: texture phải load sau `Level:Loaded`. Cần test trong game để xác nhận path đúng.*

---

## 🏗️ Cấu trúc Mod

```
newUI/
├── PLAN.md                         ← File này
├── mod.json                        ← Chưa tạo
├── ext/
│   ├── client/
│   │   ├── __init__.lua            ← Khởi tạo WebUI, subscribe events
│   │   ├── hud-controller.lua      ← Bridge: game data → WebUI
│   │   ├── health-tracker.lua      ← Track HP từ SoldierEntity
│   │   ├── ammo-tracker.lua        ← Track ammo từ SoldierWeapon
│   │   ├── killfeed.lua            ← Kill events + hook UI:CreateKillMessage
│   │   └── minimap.lua             ← Player positions → map coords
│   ├── server/
│   │   ├── __init__.lua            ← Subscribe server events
│   │   └── scoreboard.lua          ← Gửi scoreboard data qua NetEvents
│   └── shared/
│       └── config.lua              ← Shared constants
└── WebUI/
    ├── index.html
    ├── css/
    │   ├── base.css                ← Reset + variables
    │   ├── minimap.css
    │   ├── health.css
    │   ├── ammo.css
    │   ├── scoreboard.css
    │   ├── killfeed.css
    │   └── notifications.css
    ├── js/
    │   ├── main.js                 ← Init + event listeners từ Lua
    │   ├── minimap.js
    │   ├── health.js
    │   ├── ammo.js
    │   ├── scoreboard.js
    │   ├── killfeed.js
    │   └── notifications.js
    └── assets/
        ├── fonts/                  ← .ttf / .otf only
        └── icons/                  ← SVG weapons, objectives
```

---

## 📋 Phases & Tasks

### Phase 0 — Setup & Research
- [x] **P0.1** Tạo `mod.json` cơ bản
- [x] **P0.2** Tạo `ext/client/__init__.lua` + `WebUI/index.html` trống để test
- [x] **P0.3** Compile `ui.vuic` thành công — 591 KB, 10 files (fonts + css + js + html)
- [ ] **P0.4** Test launch mod trong VU, mở devtools tại `http://localhost:8884` ← *user làm*
- [x] **P0.5** **Research:** Tìm cách ẩn health/ammo HUD gốc → **kết quả bên dưới**
- [x] **P0.6** **Research:** Minimap texture → dùng `fb://` path, không cần GUID → **kết quả bên dưới**

---

### Phase 1 — Kill Feed (Dễ nhất, làm trước)
- [x] **P1.1** Hook `UI:CreateKillMessage` → `hookCtx:Return()` để chặn kill feed gốc
- [x] **P1.2** Hook `UI:CreateKilledOtherMessage` → chặn
- [x] **P1.3** Subscribe `Player:Killed` (client) → gửi data lên WebUI
- [x] **P1.4** HTML/CSS: Kill feed component (góc trên phải, slide-in từ phải)
- [x] **P1.5** JS: `KillFeed.push(data)` — xử lý tất cả states
- [x] **P1.6** Animation: fade out sau 5 giây (configurable)
- [x] **P1.7** Highlight khi local player kill / chết (gold / red)
- [x] **P1.8** Test & polish — confirmed working in VU ✓

**API cần dùng:**
```lua
-- client/__init__.lua
Hooks:Install('UI:CreateKillMessage', 100, function(hookCtx, ...) hookCtx:Return() end)
Events:Subscribe('Player:Killed', function(victim, killer, weapon, headshot)
    local localPlayer = PlayerManager:GetLocalPlayer()
    WebUI:ExecuteJS('showKill(' .. json.encode({...}) .. ')')
end)
```

---

### Phase 2 — Ammo Counter
- [x] **P2.1** Poll `Engine:Update` (10/s) → đọc `weapon.primaryAmmo`, `secondaryAmmo`, `soldier.isReloading`
- [x] **P2.2** Weapon name tự cập nhật trong poll (không cần event riêng)
- [x] **P2.3** `isReloading` từ `soldier.isReloading` → CSS class `reloading` + label
- [x] **P2.4** `player.inVehicle` check → ẩn ammo khi trong xe / chết
- [x] **P2.5** HTML/CSS: Ammo component góc dưới phải (bar + số, px units)
- [x] **P2.6** JS: `Ammo.update({visible, current, reserve, reloading, weapon})`
- [x] **P2.7** Màu bar: xanh (#4fc3f7) → vàng (≤50%) → đỏ (≤20%)
- [ ] **P2.8** Test & polish — cần load trong VU

**API cần dùng:**
```lua
-- Đọc ammo từ SoldierWeapon
local player = PlayerManager:GetLocalPlayer()
if player and player.soldier then
    local weapon = player.soldier.weaponsComponent.currentWeapon
    local current = weapon.primaryAmmo
    local reserve = weapon.secondaryAmmo
end
```

---

### Phase 3 — Health Bar / Vignette
- [ ] **P3.1** Subscribe `Soldier:HealthAction` → nhận HP updates
- [ ] **P3.2** Poll `SoldierEntity.health` qua `Engine:Update` (throttle 10/s)
- [ ] **P3.3** HTML/CSS: Vignette overlay (viền màn hình đỏ)
- [ ] **P3.4** HTML/CSS: HP number nhỏ (chỉ hiện khi < 100%)
- [ ] **P3.5** JS: `updateHealth(current, max)` → tính %
- [ ] **P3.6** Animation: pulse khi HP thấp
- [ ] **P3.7** Desaturate effect khi HP < 20%
- [ ] **P3.8** Ẩn/show HP bar của gốc (research P0.5)
- [ ] **P3.9** Test & polish

---

### Phase 4 — Scoreboard
> 🎨 **UI ĐÃ CHỐT** — Preview: `newUI/preview-scoreboard.html` (v0.4)
> Style: Military Dark, transparent bg, glassmorphism rows, scanline+noise, ticket shimmer, snap animation
> Toggle: Tab hold = mở, thả = đóng. Stagger rows 18ms/row từ 2 bên vào giữa.

- [ ] **P4.1** Server: collect player stats mỗi 2 giây → NetEvents gửi client
- [ ] **P4.2** Server: subscribe `Player:Killed`, `Player:Score`, `Player:TeamChange` → update
- [ ] **P4.3** Client: hook Tab key qua `InputManager` → show/hide WebUI scoreboard
- [ ] **P4.4** Port HTML/CSS từ `preview-scoreboard.html` → WebUI (đổi Grid→Flexbox nếu cần)
- [ ] **P4.5** JS: `updateScoreboard(data)` → sort by score + render rows động
- [ ] **P4.6** JS: `updateTickets(us, ru)` → animate ticket bar width
- [ ] **P4.7** Test animation trong Gameface (`-dwebui` + Chrome localhost:8884)
- [ ] **P4.8** Test với 32 players, nhiều game modes
- [ ] **P4.9** Polish & fix Gameface CSS issues

**API cần dùng:**
```lua
-- server/scoreboard.lua
local function buildScoreboardData()
    local data = {
        team1Tickets = TicketManager:GetTicketCount(TeamId.Team1),
        team2Tickets = TicketManager:GetTicketCount(TeamId.Team2),
        players = {}
    }
    for _, p in ipairs(PlayerManager:GetPlayers()) do
        table.insert(data.players, {
            name = p.name, kills = p.kills, deaths = p.deaths,
            score = p.score, ping = p.ping, teamId = p.teamId,
            squadId = p.squadId, isSquadLeader = p.isSquadLeader
        })
    end
    return data
end
-- NetEvents:Broadcast('CleanHUD:Scoreboard', data)
```

---

### Phase 5 — Minimap
- [ ] **P5.1** Research: lấy level bounds (map kích thước thực tế)
- [ ] **P5.2** Research: minimap texture GUID từ Frostbite
- [ ] **P5.3** Client: poll player positions qua `SoldierEntity.worldTransform`
- [ ] **P5.4** Convert world coords → minimap UV coords
- [ ] **P5.5** HTML/CSS: Minimap container (tròn hoặc vuông bo góc)
- [ ] **P5.6** JS: render player dots + local player arrow
- [ ] **P5.7** Hook `UI:RenderMinimap` → ẩn minimap gốc
- [ ] **P5.8** Fade animation khi không có action
- [ ] **P5.9** Test trên nhiều maps
- [ ] **P5.10** Polish

---

### Phase 6 — Objective Notifications
- [ ] **P6.1** Subscribe `CapturePoint:Captured`, `CapturePoint:Lost`
- [ ] **P6.2** Subscribe `Vehicle:Destroyed`
- [ ] **P6.3** HTML/CSS: Toast notification nhỏ góc trên
- [ ] **P6.4** JS: queue notification → slide-in → fade out
- [ ] **P6.5** Icon SVG cho từng loại sự kiện
- [ ] **P6.6** Test & polish

---

### Phase 7 — Settings Menu
- [ ] **P7.1** Khai báo settings: HUD opacity, minimap size/mode, health style
- [ ] **P7.2** Khai báo settings: killfeed duration, crosshair type
- [ ] **P7.3** Khai báo settings: color theme
- [ ] **P7.4** Subscribe `SettingsManager:SettingsChanged` → gửi settings xuống WebUI
- [ ] **P7.5** JS: apply theme + update all components
- [ ] **P7.6** Test save/load settings

```lua
-- Ví dụ
local hudOpacity = SettingsManager:DeclareNumber({
    name = 'cleanhud_opacity', label = 'HUD Opacity',
    defaultValue = 0.8, minValue = 0.2, maxValue = 1.0
})
```

---

### Phase 8 — Polish & Release
- [ ] **P8.1** Performance audit: giảm ExecuteJS calls, throttle updates
- [ ] **P8.2** Test responsive design trên 1080p, 1440p, 4K (`vh` units)
- [ ] **P8.3** Test tất cả game modes: CQ, Rush, TDM, SQDM
- [ ] **P8.4** Test với nhiều player counts: 1v1 → 32v32
- [ ] **P8.5** Viết README.md
- [ ] **P8.6** Build final `ui.vuic`
- [ ] **P8.7** Package & upload

---

## 🚦 Trạng thái hiện tại

| Phase | Trạng thái | Hoàn thành |
|-------|-----------|-----------|
| Phase 0 — Setup | 🟢 Done* | 5/6 |
| Phase 1 — Kill Feed | 🟢 Done | 8/8 |
| Phase 2 — Ammo Counter | 🟡 In Progress | 7/8 |
| Phase 3 — Health Bar | 🔴 Chưa bắt đầu | 0/9 |
| Phase 4 — Scoreboard | 🔴 Chưa bắt đầu | 0/10 |
| Phase 5 — Minimap | 🔴 Chưa bắt đầu | 0/10 |
| Phase 6 — Notifications | 🔴 Chưa bắt đầu | 0/6 |
| Phase 7 — Settings | 🔴 Chưa bắt đầu | 0/6 |
| Phase 8 — Polish | 🔴 Chưa bắt đầu | 0/7 |

**Tổng tiến độ: 20 / 70 tasks**

---

## ⚠️ Giới hạn Gameface (PHẢI NHỚ)

```
❌ Không dùng: CSS Grid, display:inline, display:inline-block
❌ Không dùng: :nth-last-child selector
❌ Không dùng: CSS variables trong shorthand (border: solid var(--w) var(--c))
❌ Không dùng: <audio> element
❌ Không dùng: AudioContext / Web Audio API
❌ Không dùng: <canvas> WebGL (chỉ có 2D context)
❌ Không dùng: WebM audio (chỉ qua <video> element)
❌ Font: chỉ .ttf, .ttc, .otf, .otc

✅ Dùng: Flexbox
✅ Dùng: CSS variables (khai báo riêng từng property)
✅ Dùng: <video> + .webm cho âm thanh
✅ Dùng: vh units cho responsive
✅ Dùng: <canvas> 2D context (cho minimap)
✅ Responsive: ((px / 1080) * 100)vh
✅ ExecuteJS: tối đa 30 lần/giây
```

---

## 🔑 Key APIs Quick Reference

```lua
-- Lấy local player
local player = PlayerManager:GetLocalPlayer()

-- Lấy HP
if player and player.soldier then
    local hp = player.soldier.health         -- float
    local maxHp = player.soldier.maxHealth   -- float
end

-- Lấy ammo
local weapon = player.soldier.weaponsComponent.currentWeapon
local mag = weapon.primaryAmmo
local reserve = weapon.secondaryAmmo
local weaponName = weapon.name

-- Gửi data lên WebUI
WebUI:ExecuteJS('updateHealth(' .. hp .. ',' .. maxHp .. ')')

-- Hook ẩn kill feed gốc
Hooks:Install('UI:CreateKillMessage', 100, function(hookCtx) hookCtx:Return() end)
Hooks:Install('UI:CreateKilledOtherMessage', 100, function(hookCtx) hookCtx:Return() end)

-- Hook ẩn minimap gốc
Hooks:Install('UI:RenderMinimap', 100, function(hookCtx) hookCtx:Return() end)

-- NetEvents server → client
-- Server: NetEvents:Broadcast('CleanHUD:Scoreboard', json.encode(data))
-- Client: NetEvents:Subscribe('CleanHUD:Scoreboard', function(data) ... end)
```

---

## 📝 Session Log

| Ngày | Việc đã làm |
|------|-------------|
| 2026-05-27 | Khởi tạo project, brainstorm, feasibility check, tạo PLAN.md |
| 2026-05-27 | Preview kill feed (preview-killfeed.html) — confirm design |
| 2026-05-27 | Phase 0: mod.json, ext/client/__init__.lua, WebUI/index.html |
| 2026-05-27 | Phase 1: killfeed.lua, killfeed.css, killfeed.js — P1.1→P1.7 done |
| 2026-05-27 | Phase 0 hoàn thiện: download fonts TTF, vuicc.exe, build.bat, compile OK (591KB), research P0.5+P0.6 |
| 2026-05-27 | Thiết kế & chốt UI Scoreboard (preview v0.4) — Military Dark, glassmorphism, snap animation |
| 2026-05-28 | Phase 1 confirmed working. Phase 2: ammo-tracker.lua, ammo.js, ammo.css — P2.1→P2.7 done |

---

*Cập nhật file này mỗi khi bắt đầu làm việc. Tick vào checkbox khi hoàn thành task.*
