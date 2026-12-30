// Checks the widget registry against the widget files, the renamed settings and the documentation: node tools/check-widgets.js [--table]
// --table also prints an overview (Markdown) of what every widget has.
const fs = require('fs'), path = require('path');
const root = path.join(__dirname, '..'), W = path.join(root, 'qml', 'widgets');
const load = (f, names) => new Function(fs.readFileSync(path.join(root, 'qml', f), 'utf8').replace('.pragma library', '') + '; return {' + names + '};')();
const R = load('widgets/Registry.js', 'TYPES,GROUPS,propDefaults,resolveProps,whenOk'), D = load('core/Defaults.js', 'designKey,isFreeForm,plainDesign,boxKey,hasBox');
const PM = load('core/PropMigrate.js', 'RULES'), ICONS = load('core/Icons.js', 'PATHS').PATHS;
const KINDS = ['text', 'bool', 'int', 'range', 'choice', 'color', 'font'];
// read by a widget on purpose without being a setting (demo data of the library previews, the list of the quick apps editor)
const UNLISTED = { github: ['user'], todo: ['demo'], quickapps: ['demo', 'apps'], lyrics: ['demo'] };

const issues = [], bad = (type, text) => issues.push(type + ': ' + text);
const strip = t => t.split('\n').map(l => l.replace(/(^|[^:"'])\/\/.*$/, '$1')).join('\n');            // rough: without // comments
function sources(type, file) {
    const out = [path.join(W, file)];
    (function walk(d) {
        if (!fs.existsSync(d)) return;
        for (const f of fs.readdirSync(d)) { const p = path.join(d, f); if (fs.statSync(p).isDirectory()) walk(p); else if (/\.(qml|js)$/.test(f)) out.push(p); }
    })(path.join(W, type));
    return out;
}
const rows = [];
for (const [type, t] of Object.entries(R.TYPES)) {
    const P = t.props || [], keys = P.map(p => p.key), dk = D.designKey(t), design = P.find(p => p.key === dk);
    if (!t.file || !fs.existsSync(path.join(W, t.file))) { bad(type, 'the file ' + t.file + ' is missing'); continue; }
    if (!t.label || !t.desc) bad(type, 'label or desc is missing');
    if (!ICONS[t.icon]) bad(type, 'unknown icon "' + t.icon + '"');
    if (!Array.isArray(t.size) || t.size.length !== 2) bad(type, 'size must be [w, h]');
    for (const k of keys) if (keys.indexOf(k) !== keys.lastIndexOf(k)) bad(type, 'the setting ' + k + ' is there twice');
    if (P.filter(p => p.design === true).length > 1) bad(type, 'more than one setting with design: true');
    const values = design ? design.options.map(o => o[0]) : [];
    for (const v of t.freeForms || []) if (!values.includes(v)) bad(type, 'freeForms: "' + v + '" is no design');
    for (const f of ['fits', 'grows']) if (t[f] && t[f] !== true) { const o = P.find(p => p.key === t[f].key); for (const v of [].concat(t[f].is ?? t[f].in ?? t[f].not ?? [])) if (!o || !o.options.some(x => x[0] === v)) bad(type, f + ': "' + v + '" is no design'); }
    for (const v of Object.keys(t.designSizes || {})) if (!values.includes(v)) bad(type, 'designSizes: "' + v + '" is no design');
    for (const [n, s] of [['sizes', t.sizes]].concat(Object.entries(t.designSizes || {}))) if (s && !(Array.isArray(s.small) && Array.isArray(s.large))) bad(type, n + ' needs small and large');
    if ((t.freeForms || []).length && !keys.includes('design_glass')) bad(type, 'freeForms without the setting design_glass');

    const files = sources(type, t.file), all = files.map(f => strip(fs.readFileSync(f, 'utf8'))).join('\n');
    for (const p of P) {
        const n = 'setting ' + p.key + ': ', number = p.kind === 'int' || p.kind === 'range';
        if (!KINDS.includes(p.kind)) bad(type, n + 'unknown kind "' + p.kind + '"');
        if (!p.label) bad(type, n + 'no label');
        if (number && (p.min === undefined || p.max === undefined || p.step === undefined)) bad(type, n + 'min, max or step is missing');
        if (number && (p.def < p.min || p.def > p.max)) bad(type, n + 'the default is out of range');
        if (p.kind === 'choice' && !(p.options || []).some(o => o[0] === p.def)) bad(type, n + 'the default is not one of the options');
        // the two glass settings are read by the host, not by the widget
        if (!['design_glass', 'no_glass'].includes(p.key) && !new RegExp('\\b' + p.key + '\\b').test(all)) bad(type, n + 'no file of the widget reads it');
        if (p.group !== undefined && !R.GROUPS.includes(p.group)) bad(type, n + 'unknown group "' + p.group + '"');
        if (p.group === undefined) bad(type, n + 'no group (look, content, behaviour, data, test)');
        for (const c of [].concat(p.when || [])) {
            const o = P.find(x => x.key === c.key), list = [].concat(c.is ?? c.in ?? c.not ?? []).map(String);
            if (!o) bad(type, n + 'when: there is no setting ' + c.key);
            else if (list.length === 0) bad(type, n + 'when needs is, in or not');
            else for (const v of list) {
                if (o.kind === 'choice' && !o.options.some(x => x[0] === v)) bad(type, n + 'when: "' + v + '" is not an option of ' + o.key);
                if (o.kind === 'bool' && v !== 'true' && v !== 'false') bad(type, n + 'when: "' + v + '" for a switch');
            }
            if (o && o.kind === 'choice' && !o.options.some(x => R.whenOk(c, () => x[0]))) bad(type, n + 'when is never true');
        }
    }
    // props.<key> in the files of the widget must be a setting (a forgotten registry entry, or an old name)
    const used = new Set([...all.matchAll(/\bprops\s*\.\s*([a-z_][a-z_0-9]*)/g)].map(m => m[1]));
    for (const u of used) if (!keys.includes(u) && !(UNLISTED[type] || []).includes(u) && u !== 'no_glass') bad(type, 'reads props.' + u + ', which is not in the registry');
    // everything that runs while the widget is on screen has to stop behind a fullscreen window
    const main = strip(fs.readFileSync(path.join(W, t.file), 'utf8'));
    if (/\bbool live:/.test(main) && !/\bbool covered\b/.test(main)) bad(type, 'has "live" but no "covered" (see WidgetHost)');

    rows.push([type, t.sizes ? 'yes' : '', dk ? values.length : '', (t.freeForms || []).length || '', P.length, P.filter(p => p.simple).length, P.filter(p => p.when).length, P.filter(p => p.shared).length || '', P.filter(p => /^debug_/.test(p.key)).length || '']);
}
// renamed settings lead to a setting that exists, and no setting still has an old name
for (const [type, rules] of Object.entries(PM.RULES)) {
    const t = R.TYPES[type], keys = t ? t.props.map(p => p.key) : [];
    if (!t) { bad(type, 'PropMigrate.js: unknown widget type'); continue; }
    for (const [from, to] of rules) {
        if (!keys.includes(to)) bad(type, 'PropMigrate.js: ' + from + ' -> ' + to + ', but there is no such setting');
        if (from !== to && keys.includes(from)) bad(type, 'PropMigrate.js renames ' + from + ', but it is still a setting');
    }
}
// every widget file is registered
const reg = Object.values(R.TYPES).map(t => t.file);
for (const f of fs.readdirSync(W)) if (/Widget\.qml$/.test(f) && f !== 'DesktopWidget.qml' && !reg.includes(f)) bad(f, 'is not in the registry');
// docs/widgets.md: the second column of the tables holds the names of settings
const known = new Set(Object.values(R.TYPES).flatMap(t => t.props.map(p => p.key)));
for (const m of fs.readFileSync(path.join(root, 'docs', 'widgets.md'), 'utf8').matchAll(/^\|[^|\n]+\| `([a-z_0-9]+)` \|/gm)) if (!known.has(m[1])) bad('docs/widgets.md', 'the setting ' + m[1] + ' does not exist');

if (process.argv.includes('--table')) {
    console.log('| widget | sizes | designs | free | settings | simple | when | shared | debug |\n|' + '---|'.repeat(9));
    for (const r of rows) console.log('| ' + r.join(' | ') + ' |');
}
for (const i of issues) console.log('FAIL ' + i);
console.log(rows.length + ' widgets, ' + rows.reduce((n, r) => n + r[4], 0) + ' settings, ' + issues.length + ' problems');
process.exit(issues.length ? 1 : 0);
