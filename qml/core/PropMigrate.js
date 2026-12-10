.pragma library
// Settings that were renamed: old name -> new name (and, where the unit or the values changed, old value -> new value).
// Runs over every layout file that is read (Store.applyText) and over every single setting from outside (IPC setProp), so old files,
// key binds and scripts keep working. Running it twice changes nothing. Tested by tools/propmigrate-test.js.
//
// One idea has one name in every widget:
//   design = how it looks (preview tiles), design_glass = glass behind a free-shape design, poll_s = seconds between two readings,
//   warn_at = warning threshold, text_scale = text size factor, align = start | center | end, time_pattern / date_pattern = strftime text
//   (time_format is always auto | 24h | 12h), debug_weather = forced weather
var RULES = {
    clock:          [["clock_style", "design"], ["clock_glass", "design_glass"], ["time_format", "time_pattern"], ["date_format", "date_pattern"]],
    music:          [["skin", "design"], ["skin_glass", "design_glass"]],
    sysmon:         [["mode", "design"], ["interval", "poll_s", function (ms) { return Math.round(Number(ms) / 250) / 4 || 1; }]],
    thermals:       [["mode", "design"], ["warn_c", "warn_at"]],
    disks:          [["layout", "design"]],
    visualizer:     [["mode", "design"]],
    command:        [["interval_s", "poll_s"]],
    schoolprogress: [["mode", "period"]],
    lyrics:         [["text_size", "text_scale"], ["align", "align", function (v) { return v === "left" ? "start" : v; }]],
    todo:           [["text_size", "text_scale"]],
    weathercard:    [["debug_kind", "debug_weather"]]
};
function rulesOf(type) { return Object.prototype.hasOwnProperty.call(RULES, type) ? RULES[type] : []; }

// one setting -> { key, value } under its present name
function rename(type, key, value) {
    var r = rulesOf(type);
    for (var i = 0; i < r.length; i++) if (r[i][0] === key) return { key: r[i][1], value: r[i][2] ? r[i][2](value) : value };
    return { key: key, value: value };
}
// the props object of one widget, changed in place; a value that already has the new name wins. Returns how many settings changed.
function migrateProps(type, props) {
    var r = rulesOf(type), n = 0;
    if (!props) return 0;
    for (var i = 0; i < r.length; i++) {
        var from = r[i][0], to = r[i][1];
        if (props[from] === undefined) continue;
        var v = r[i][2] ? r[i][2](props[from]) : props[from];
        if (from === to) { if (v !== props[from]) { props[from] = v; n++; } continue; }
        if (props[to] === undefined) props[to] = v;
        delete props[from];
        n++;
    }
    return n;
}
function migrateWidgets(list) {
    var n = 0;
    for (var i = 0; i < list.length; i++) n += migrateProps(list[i].type, list[i].props);
    return n;
}
