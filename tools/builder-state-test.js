const assert = require('node:assert/strict');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { spawnSync } = require('node:child_process');
const { test } = require('node:test');

const read = file => fs.readFileSync(path.join(__dirname, '..', 'qml', file), 'utf8');
test('layout write waits for a successful backup of the current layout', () => {
    const store = read('core/Store.qml');
    const migrate = store.match(/    function maybeMigrate\(\) \{[\s\S]*?^    \}/m)[0];
    const onBackupExit = store.match(/id: bak\s+stdout: [^\n]+\n\s+onExited: ([\s\S]*?^        \})/m)[1];
    const directory = fs.mkdtempSync(path.join(os.tmpdir(), 'wd-layout-'));
    try {
        const layout = path.join(directory, 'widgets.json');
        const original = '{"widgets":[]}\n';
        const replacement = '{"widgets":[{"id":"new"}]}\n';
        fs.writeFileSync(layout, original);
        const once = new Function('dir', 'layoutText', migrate + `
            var needsMigration = true, loaded = true, areaKnown = true, oldVersion = 2, bak = {};
            maybeMigrate();
            return bak.command;
        `);
        let saves = 0, reloads = 0, checkedText;
        const root = { needsMigration: true, layoutText: original, saveNow() { saves++; } };
        const lfile = { reload() { reloads++; } };
        const migrationCheck = {
            reload() { checkedText = fs.readFileSync(layout, 'utf8'); },
            text() { return checkedText; }
        };
        const onExit = new Function('root', 'lfile', 'migrationCheck', 'backupContents', 'code',
            `(${onBackupExit})(code, 0)`);
        const finish = result => onExit(root, lfile, migrationCheck, { text: result.stdout }, result.status);
        const [backupShell, ...failedArgs] = once(path.join(directory, 'missing'), original);
        const options = { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] };
        const failed = spawnSync(backupShell, failedArgs, options);
        assert.ifError(failed.error);
        assert.notEqual(failed.status, 0, 'backup failure must propagate from the process');
        finish(failed);
        assert.equal(saves, 0, 'a failed backup must never trigger the layout write');
        const [shell, ...args] = once(directory, original);
        const backUp = () => spawnSync(shell, args, options);
        const result = backUp();
        assert.equal(result.status, 0);
        const backup = fs.readdirSync(directory).find(name => name.startsWith('widgets.json.v2-backup-'));
        assert.equal(fs.readFileSync(path.join(directory, backup), 'utf8'), fs.readFileSync(layout, 'utf8'));
        fs.writeFileSync(layout, replacement);
        finish(result);
        assert.equal(saves, 0, 'a replacement after the copy blocks a stale write before the watcher sees it');
        assert.equal(reloads, 1, 'the replacement is reloaded');
        assert.equal(root.needsMigration, true);

        const newBackup = backUp();
        assert.equal(newBackup.status, 0);
        finish(newBackup);
        assert.equal(saves, 0, 'a replacement copied before the watcher sees it cannot be overwritten either');
        assert.equal(reloads, 2);

        root.layoutText = replacement;
        finish(newBackup);
        assert.equal(saves, 1, 'a backup matching both memory and disk permits the layout write');
    } finally {
        fs.rmSync(directory, { recursive: true, force: true });
    }

});

test('only the latest request for the pending module may consume its probe result', () => {
    const modules = read('builder/ModulesBox.qml');
    const functions = ['toggle', 'startProbe', 'probeFinished'].map(name =>
        modules.match(new RegExp(`    function ${name}\\([\\s\\S]*?^    \\}`, 'm'))[0]).join('\n');
    const writes = [];
    const barProbe = { running: false }, notificationProbe = { running: false };
    const mb = { pending: '', conflict: '', requestId: 0, handBack: false, store: { setConfig: (...args) => writes.push(args) } };
    const { toggle, probeFinished } = new Function('mb', 'barProbe', 'notificationProbe',
        `with (mb) { ${functions}; return { toggle, probeFinished }; }`)(mb, barProbe, notificationProbe);
    toggle('notifications', true);
    const first = notificationProbe.requestId;
    toggle('bar', true);
    toggle('notifications', true);
    assert.equal(notificationProbe.requestId, first, 'the running probe keeps its original request ID');
    probeFinished('bar', barProbe.requestId, 'waybar');
    assert.equal(mb.conflict, '', 'a bar conflict must not be shown for notifications');
    notificationProbe.running = false;
    probeFinished('notifications', first, '');
    assert.deepEqual(writes, [], 'the stale notification result cannot enable the module');
    assert.equal(notificationProbe.running, true, 'the pending request starts a fresh probe');
    assert.notEqual(notificationProbe.requestId, first);
    probeFinished('notifications', notificationProbe.requestId, '');
    assert.deepEqual(writes, [['modules.notifications', true]]);
    assert.equal(mb.pending, '');
});

test('a failed systemd query clears the checked status', () => {
    const widget = read('widgets/SysStatusWidget.qml');
    const onGot = widget.match(/onGot: (.*)/)[1];
    const w = { checked: false };
    const update = new Function('w', 'poll', 'text', `(${onGot})(text)`);
    const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'wd-sysstatus-'));
    try {
        fs.writeFileSync(path.join(dir, 'systemctl'),
            '#!/bin/sh\ncase "$1" in --user) exit "$USER_STATUS";; *) echo failed.service;; esac\n',
            { mode: 0o755 });
        const helper = path.join(__dirname, '..', 'qml', 'widgets', 'sysmon', 'sysstatus.sh');
        for (const status of [0, 1, 124]) {
            const result = spawnSync('bash', [helper], {
                encoding: 'utf8',
                stdio: ['ignore', 'pipe', 'pipe'],
                env: { HOME: dir, LC_ALL: 'C', PATH: dir + ':/usr/bin:/bin', USER_STATUS: String(status) }
            });
            assert.ifError(result.error);
            assert.equal(result.status, 0, result.stderr);
            assert.equal(JSON.parse(result.stdout).ok, status === 0);
            update(w, { stamp: 1 }, result.stdout);
            assert.equal(w.checked, status === 0);
        }
    } finally {
        fs.rmSync(dir, { recursive: true, force: true });
    }
});

test('a failed layout backup is retried', () => {
    const store = read('core/Store.qml');
    assert.match(store, /id: backupRetry;[^\n]*running: root\.needsMigration && root\.loaded && !bak\.running;[^\n]*root\.maybeMigrate\(\)/);
});

// "Widget scale" and "Thickness" resize the box (Store.followBoxes, Registry.boxFactor)
test('the box follows the scale and the thickness', () => {
    const lib = (file, names, scope = {}) => new Function(...Object.keys(scope), read(file).replace(/^\.(pragma|import).*$/gm, '') + `; return { ${names} };`)(...Object.values(scope));
    const R = lib('widgets/Registry.js', 'TYPES, boxFactor'), SE = lib('core/SnapEngine.js', 'fit');
    const follow = read('core/Store.qml').match(/    function followBoxes\(fromFile\) \{[\s\S]*?^    \}/m)[0];
    const area = { x: 0, y: 40, w: 2560, h: 1500 };
    const run = (c, memo = {}, fromFile = false) => {
        new Function('data', 'typeInfo', 'propsOf', 'styleOf', 'R', 'SE', 'areaOfKey', 'homeKey', 'boxMemo', 'fromFile', follow + '; followBoxes(fromFile);')(
            { widgets: [c] }, t => R.TYPES[t], () => c.props, () => c.style, R, SE, () => area, () => 'm', memo, fromFile);
        return [c.x, c.y, c.w, c.h];
    };
    const clock = (design, props = {}, style = {}) => ({ id: 'a', type: 'clock', x: 801, y: 503, w: 423, h: 241, props: { design, ...props }, style });

    const c = clock('material'), memo = {};
    for (const t of [1, 2, 3, 4, 5]) { c.props.thickness = t; run(c, memo); }
    assert.deepEqual([c.w, c.h, c.grown], [740, 422, 1.75]);
    assert.ok(Math.abs(c.x + c.w / 2 - 1012.5) <= 1 && Math.abs(c.y + c.h / 2 - 623.5) <= 1, 'it grows from the middle');
    assert.deepEqual(run(JSON.parse(JSON.stringify(c)), {}, true), [c.x, c.y, c.w, c.h], 'a saved widget does not grow again');
    for (let s = 1; s <= 3; s += 0.05) { c.style.ui_scale = s; run(c, memo); }
    assert.ok(c.x >= area.x && c.y >= area.y && c.x + c.w <= area.x + area.w && c.y + c.h <= area.y + area.h, 'it stays inside the usable area');
    c.style.ui_scale = 1; c.props.thickness = 0;
    assert.deepEqual(run(c, memo), [801, 503, 423, 241], 'back to the start without drift');
    assert.equal('grown' in c, false);

    assert.deepEqual(run(clock('ring', { thickness: 5 })), [801, 503, 423, 241], 'the ring keeps its box');
    const music = design => ({ id: 'a', type: 'music', x: 800, y: 500, w: 200, h: 300, props: { design }, style: { ui_scale: 2 } });
    assert.deepEqual(run(music('poster')), [700, 350, 400, 600], 'a design that fills its box: the scale resizes the box');
    assert.deepEqual(run(music('normal')), [800, 500, 200, 300], 'the others lay out their content in the same box');
    assert.deepEqual(run(clock('material', {}, { ui_scale: 0.5 }), {}, true), [801, 503, 423, 241], 'an older file: the scale is already part of the size');
    assert.deepEqual(run(clock('material', { thickness: 5 }), {}, true).slice(2), [740, 422], 'an older file: the thickness is not');
});
