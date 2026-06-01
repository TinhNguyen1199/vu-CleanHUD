/* ════════════════════════════════════════════
   CleanHUD — Main Init
   NOTE: Script nằm cuối <body> nên DOM đã
   sẵn sàng — KHÔNG dùng DOMContentLoaded
════════════════════════════════════════════ */

Scale.apply();                 // đặt scale ban đầu (Lua sẽ gọi lại với chiều cao thật)
window.addEventListener('resize', function () { Scale.apply(); });

KillFeed.init();
Ammo.init();
Health.init();
Scoreboard.init();
