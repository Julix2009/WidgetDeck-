.pragma library

function inSeason(now) {
    const month = now.getMonth();
    return month === 11 || (month === 0 && now.getDate() <= 6);
}

function isChristmasDays(now) {
    const day = now.getDate();
    return now.getMonth() === 11 && day >= 24 && day <= 26;
}

function daysUntilChristmas(now) {
    if (isChristmasDays(now)) return 0;
    const year = now.getFullYear();
    // Measure local calendar dates in UTC so daylight saving cannot shorten or lengthen a day.
    const today = Date.UTC(year, now.getMonth(), now.getDate());
    const christmas = Date.UTC(year, 11, 24);
    const next = today <= christmas ? christmas : Date.UTC(year + 1, 11, 24);
    return (next - today) / 86400000;
}

function active(mode, now) {
    return mode === "on" || (mode !== "off" && inSeason(now));
}

// What the splash caption says: a countdown until the 24th, then greetings for the days after it.
function caption(now) {
    if (isChristmasDays(now)) return "christmas";
    const month = now.getMonth(), day = now.getDate();
    if (month === 11) return day < 24 ? "countdown" : day < 31 ? "holidays" : "newyear";
    return "newyear";
}
