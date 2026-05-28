/* ════════════════════════════════════════════
   CleanHUD — Ammo Counter Module
   Gọi từ Lua: Ammo.update({...})
════════════════════════════════════════════ */

var Ammo = (function () {

    var elContainer = null;
    var elWeapon    = null;
    var elCurrent   = null;
    var elReserve   = null;
    var elBar       = null;
    var elReload    = null;

    // Track max observed ammo per weapon to compute fill %
    var maxMags = {};

    /* ── Init ──────────────────────────────── */
    function init() {
        elContainer = document.getElementById('ammo');
        elWeapon    = document.getElementById('ammo-weapon');
        elCurrent   = document.getElementById('ammo-current');
        elReserve   = document.getElementById('ammo-reserve');
        elBar       = document.getElementById('ammo-bar');
        elReload    = document.getElementById('ammo-reload');
        console.log('[CleanHUD] Ammo.init — container: ' + (elContainer ? 'OK' : 'NULL'));
    }

    /* ── Update (called from Lua) ───────────── */
    function update(data) {
        try {
        if (!data.visible) {
            elContainer.className = '';
            return;
        }

        // Track max magazine size per weapon
        var wKey = data.weapon || '__none';
        if (data.current > 0) {
            if (!maxMags[wKey] || data.current > maxMags[wKey]) {
                maxMags[wKey] = data.current;
            }
        }
        var maxMag = maxMags[wKey] || data.current || 1;
        var pct    = data.current / maxMag;

        // Weapon name
        elWeapon.innerHTML = esc(cleanName(data.weapon));

        // Numbers
        elCurrent.innerHTML = String(data.current);
        elReserve.innerHTML = String(data.reserve);

        // Bar fill %
        var fillW = Math.floor(Math.max(0, Math.min(1, pct)) * 100);
        elBar.style.width = fillW + '%';

        // Bar color class
        var barCls = 'ammo-bar-fill';
        if (pct <= 0.20)      barCls += ' bar-crit';
        else if (pct <= 0.50) barCls += ' bar-low';
        elBar.className = barCls;

        // Container class (visible / reloading / crit)
        var cls = 'visible';
        if (data.reloading)   cls += ' reloading';
        if (pct <= 0.20)      cls += ' crit';
        elContainer.className = cls;

        } catch (e) { console.error('[CleanHUD] Ammo.update ERROR: ' + e); }
    }

    /* ── Strip path prefix, "U_" prefix ─────── */
    function cleanName(name) {
        if (!name) return '--';
        var parts = name.split('/');
        var n = parts[parts.length - 1];
        n = n.replace(/^U_/i, '');
        return n.toUpperCase();
    }

    /* ── HTML escape ────────────────────────── */
    function esc(str) {
        if (!str) return '';
        return String(str)
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;');
    }

    /* ── Public API ─────────────────────────── */
    return { init: init, update: update };

})();
