.pragma library
// Choreography of the "Word art" design of the lyrics widget. Pure functions: song time in, position of every word out - so a seek, a pause or a
// dropped frame can never get it out of step. Tested by tools/kinetic-test.js.
//
//   timing(lines, i)              when every word of line i is sung (LRCLIB only knows when a LINE starts: the time is spread over the words)
//   scenes(lines, seed, only)     which scene every line gets: row | stack | build | flip | wave, never the same one twice in a row
//   stage(line, scene, box)       the fixed part of a line: sizes, look, tilt and place of every word
//   pose(stage, i, now)           the moving part of word i, caption(stage, i, now) = the small copy above the big word ("build")
//
// Scenes: row   = the words line up, the camera travels along to the word being sung
//         stack = rolls upwards: small word before, big word now, small slanted word next
//         build = one big word, the words already sung gather in a small line above it
//         flip  = one big word at a time, each one flips over into the next
//         wave  = the whole line on a wavy ribbon that runs through the box

function clamp(v, a, b) { return v < a ? a : (v > b ? b : v); }
function mix(a, b, t) { return a + (b - a) * t; }
function unit(v) { return clamp(v, 0, 1); }
function outCubic(t) { t = 1 - unit(t); return 1 - t * t * t; }
function inCubic(t) { t = unit(t); return t * t * t; }
function inOut(t) { t = unit(t); return t < 0.5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2; }
function outBack(t) { t = unit(t) - 1; return 1 + 2.4 * t * t * t + 1.4 * t * t; }
// the same number for the same song, line and word: a song always looks the same
function rnd(seed, a, b) {
    var h = (seed ^ Math.imul(a + 1, 374761393) ^ Math.imul(b + 1, 668265263)) | 0;
    h = Math.imul(h ^ (h >>> 13), 1274126177); h ^= h >>> 16;
    return (h >>> 0) / 4294967296;
}
function hash(text) { var h = 7; text = String(text); for (var i = 0; i < text.length; i++) h = (Math.imul(h, 31) + text.charCodeAt(i)) | 0; return h; }

// Chinese and Japanese have no spaces: pieces of two characters take the place of words
function split(text) {
    var out = [];
    String(text).split(/\s+/).forEach(function (t) {
        if (t === "") return;
        if (t.length > 3 && /[\u3040-\u30ff\u3400-\u9fff]/.test(t)) for (var i = 0; i < t.length; i += 2) out.push(t.substr(i, 2));
        else out.push(t);
    });
    return out;
}

// How fast this song is sung, in letters per second (a word counts two more, for the gap after it). The lines without a pause behind them tell it:
// there the next line starts right away. Slow ballads end up near 6, fast songs near 18.
function pace(lines) {
    var r = [];
    for (var i = 0; i + 1 < lines.length; i++) {
        var gap = lines[i + 1].t - lines[i].t, n = 0;
        split(lines[i].text).forEach(function (w) { n += w.length + 2; });
        if (n >= 8 && gap > 0.4) r.push(n / gap);
    }
    if (r.length < 4) return 11;
    r.sort(function (a, b) { return a - b; });
    return Math.max(6, Math.min(18, r[Math.floor(0.8 * (r.length - 1))]));
}
function timing(lines, i, speed) {
    var L = lines[i], words = split(L.text), last = i + 1 >= lines.length, next = last ? L.t + 7 : lines[i + 1].t, gap = Math.max(0.2, next - L.t);
    var letters = 0, k; for (k = 0; k < words.length; k++) letters += words[k].length + 2;
    // the words follow the pace of the song and do not stretch into the pause after the line; the line is over when the next one starts
    var dur = Math.min(gap * 0.94, letters / (speed || pace(lines)));
    var acc = 0, out = [];
    for (k = 0; k < words.length; k++) {
        var n = words[k].length + 2;
        out.push({ text: words[k], t0: L.t + dur * acc / letters, t1: L.t + dur * (acc + n * 0.94) / letters });
        acc += n;
    }
    return { t: L.t, end: L.t + dur, out: Math.min(next - 0.1, L.t + dur + 4), words: out };
}

var SCENES = ["row", "stack", "build", "flip", "wave"];
function fitting(line) {
    var n = line.words.length, each = n ? (line.end - line.t) / n : 0, out = [];
    if (n >= 3) out.push("row");
    if (n <= 9 && each >= 0.2) out.push("stack");
    if (n >= 2 && n <= 6 && each >= 0.18) out.push("build");
    if (n <= 7 && each >= 0.22) out.push("flip");
    if (n >= 4) out.push("wave");
    return out.length ? out : [n >= 3 ? "row" : "flip"];
}
function scenes(lines, seed, only) {
    var out = [], before = "", speed = pace(lines);
    for (var i = 0; i < lines.length; i++) {
        var L = timing(lines, i, speed);
        if (L.words.length === 0) { out.push(""); continue; }
        var c = SCENES.indexOf(only) >= 0 ? [only] : fitting(L), rest = c.filter(function (s) { return s !== before; });
        if (rest.length) c = rest;
        before = c[Math.floor(rnd(seed, i, 77) * c.length)];
        out.push(before);
    }
    return out;
}

// box: { w, h, scale (text size, 1 = normal), measure(text) = width of the text at font size 1 }
function stage(line, scene, box, seed, index) {
    var W = box.w, H = box.h, k = box.scale || 1, n = line.words.length, i, words = [];
    // font size of the word being sung: a part of the height, but not more than a part of the width (the words before and after need room, too)
    var part = { row: [0.42, 0.15], stack: [0.38, 0.16], build: [0.40, 0.15], flip: [0.62, 0.21], wave: [0.28, 0.095] }[scene];
    var big = Math.min(part[0] * H * k, part[1] * W * k, H * 0.7);
    for (i = 0; i < n; i++) {
        var o = line.words[i], r = function (b) { return rnd(seed, index * 64 + i, b); }, sign = r(1) < 0.5 ? -1 : 1, look = "bold", size = big;
        if (scene === "row") {
            var q = r(2);
            look = i === 0 || q < 0.4 ? "bold" : (q < 0.72 ? "slab" : "ghost");
            if (look === "ghost" && o.text.length > 6) look = "slab";
            size = big * (look === "bold" ? 1 : (look === "slab" ? 0.56 : 0.5));
        } else if (scene === "stack") look = r(2) < 0.36 ? "slab" : "bold";
        else look = "plain";
        var unitW = Math.max(0.2, box.measure(o.text));
        size = Math.min(size, W * 0.8 / unitW);
        words.push({ text: o.text, t0: o.t0, t1: o.t1, look: look, size: size, w: unitW * size, x: 0,
            rot: scene === "row" ? sign * (1 + 4 * r(3)) : (scene === "stack" ? sign * (0.8 + 2 * r(3)) : (scene === "flip" ? sign * (1 + 9 * r(3)) : 0)),
            jx: (r(4) - 0.5) * 2, jy: (r(5) - 0.5) * 2, axis: r(6) < 0.6 ? "x" : "y", dir: r(7) < 0.5 ? -1 : 1,
            bend: look !== "slab" && o.text.length > 2 && (scene === "row" || scene === "flip") ? sign * size * (0.03 + 0.05 * r(8)) : 0 });
    }
    // places along the line (centre of every word), used by row and wave
    var x = 0;
    for (i = 0; i < n; i++) {
        var pad = words[i].look === "slab" ? words[i].size * 0.18 : 0;
        x += pad + words[i].w / 2; words[i].x = x; x += words[i].w / 2 + pad + big * (scene === "row" ? 0.2 : 0.3);
    }
    // the small line of "build"
    var small = big * 0.3, cw = 0, gap = small * 0.28;
    for (i = 0; i < n; i++) cw += words[i].w / words[i].size * small + gap;
    if (cw > W * 0.92) { small *= W * 0.92 / cw; gap = small * 0.28; }
    for (x = 0, i = 0; i < n; i++) { var ww = words[i].w / words[i].size * small; words[i].cx = x + ww / 2; words[i].cr = x + ww; x += ww + gap; }
    return { scene: scene, t: line.t, end: line.end, out: line.out, words: words, W: W, H: H, big: big, small: small, dir: rnd(seed, index, 9) < 0.5 ? -1 : 1 };
}

// how far the line has got, in words: 0 = the first one, 1.5 = half-way from the second to the third
function active(S, now, lead, dur) { var a = 0; for (var i = 1; i < S.words.length; i++) a += inOut((now - S.words[i].t0 + lead) / dur); return a; }

function ribbon(S, now) {                      // x of the point being sung
    var w = S.words, i;
    if (now <= w[0].t0) return w[0].x - w[0].w / 2 - (w[0].t0 - now) * S.big * 1.2;
    for (i = 0; i < w.length; i++) {
        var a = w[i].x - w[i].w / 2, b = w[i].x + w[i].w / 2;
        if (now < w[i].t1) return mix(a, b, unit((now - w[i].t0) / (w[i].t1 - w[i].t0)));
        if (i + 1 < w.length && now < w[i + 1].t0) return mix(b, w[i + 1].x - w[i + 1].w / 2, (now - w[i].t1) / Math.max(0.001, w[i + 1].t0 - w[i].t1));
    }
    return w[i - 1].x + w[i - 1].w / 2 + Math.min(2, now - w[i - 1].t1) * S.big * 0.25;
}

// stack: what a word looks like d places away from the one being sung
var ROLL = [[-2, -1.05, 0.28, 0], [-1, -0.74, 0.36, 0.62], [0, 0, 1, 1], [1, 0.72, 0.36, 0.5], [2, 1.0, 0.28, 0]];
function roll(d, col) {
    d = clamp(d, -2, 2);
    for (var i = 1; i < ROLL.length; i++) if (d <= ROLL[i][0]) return mix(ROLL[i - 1][col], ROLL[i][col], d - ROLL[i - 1][0]);
    return ROLL[4][col];
}

// -> { x, y: centre, sx, sy: scale, rot: degrees, a: opacity, skew, track: extra letter spacing (em), wipe: 0..1 sung, bend, k, phase: curve of the baseline }
function pose(S, i, now) {
    var w = S.words[i], n = S.words.length, B = S.big, W = S.W, H = S.H, k, e, q, d;
    var p = { x: W / 2, y: H / 2, sx: 1, sy: 1, rot: w.rot, a: 0, skew: 0, track: 0, wipe: unit((now - w.t0) / Math.max(0.05, w.t1 - w.t0)),
              bend: w.bend, k: Math.PI / Math.max(1, w.w), phase: Math.PI / 2 };
    if (now < S.t - 0.5 || now > S.out + 0.4) return p;

    if (S.scene === "row") {
        var cam = S.words[0].x;
        for (k = 1; k < n; k++) cam += (S.words[k].x - S.words[k - 1].x) * inOut((now - S.words[k].t0 + 0.2) / 0.6);
        e = (now - w.t0 + 0.2) / 0.36;
        p.x += w.x - cam - (now - S.t) * B * 0.015;
        p.y += w.jy * B * 0.07 + (1 - outCubic(e)) * B * 0.18;
        p.sx = p.sy = mix(0.72, 1, outBack(e));
        p.rot += (1 - outCubic(e)) * 9 * w.dir;
        p.a = unit(e * 1.8) * mix(1, 0.72, unit(active(S, now, 0.2, 0.6) - i - 1.5));
    } else if (S.scene === "stack") {
        d = i - active(S, now, 0.12, 0.3);
        var off = unit(Math.abs(d)), enter = outCubic((now - S.t + 0.22) / 0.3);
        p.x += w.jx * off * Math.min(W * 0.2, B * 0.9);
        p.y += roll(d, 1) * B * 1.15 + (1 - enter) * B * 0.4;
        p.sx = p.sy = roll(d, 2) * mix(0.85, 1, enter);
        p.a = roll(d, 3) * enter;
        p.skew = 0.22 * clamp(d, 0, 1);
        p.rot *= 1 - 0.4 * unit(d);
    } else if (S.scene === "build") {
        e = (now - w.t0 + 0.1) / 0.32;
        q = i + 1 < n ? unit((now - S.words[i + 1].t0 + 0.1) / 0.22) : 0;
        p.y += B * 0.14 + (1 - outCubic(e)) * B * 0.3 - q * B * 0.28;
        p.track = 0.6 * (1 - outCubic(e));
        p.a = unit(e * 1.6) * (1 - q);
        p.sx = p.sy = 1 - 0.06 * q;
    } else if (S.scene === "flip") {
        e = (now - w.t0 + 0.06) / 0.2;
        q = i + 1 < n ? inCubic((now - S.words[i + 1].t0 + 0.2) / 0.14) : 0;
        if (e <= 0 || q >= 1) return p;
        k = outBack(e);
        var flat = q > 0 ? q : 1 - k, axis = q > 0 ? S.words[i + 1].axis : w.axis, thin = Math.max(0.03, 1 - flat), wide = 1 + 0.8 * Math.max(0, flat);
        p.sx = axis === "x" ? wide : thin; p.sy = axis === "x" ? thin : wide;
        p.rot += w.dir * 5 * Math.max(0, flat);
        p.x -= (now - w.t0) * B * 0.012;
        p.a = unit((1 - Math.max(0, flat)) * 2.5 + 0.25);
    } else if (S.scene === "wave") {
        var c = 0, m = 0;
        for (k = -3; k <= 3; k++) { c += ribbon(S, now + 0.12 * k); m++; }
        p.x = W * 0.54 + w.x - c / m;
        p.a = unit((now - S.t + 0.25) / 0.3);
        p.bend = Math.min(B * 0.42, H * 0.12); p.k = 2 * Math.PI / Math.max(B * 7, W * 0.8); p.phase = p.k * (p.x - W / 2) + now * 0.7 + S.dir;
    }
    // the line leaves: it lets go, turns a little and fades
    q = unit((now - S.out) / 0.3);
    if (q > 0) { p.a *= 1 - q; p.rot += S.dir * 7 * q * q; p.sx *= 1 + 0.16 * q; p.sy *= 1 + 0.16 * q; p.y -= B * 0.1 * q; }
    return p;
}

function caption(S, i, now) {
    var w = S.words[i], n = S.words.length, p = { x: S.W / 2, y: S.H / 2 - S.big * 0.72, a: 0 };
    if (S.scene !== "build" || i >= n - 1 || now < S.t - 0.5 || now > S.out + 0.4) return p;
    var width = S.words[0].cr;                                    // the line stays centred while it grows
    for (var k = 1; k < n - 1; k++) width += (S.words[k].cr - S.words[k - 1].cr) * inOut((now - S.words[k + 1].t0 + 0.12) / 0.3);
    var e = outCubic((now - S.words[i + 1].t0 + 0.06) / 0.25), q = unit((now - S.out) / 0.3);
    p.x += w.cx - width / 2; p.y += (1 - e) * S.small * 0.9 - S.big * 0.15 * q;
    p.a = e * (1 - q) * 0.85;
    return p;
}

// The two colours of the letters from a handful of picture colours ([{ r, g, b }], 0..1): the liveliest one, light enough to stand on the picture,
// and a deep tone of the same hue for the sides and the boxes. -> { face: [h, s, l], deep: [h, s, l] }
function hsl(c) {
    var mx = Math.max(c.r, c.g, c.b), mn = Math.min(c.r, c.g, c.b), l = (mx + mn) / 2, d = mx - mn, h = 0;
    if (d > 0) h = mx === c.r ? ((c.g - c.b) / d + 6) % 6 : (mx === c.g ? (c.b - c.r) / d + 2 : (c.r - c.g) / d + 4);
    return [h / 6, d === 0 ? 0 : d / (1 - Math.abs(2 * l - 1)), l, d];
}
function letterColors(list) {
    var best = null, score = -1, light = 0, i;
    for (i = 0; i < list.length; i++) {
        var c = hsl(list[i]), v = c[3] * (1 - Math.abs(c[2] - 0.6)); light += c[2] / list.length;
        if (v > score) { score = v; best = c; }
    }
    if (!best) best = [0.08, 0.2, 0.75, 0];
    var s = Math.min(best[1], 0.62), bright = light > 0.74;
    return { face: [best[0], s, bright ? clamp(best[2], 0.34, 0.48) : clamp(best[2] + 0.1, 0.62, 0.8)], deep: [best[0], Math.min(s, 0.5) * 0.8, bright ? 0.2 : 0.23] };
}
