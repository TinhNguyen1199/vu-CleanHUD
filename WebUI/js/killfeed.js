/* ════════════════════════════════════════════
   CleanHUD — Kill Feed Module
   Gọi từ Lua: KillFeed.push({...})
════════════════════════════════════════════ */

var KillFeed = (function () {

    var container   = null;
    var EXPIRE_MS   = 5000;
    var FADEOUT_MS  = 300;
    var MAX_ENTRIES = 6;

    // Dùng object để lưu timers — KHÔNG gán lên DOM element
    var timers = {};
    var nextId = 0;

    /* ── Init ──────────────────────────────── */
    function init() {
        container = document.getElementById('killfeed');
        console.log('[CleanHUD] KillFeed.init — container: ' + (container ? 'OK' : 'NULL'));
    }

    /* ── Push entry mới (gọi từ Lua) ────────── */
    function push(data) {
        try {
        if (!container) {
            console.log('[CleanHUD] push() called but container is null!');
            return;
        }

        // Trim nếu quá max
        while (container.children.length >= MAX_ENTRIES) {
            removeOldest();
        }

        var entry = buildEntry(data);

        // Gán ID để track timer
        var id = nextId++;
        entry.setAttribute('data-kf-id', String(id));

        // Prepend — newest ở trên cùng
        if (container.firstChild) {
            container.insertBefore(entry, container.firstChild);
        } else {
            container.appendChild(entry);
        }

        // Auto-expire
        timers[id] = setTimeout(function () {
            fadeRemove(entry, id);
        }, EXPIRE_MS);

        console.log('[CleanHUD] push OK — id=' + id + ' killer=' + data.killerName);
        } catch(e) { console.error('[CleanHUD] push ERROR: ' + e); }
    }

    /* ── Xóa entry cũ nhất ─────────────────── */
    function removeOldest() {
        var last = container.lastElementChild;
        if (!last) return;
        var id = parseInt(last.getAttribute('data-kf-id'), 10);
        if (timers[id]) {
            clearTimeout(timers[id]);
            delete timers[id];
        }
        container.removeChild(last);
    }

    /* ── Build DOM entry ────────────────────── */
    function buildEntry(data) {
        var el = document.createElement('div');

        // CSS class theo state
        var cls = 'kf-entry';
        if (data.isMeKill)   cls += ' me-kill';
        if (data.isMeDead)   cls += ' me-dead';
        if (data.headshot)   cls += ' headshot';
        if (data.isTeamkill) cls += ' teamkill';
        if (data.isSuicide)  cls += ' suicide';
        el.className = cls;

        var killerDisplay = data.isMeKill ? '* ' + data.killerName : data.killerName;

        var html = '<div class="kf-accent"></div>'
                 + '<div class="kf-inner">';

        if (data.isSuicide) {
            html += '<span class="kf-suicide-icon">x</span>'
                  + '<span class="kf-killer">' + esc(killerDisplay) + '</span>';
        } else {
            html += '<span class="kf-killer">' + esc(killerDisplay) + '</span>'
                  + '<div class="kf-weapon-wrap">'
                  +   '<span class="kf-sep"> &gt; </span>'
                  +   '<span class="kf-weapon">' + esc(data.weapon) + '</span>'
                  +   '<span class="kf-sep"> &gt; </span>'
                  + '</div>'
                  + '<div class="kf-victim-wrap">'
                  +   '<span class="kf-victim">' + esc(data.victimName) + '</span>';

            if (data.headshot) {
                html += '<span class="kf-hs">HS</span>';
            }
            if (data.isTeamkill) {
                html += '<span class="kf-tk">TK</span>';
            }

            html += '</div>';
        }

        html += '</div>';
        el.innerHTML = html;
        return el;
    }

    /* ── Fade + remove ──────────────────────── */
    function fadeRemove(el, id) {
        if (!el || !el.parentNode) return;
        if (timers[id]) {
            clearTimeout(timers[id]);
            delete timers[id];
        }

        // Thêm class fadeout để trigger CSS transition
        el.className = el.className + ' kf-fadeout';

        setTimeout(function () {
            if (el.parentNode) {
                el.parentNode.removeChild(el);
            }
        }, FADEOUT_MS);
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
    return {
        init: init,
        push: push
    };

})();
