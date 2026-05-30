/* ════════════════════════════════════════════
   CleanHUD — Health Module
   Gọi từ Lua: Health.update({visible, current, max})
   - #dmg-vignette : viền đỏ, opacity scale theo damage (steady)
   - #dmg-pulse    : lớp đỏ pulse khi HP nguy kịch (tách riêng để
                     không xung đột inline-opacity với animation)
   - #health       : số HP góc dưới trái, chỉ hiện khi < 100%
════════════════════════════════════════════ */

var Health = (function () {

    var elContainer = null;
    var elValue     = null;
    var elVignette  = null;
    var elPulse     = null;

    var LOW = 0.30;   // ngưỡng "nguy kịch"

    /* ── Init ──────────────────────────────── */
    function init() {
        elContainer = document.getElementById('health');
        elValue     = document.getElementById('health-value');
        elVignette  = document.getElementById('dmg-vignette');
        elPulse     = document.getElementById('dmg-pulse');
        console.log('[CleanHUD] Health.init — container: ' + (elContainer ? 'OK' : 'NULL'));
    }

    /* ── Update (called from Lua) ───────────── */
    function update(data) {
        try {
        if (!data.visible) {
            elContainer.className = '';
            elVignette.style.opacity = '0';
            elPulse.className = '';
            return;
        }

        var max = data.max > 0 ? data.max : 100;
        var pct = Math.max(0, Math.min(1, data.current / max));

        // Số HP — chỉ hiện khi bị thương
        elValue.innerHTML = String(data.current);
        var cls = (pct < 1) ? 'visible' : '';
        if (pct <= LOW) cls += ' low';
        elContainer.className = cls;

        // Vignette: opacity scale theo lượng damage (eased), max ~0.9
        var dmg = 1 - pct;
        var op  = Math.pow(dmg, 1.5) * 0.9;
        elVignette.style.opacity = String(op);

        // Pulse khi nguy kịch (còn sống). pct == 0 (đang chết) thì tắt.
        elPulse.className = (pct <= LOW && pct > 0) ? 'on' : '';

        } catch (e) { console.error('[CleanHUD] Health.update ERROR: ' + e); }
    }

    /* ── Public API ─────────────────────────── */
    return { init: init, update: update };

})();
