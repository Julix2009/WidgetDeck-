const assert = require('node:assert/strict');
const { execFileSync } = require('node:child_process');
const { readFileSync } = require('node:fs');
const path = require('node:path');

if (process.argv[2] !== '--tz-child') {
    for (const TZ of ['UTC', 'Europe/Vienna', 'Pacific/Auckland', 'America/Los_Angeles']) {
        execFileSync(process.execPath, [__filename, '--tz-child'], {
            env: { ...process.env, TZ },
            stdio: 'inherit',
        });
    }
    process.exit(0);
}

const source = readFileSync(path.join(__dirname, '../qml/core/Xmas.js'), 'utf8');
const { inSeason, isChristmasDays, daysUntilChristmas, active, caption } = new Function(
    source.replace('.pragma library', '') + '\nreturn { inSeason, isChristmasDays, daysUntilChristmas, active, caption };'
)();

const cases = [
    [new Date(2026, 10, 30, 23, 59, 59, 999), false, false, 24],
    [new Date(2026, 11, 1, 0), true, false, 23],
    [new Date(2026, 11, 23, 23, 59), true, false, 1],
    [new Date(2026, 11, 24, 0), true, true, 0],
    [new Date(2026, 11, 25, 12), true, true, 0],
    [new Date(2026, 11, 26, 23, 59), true, true, 0],
    [new Date(2026, 11, 27, 0), true, false, 362],
    [new Date(2027, 0, 6, 23, 59, 59, 999), true, false, 352],
    [new Date(2027, 0, 7, 0), false, false, 351],
    [new Date(2023, 11, 31, 23, 59), true, false, 359],
    [new Date(2024, 0, 1, 0), true, false, 358],
    [new Date(2024, 1, 28, 12), false, false, 300],
    [new Date(2024, 1, 29, 12), false, false, 299],
    [new Date(2024, 2, 1, 12), false, false, 298],
];

for (const [date, seasonal, festive, days] of cases) {
    const label = date.toString();
    assert.equal(inSeason(date), seasonal, label);
    assert.equal(isChristmasDays(date), festive, label);
    assert.equal(daysUntilChristmas(date), days, label);
    assert.equal(active('auto', date), seasonal, label);
    assert.equal(active(undefined, date), seasonal, label);
    assert.equal(active('on', date), true, label);
    assert.equal(active('off', date), false, label);
}

// The caption never counts down to a Christmas that is almost a year away.
for (const [date, kind] of [
    [new Date(2026, 11, 1), 'countdown'], [new Date(2026, 11, 23), 'countdown'], [new Date(2026, 11, 24), 'christmas'],
    [new Date(2026, 11, 26), 'christmas'], [new Date(2026, 11, 27), 'holidays'], [new Date(2026, 11, 30), 'holidays'],
    [new Date(2026, 11, 31), 'newyear'], [new Date(2027, 0, 1), 'newyear'], [new Date(2027, 0, 6), 'newyear'],
]) assert.equal(caption(date), kind, date.toDateString());

// The same instant is still November in Los Angeles and already December in Vienna.
const boundary = new Date('2026-11-30T23:30:00Z');
const december = ['Europe/Vienna', 'Pacific/Auckland'].includes(process.env.TZ);
assert.equal(inSeason(boundary), december);
assert.equal(daysUntilChristmas(boundary), december ? 23 : 24);
console.log(`Christmas season tests passed (${process.env.TZ})`);
