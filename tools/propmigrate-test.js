// Renamed widget settings (qml/core/PropMigrate.js), conditional options and glass-free designs: node tools/propmigrate-test.js
const fs = require('fs'), path = require('path');
const load = (f, names) => new Function(fs.readFileSync(path.join(__dirname, '..', 'qml', f), 'utf8').replace('.pragma library', '') + '; return {' + names + '};')();
const PM = load('core/PropMigrate.js', 'RULES,rename,migrateProps,migrateWidgets'), R = load('widgets/Registry.js', 'TYPES,whenOk,groupOf,resolveProps');
const D = load('core/Defaults.js', 'isFreeForm,plainDesign,boxKey,hasBox,designKey');
let fail = 0; const ok = (n, c, v) => { if (!c) { fail++; console.log('FAIL', n, JSON.stringify(v)); } else console.log('ok  ', n); };
const same = (a, b) => JSON.stringify(a, Object.keys(a).sort()) === JSON.stringify(b, Object.keys(b).sort());

// ---- a layout with old names
const old = [
    { type: 'clock', props: { clock_style: 'flower', clock_glass: true, time_format: '%H:%M', date_format: '%d.%m.', petals: 7 } },
    { type: 'music', props: { skin: 'poster', skin_glass: false, player: 'spotify' } },
    { type: 'sysmon', props: { mode: 'bars', interval: 500 } },
    { type: 'lyrics', props: { text_size: 1.1, align: 'left' } },
    { type: 'f1', props: { design: 'track', time_format: '12h' } },
    { type: 'schoolprogress', props: { mode: 'day' } },
    { type: 'my-plugin', props: { skin: 'x', mode: 'y', interval: 5 } },
    { type: 'constructor', props: { mode: 'y' } },
    { type: 'todo' }
];
const l = JSON.parse(JSON.stringify(old)), n = PM.migrateWidgets(l);
ok('the number of changed settings', n === 11, n);
ok('clock', same(l[0].props, { design: 'flower', design_glass: true, time_pattern: '%H:%M', date_pattern: '%d.%m.', petals: 7 }), l[0].props);
ok('music', same(l[1].props, { design: 'poster', design_glass: false, player: 'spotify' }), l[1].props);
ok('milliseconds become seconds', same(l[2].props, { design: 'bars', poll_s: 0.5 }), l[2].props);
ok('a changed value under the same name', same(l[3].props, { text_scale: 1.1, align: 'start' }), l[3].props);
ok('F1: design and time_format are the present names already', same(l[4].props, old[4].props), l[4].props);
ok('progress', same(l[5].props, { period: 'day' }), l[5].props);
ok('plugins and unknown types are not touched', same(l[6].props, old[6].props) && same(l[7].props, old[7].props), [l[6], l[7]]);
ok('a second run changes nothing', PM.migrateWidgets(l) === 0, l);
const both = { skin: 'disc', design: 'pill' }; PM.migrateProps('music', both);
ok('a value under the new name wins', same(both, { design: 'pill' }), both);
const broken = { interval: 'abc' }; PM.migrateProps('sysmon', broken);
ok('a broken number becomes the default', broken.poll_s === 1, broken);

// ---- single settings from outside (IPC)
ok('rename one setting', same(PM.rename('music', 'skin', 'disc'), { key: 'design', value: 'disc' }) && same(PM.rename('sysmon', 'interval', 2000), { key: 'poll_s', value: 2 }), 0);
ok('a present name stays', same(PM.rename('clock', 'design', 'flower'), { key: 'design', value: 'flower' }) && same(PM.rename('nope', 'mode', 1), { key: 'mode', value: 1 }), 0);

// ---- options that depend on another one
const w = (when, v) => R.whenOk(when, () => v);
ok('when: none', w(undefined, 'x'), 0);
ok('when: is', w({ key: 'a', is: 'x' }, 'x') && !w({ key: 'a', is: 'x' }, 'y'), 0);
ok('when: in', w({ key: 'a', in: ['x', 'y'] }, 'y') && !w({ key: 'a', in: ['x', 'y'] }, 'z'), 0);
ok('when: not', w({ key: 'a', not: 'x' }, 'y') && !w({ key: 'a', not: ['x', 'y'] }, 'y'), 0);
ok('when: a list = all have to fit', w([{ key: 'a', is: 'x' }, { key: 'b', not: 'y' }], 'x') && !w([{ key: 'a', is: 'x' }, { key: 'b', not: 'x' }], 'x'), 0);
ok('when: a list that is no real array (QML sequence)', !w({ length: 2, 0: { key: 'a', is: 'x' }, 1: { key: 'b', is: 'y' } }, 'x'), 0);
ok('group: own, default, test switches', R.groupOf({ key: 'a', group: 'look' }) === 'look' && R.groupOf({ key: 'a' }) === 'content' && R.groupOf({ key: 'debug_a' }) === 'test' && R.groupOf({ key: 'a', group: 'nope' }) === 'content', 0);
ok('when: switches compare as text', w({ key: 'a', is: 'true' }, true) && !w({ key: 'a', is: 'true' }, false), 0);

// ---- designs without a glass card
const T = R.TYPES, p = (t, o) => R.resolveProps(t, o);
ok('clock: free and card styles', D.isFreeForm(T.clock, p('clock', { design: 'flower' })) && !D.isFreeForm(T.clock, p('clock', { design: 'chip' })) && !D.isFreeForm(T.clock, p('clock', {})), 0);
ok('music: the capsule and the turntable keep their card', !D.isFreeForm(T.music, p('music', { design: 'pill' })) && !D.isFreeForm(T.music, p('music', { design: 'turntable' })) && D.isFreeForm(T.music, p('music', { design: 'disc' })), 0);
ok('glass behind the design', !D.isFreeForm(T.f1, p('f1', { design: 'lights', design_glass: true })) && D.isFreeForm(T.f1, p('f1', { design: 'lights' })), 0);
ok('text only works for every widget, plugins and unknown types included', D.isFreeForm(T.todo, { no_glass: true }) && D.isFreeForm(null, { no_glass: true }) && !D.isFreeForm(null, {}), 0);
ok('the setting behind the box switch', D.boxKey(T.music, { design: 'disc' }) === 'design_glass' && D.boxKey(T.music, { design: 'normal' }) === 'no_glass' && D.boxKey(T.disks, { design: 'rings' }) === 'no_glass', 0);
ok('a plugin can have free designs, too', D.isFreeForm({ props: [{ key: 'look', design: true }], freeForms: ['a'] }, { look: 'a' }), 0);
process.exit(fail ? 1 : 0);
