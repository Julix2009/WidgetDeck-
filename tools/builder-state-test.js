const assert = require('node:assert/strict');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { spawnSync } = require('node:child_process');
const { test } = require('node:test');

const read = file => fs.readFileSync(path.join(__dirname, '..', 'qml', file), 'utf8');
test('layout write waits for a successful backup', () => {
    const store = read('core/Store.qml');
    const migrate = store.match(/    function maybeMigrate\(\) \{[\s\S]*?^    \}/m)[0];
    const onBackupExit = store.match(/id: bak\s+onExited: ([\s\S]*?^        \})/m)?.[1]
        || store.match(/id: bak; onExited: (.*) \}/)[1];
    const directory = fs.mkdtempSync(path.join(os.tmpdir(), 'wd-layout-'));
    try {
        const layout = path.join(directory, 'widgets.json');
        fs.writeFileSync(layout, '{"widgets":[]}');
        const once = new Function('dir', migrate + `
            var needsMigration = true, loaded = true, areaKnown = true, oldVersion = 2, bak = {};
            maybeMigrate();
            return bak.command;
        `);
        let saves = 0;
        const root = { saveNow() { saves++; } };
        const finish = new Function('root', 'code', 'status', onBackupExit.startsWith('(')
            ? `(${onBackupExit})(code, status)` : onBackupExit);
        const [backupShell, ...failedArgs] = once(path.join(directory, 'missing'));
        const failed = spawnSync(backupShell, failedArgs);
        assert.ifError(failed.error);
        assert.notEqual(failed.status, 0, 'backup failure must propagate from the process');
        finish(root, failed.status, 0);
        assert.equal(saves, 0, 'a failed backup must never trigger the layout write');
        const [shell, ...args] = once(directory);
        assert.equal(spawnSync(shell, args).status, 0);
        const backup = fs.readdirSync(directory).find(name => name.startsWith('widgets.json.v2-backup-'));
        assert.equal(fs.readFileSync(path.join(directory, backup), 'utf8'), fs.readFileSync(layout, 'utf8'));
        finish(root, 0, 0);
        assert.equal(saves, 1, 'a successful backup permits the layout write');
    } finally {
        fs.rmSync(directory, { recursive: true, force: true });
    }

});

test('only the pending module may consume its probe result', () => {
    const modules = read('builder/ModulesBox.qml');
    const result = modules.match(/    function probeFinished\(name, text\) \{([\s\S]*?)^    \}/m);
    const handle = new Function('mb', 'name', 'text', result
        ? 'with (mb) {' + result[1] + '}'
        : modules.match(/onStreamFinished: \{([\s\S]*?)^            \}/m)[1]);
    const writes = [];
    const mb = { pending: 'notifications', conflict: '', store: { setConfig: (...args) => writes.push(args) } };
    handle(mb, 'bar', '');
    assert.deepEqual(writes, [], 'a bar result must not enable notifications');
    handle(mb, 'bar', 'waybar');
    assert.equal(mb.conflict, '', 'a bar conflict must not be shown for notifications');
    handle(mb, 'notifications', '');
    assert.deepEqual(writes, [['modules.notifications', true]]);
    assert.equal(mb.pending, '');
});

test('a failed layout backup is retried', () => {
    const store = read('core/Store.qml');
    assert.match(store, /id: backupRetry;[^\n]*running: root\.needsMigration && root\.loaded && !bak\.running;[^\n]*root\.maybeMigrate\(\)/);
});
