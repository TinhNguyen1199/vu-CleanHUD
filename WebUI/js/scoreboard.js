/* ════════════════════════════════════════════
   CleanHUD — Scoreboard Module
   Lua → Scoreboard.update(data) / .show() / .hide()
   data = { players:[{name,team,score,kills,deaths,ping,alive,sl,me}],
            t1,t2, round,roundCount, count, map, mode }
   team: 1 = US (trái), 2 = RU (phải)

   Render DOM CHỈ khi đang ẩn (hoặc lúc show) → stagger không nháy lại mỗi
   lần server tick 2s khi đang giữ Tab.
════════════════════════════════════════════ */

var Scoreboard = (function () {

    var elWrap, elMap, elMode, elRound,
        elT1, elT2, elFillUs, elFillRu, elPctUs, elPctRu,
        elListUs, elListRu, elCount;

    var lastData = null;

    /* Tên map đẹp theo internal name */
    var MAPS = {
        MP_Subway:'Operation Métro', MP_001:'Grand Bazaar', MP_003:'Tehran Highway',
        MP_007:'Caspian Border', MP_011:'Seine Crossing', MP_012:'Operation Firestorm',
        MP_013:'Damavand Peak', MP_017:'Noshahr Canals', MP_018:'Kharg Island'
    };

    function init() {
        elWrap   = document.getElementById('sb-wrap');
        elMap    = document.getElementById('sb-map');
        elMode   = document.getElementById('sb-mode');
        elRound  = document.getElementById('sb-round');
        elT1     = document.getElementById('sb-t1');
        elT2     = document.getElementById('sb-t2');
        elFillUs = document.getElementById('sb-fill-us');
        elFillRu = document.getElementById('sb-fill-ru');
        elPctUs  = document.getElementById('sb-pct-us');
        elPctRu  = document.getElementById('sb-pct-ru');
        elListUs = document.getElementById('sb-list-us');
        elListRu = document.getElementById('sb-list-ru');
        elCount  = document.getElementById('sb-count');
        console.log('[CleanHUD] Scoreboard.init — wrap: ' + (elWrap ? 'OK' : 'NULL'));
    }

    function isVisible() {
        return elWrap && elWrap.className.indexOf('visible') >= 0;
    }

    function show() {
        if (!elWrap || isVisible()) return;   // idempotent: đã mở thì KHÔNG render lại
        if (lastData) render(lastData);        // render mới nhất ngay trước khi mở
        elWrap.className = 'visible';
    }
    function hide() {
        if (!elWrap || !isVisible()) return;   // idempotent: đã ẩn thì thôi
        elWrap.className = '';
    }

    /* ── helpers ─────────────────────────────── */
    function esc(s) {
        if (s == null) return '';
        return String(s)
            .replace(/&/g, '&amp;').replace(/</g, '&lt;')
            .replace(/>/g, '&gt;').replace(/"/g, '&quot;');
    }
    function pingCls(p) { return p <= 60 ? 'g' : (p <= 120 ? 'm' : 'b'); }
    function kd(k, d) {
        var v = (d > 0) ? (k / d) : k;
        return v.toFixed(2);
    }
    function cleanMap(raw) {
        if (!raw) return '--';
        var parts = String(raw).split('/');
        var key = parts[parts.length - 1];
        return MAPS[key] || key;
    }
    function cleanMode(raw) {
        if (!raw) return '';
        var parts = String(raw).split('/');
        return parts[parts.length - 1].replace(/[0-9]+$/, '');
    }

    function rowHtml(p, rank) {
        var cls = 'pr';
        if (rank === 1) cls += ' rank-1';
        else if (rank === 2) cls += ' rank-2';
        else if (rank === 3) cls += ' rank-3';
        if (p.me) cls += ' me';
        if (!p.alive) cls += ' dead';

        var name = (p.me ? '► ' : '') + esc(p.name);

        return '<div class="' + cls + '">'
            + '<div class="c c-rank">' + rank + '</div>'
            + '<div class="c c-name">' + name + '</div>'
            + '<div class="c c-score">' + (p.score || 0) + '</div>'
            + '<div class="c c-k">' + (p.kills || 0) + '</div>'
            + '<div class="c c-d">' + (p.deaths || 0) + '</div>'
            + '<div class="c c-kd">' + kd(p.kills || 0, p.deaths || 0) + '</div>'
            + '<div class="c c-ping"><span class="ping ' + pingCls(p.ping || 0) + '">' + (p.ping || 0) + '</span></div>'
            + '</div>';
    }

    function renderList(el, players) {
        players.sort(function (a, b) { return (b.score || 0) - (a.score || 0); });
        var html = '';
        for (var i = 0; i < players.length; i++) {
            html += rowHtml(players[i], i + 1);
        }
        el.innerHTML = html;
    }

    /* ── render toàn bộ scoreboard ───────────── */
    function render(data) {
        // Header
        elMap.innerHTML   = esc(cleanMap(data.map));
        elMode.innerHTML  = esc(cleanMode(data.mode));
        elRound.innerHTML = 'Round ' + (data.round || 1) + ' / ' + (data.roundCount || 1);

        // Tách team
        var us = [], ru = [];
        var list = data.players || [];
        for (var i = 0; i < list.length; i++) {
            (list[i].team === 2 ? ru : us).push(list[i]);
        }
        renderList(elListUs, us);
        renderList(elListRu, ru);

        // Tickets
        var t1 = data.t1 || 0, t2 = data.t2 || 0, sum = t1 + t2;
        elT1.innerHTML = String(t1);
        elT2.innerHTML = String(t2);
        var pu = sum > 0 ? Math.round(t1 / sum * 100) : 50;
        var pr = 100 - pu;
        elFillUs.style.width = pu + '%';
        elFillRu.style.width = pr + '%';
        elPctUs.innerHTML = pu + '%';
        elPctRu.innerHTML = pr + '%';

        // Footer
        elCount.innerHTML = String(data.count || list.length);
    }

    /* ── update (called from Lua) ────────────── */
    function update(data) {
        try {
            lastData = data;
            // Chỉ render khi đang ẩn → tránh re-stagger khi đang xem
            if (elWrap && !isVisible()) render(data);
        } catch (e) { console.error('[CleanHUD] Scoreboard.update ERROR: ' + e); }
    }

    return { init: init, update: update, show: show, hide: hide };

})();
