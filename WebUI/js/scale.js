/* ════════════════════════════════════════════
   CleanHUD — Responsive Scale
   VU: game UI phải SCALE theo chiều cao màn hình (mốc thiết kế 1080p),
   không co giãn kiểu web. Doc khuyến nghị vh, NHƯNG Gameface bản này vh=0
   (note trong các file css) → ta đặt root font-size bằng JS, CSS dùng rem.

   Quy ước: rem = px / 100  (vì baseline root font-size = 100px @1080p).
   root font-size thực = (screenHeight / 1080) * 100 px.
     • 1080p → 100px  → 1rem = 100px → khớp y thiết kế px gốc.
     • 1440p → 133.3px → mọi thứ to đều 1.333×.
     •  720p →  66.6px → nhỏ đều 0.666×.

   Nguồn chiều cao tin cậy nhất: Lua gọi Scale.apply(WebUI:GetScreenHeight()).
   Fallback: window.innerHeight, cuối cùng 1080.
════════════════════════════════════════════ */
var Scale = (function () {
    var BASE_H = 1080;

    function apply(h) {
        var hh = (typeof h === 'number' && h > 0)
            ? h
            : ((window.innerHeight && window.innerHeight > 0) ? window.innerHeight : BASE_H);
        document.documentElement.style.fontSize = (hh / BASE_H * 100) + 'px';
    }

    return { apply: apply };
})();
