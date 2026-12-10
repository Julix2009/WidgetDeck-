.pragma library
// "As of 14:05" time stamps, the same in every widget: only the time today, with the date when it is from another day.

// timeFormat = config.json time_format (auto | 24h | 12h); localeShortFmt = Qt.locale().timeFormat(Locale.ShortFormat), read when it is "auto"
function use12h(timeFormat, localeShortFmt) {
    if (timeFormat === "12h") return true;
    if (timeFormat === "24h") return false;
    return /[aA]/.test(String(localeShortFmt || "").replace(/'[^']*'/g, ""));
}
function two(n) { return (n < 10 ? "0" : "") + n; }
function time(d, twelve) {
    var h = d.getHours(), m = two(d.getMinutes());
    return twelve ? (h % 12 === 0 ? 12 : h % 12) + ":" + m + " " + (h < 12 ? "AM" : "PM") : two(h) + ":" + m;
}
// sec = seconds since 1970, now = Date
function stamp(sec, now, twelve, lang) {
    if (!(sec > 0)) return "";
    var d = new Date(sec * 1000), t = time(d, twelve);
    if (d.getFullYear() === now.getFullYear() && d.getMonth() === now.getMonth() && d.getDate() === now.getDate()) return t;
    var day = lang === "de" ? d.getDate() + "." + (d.getMonth() + 1) + "." + (d.getFullYear() !== now.getFullYear() ? d.getFullYear() : "")
                            : ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"][d.getMonth()] + " " + d.getDate() + (d.getFullYear() !== now.getFullYear() ? " " + d.getFullYear() : "");
    return day + " " + t;
}
