// Tests of the choreography of the "Word art" lyrics (qml/widgets/lyrics/Kinetic.js): node tools/kinetic-test.js
const fs = require('fs'), path = require('path'), assert = require('assert/strict');
const src = fs.readFileSync(path.join(__dirname, '../qml/widgets/lyrics/Kinetic.js'), 'utf8').replace('.pragma library', '');
const K = new Function(src + '; return { split, pace, lead, EARLY, timing, scenes, stage, pose, caption, letterColors, hash, SCENES };')();
const lines = [{ t: 2, text: 'one little line' }, { t: 5, text: 'now five words follow here' }, { t: 8, text: '' }, { t: 12, text: 'Go' },
    { t: 13, text: 'a very fast line with a lot of words in it' }, { t: 14, text: 'Donaudampfschifffahrtsgesellschaftskapitänsmütze' }, { t: 60, text: 'the last one' }];
const box = { w: 1400, h: 620, scale: 1, measure: t => t.length * 0.6 };

assert.deepEqual(K.split('  a  b '), ['a', 'b']);
assert.deepEqual(K.split('こんにちは世界'), ['こん', 'にち', 'は世', '界']);
lines.forEach((l, i) => {
    const T = K.timing(lines, i), next = i + 1 < lines.length ? lines[i + 1].t : Infinity;
    assert.ok(T.end <= next, 'a line is over before the next one starts');
    assert.ok(T.out <= Math.max(next, T.end), 'and has left');
    T.words.forEach((w, k) => { assert.ok(w.t0 >= l.t && w.t1 > w.t0); if (k) assert.ok(w.t0 >= T.words[k - 1].t1 - 1e-9, 'one word after the other'); });
});
// the pace: dense lines tell how fast the song is, a pause behind a line does not stretch its words
{
    const song = []; for (let i = 0; i < 8; i++) song.push({ t: i * 2, text: 'aaaa bbbb cccc dddd' });      // 24 letters in 2 s = 12 per second
    song.push({ t: 16, text: 'aaaa bbbb cccc dddd' }, { t: 26, text: 'end' });
    assert.ok(Math.abs(K.pace(song) - 12) < 0.01);
    const L = K.timing(song, 8); assert.ok(L.end - L.t < 2.05, 'ten seconds of pause: the line still takes two');
    assert.equal(K.pace([{ t: 0, text: 'a b' }]), 11, 'too little to go by');
}
// Spotify's clock: ahead after a song that ran out by itself, right after a skip or a seek
{
    const play = steps => { let s = null; for (const [now, pos, len] of steps) s = K.lead(s, pos, len, now); return s.lead; };
    const run = (t0, from, to, len) => { const r = []; for (let p = from; p <= to; p += 0.4) r.push([t0 + p - from, p, len]); return r; };
    assert.equal(play([...run(0, 150, 172.4, 173.3), [22.8, 172.48, 173.3], [23.2, 0.07, 173.3], [23.6, 0.47, 160.6], [24, 0.87, 160.6]]), K.EARLY, 'the next song began by itself');
    assert.equal(play([...run(0, 30, 42.6, 208.8), [13, 0.06, 208.8], [13.4, 0.46, 174.4]]), 0, 'skipped');
    assert.equal(play([...run(0, 170, 172.4, 173.3), [3, 0.1, 160], ...run(3.4, 0.5, 9, 160), [12.4, 60, 160]]), 0, 'moved by hand');
    assert.equal(play([...run(0, 170, 172.4, 173.3), [3, 0.1, 160], ...run(3.4, 0.5, 9, 160), [300, 9.1, 160], [300.4, 9.5, 160]]), K.EARLY, 'a pause changes nothing');
    assert.equal(play([[0, 50, 200], [0.4, 50.4, 200]]), K.EARLY / 2, 'started in the middle: unknown');
}
for (let seed = 0; seed < 300; seed++) {
    const s = K.scenes(lines, seed, 'mix');
    assert.deepEqual(s, K.scenes(lines, seed, 'mix'), 'the same song looks the same every time');
    assert.equal(s[2], '', 'a break has no scene');
    const long = Array.from({ length: 12 }, (_, i) => ({ t: i * 4, text: 'four words in here' })), v = K.scenes(long, seed, 'mix');
    v.forEach((x, i) => { if (i) assert.ok(!v.slice(Math.max(0, i - 4), i).includes(x), 'no scene comes back within four lines'); });
    const fast = Array.from({ length: 12 }, (_, i) => ({ t: i * 1.2, text: 'a fast line with many little words' }));
    assert.ok(new Set(K.scenes(fast, seed, 'mix')).size >= 5, 'fast songs get a variety, too');
}
for (const scene of K.SCENES) lines.forEach((l, i) => {
    const T = K.timing(lines, i); if (!T.words.length) return;
    const S = K.stage(T, scene, box, 5, i);
    S.words.forEach((w, k) => {
        assert.ok(w.w <= box.w * 0.81, scene + ': no word is wider than the box');
        for (let t = T.t - 1; t < T.out + 1; t += 0.013) for (const p of [K.pose(S, k, t), K.caption(S, k, t)]) {
            for (const [key, v] of Object.entries(p)) assert.ok(Number.isFinite(v), `${scene} ${key} at ${t}`);
            assert.ok(p.a >= 0 && p.a <= 1.0001);
            if (t < T.t - 0.5 || t > T.out + 0.4) assert.equal(p.a, 0, scene + ': nothing is left over before and after the line');
        }
        const mid = K.pose(S, k, (w.t0 + w.t1) / 2);
        if (w.t1 - w.t0 > 0.3) {
            assert.ok(mid.a > 0.6, `${scene}: "${w.text}" can be seen while it is sung (${mid.a})`);
            assert.ok(mid.x > box.w * 0.1 && mid.x < box.w * 0.9 && mid.y > 0 && mid.y < box.h, `${scene}: "${w.text}" is on stage`);
        }
    });
});
const c = K.letterColors([{ r: 0.3, g: 0.4, b: 0.45 }, { r: 0.75, g: 0.55, b: 0.4 }]);
assert.ok(c.face[0] < 0.12 && c.deep[2] < c.face[2], 'the liveliest colour wins, the sides are darker');
assert.ok(K.letterColors([]).face.every(Number.isFinite));
console.log('Word art choreography tests passed');
