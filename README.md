# CleanHUD

Clean, minimal HUD replacement for Battlefield 3 / Venice Unleashed.

## Features

- **Kill Feed** — Replaces the default BF3 kill feed with a clean, minimal design. Gold highlight for your kills, red for deaths, headshot and teamkill badges.
- *(More components coming soon: ammo counter, health bar, scoreboard, minimap...)*

## Installation

1. Place the `newUI/` folder into `%userprofile%/Documents/Battlefield 3/Server/Admin/Mods/`
2. Restart your server or use `modmanager.load CleanHUD`

## Build WebUI

Edit files in `WebUI/`, then run from the mod root:

```
vuicc.exe "WebUI" "ui.vuic"
```

## Structure

```
newUI/
├── mod.json                     -- Mod metadata
├── ext/
│   ├── client/__init__.lua      -- Client entry, WebUI init/shutdown
│   ├── client/killfeed.lua      -- Kill feed: hook UI + NetEvents handler
│   ├── server/__init__.lua      -- Server events, weapon/vehicle lookup, broadcast
│   └── shared/config.lua        -- Shared settings (duration, max entries)
├── WebUI/
│   ├── index.html
│   ├── css/
│   │   ├── base.css             -- Reset, fonts
│   │   └── killfeed.css         -- Kill feed component styles
│   ├── js/
│   │   ├── killfeed.js          -- KillFeed.push(), DOM rendering, animations
│   │   └── main.js              -- Init
│   └── assets/fonts/            -- Rajdhani, ShareTechMono TTF
├── ui.vuic                      -- Compiled WebUI bundle
├── preview-killfeed.html        -- Standalone preview (open in browser)
├── build.bat                    -- Build script (Windows)
└── vuicc.exe                    -- VUI compiler
```

## Color Reference

| Element | Color |
|---------|-------|
| Name / Victim | `#ffffff` |
| Weapon | `#ffffff` |
| My Kill (accent, name, weapon) | `#ffd84a` |
| Me Dead (accent, name) | `#e85040` / `#ff8070` |
| Teamkill (accent, name) | `#e8a040` |
| Headshot badge | White on red `rgba(232,80,64,0.65)` |
| Entry background | `rgba(0,0,0,0.92)` |

## Technical Notes

- Weapon names are resolved server-side via `weaponTable`/`vehicleTable` and broadcast to all clients through `NetEvents:Broadcast('Killfeed', ...)`.
- Default kill feed is suppressed via hooks on `UI:CreateKillMessage`, `UI:CreateKilledOtherMessage`, and `UI:CreatedSelfKilledMessage`.
- The mod runs on both server and client. The server handles name resolution; the client handles rendering.
- WebUI uses Gameface constraints: Flexbox layout, no CSS Grid, no `display:inline-block`.
