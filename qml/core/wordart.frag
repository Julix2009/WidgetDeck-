#version 440
// One word of the "Word art" lyrics (WidgetDeck, widgets/lyrics/KineticWord.qml): the letters come in as a texture and get, in one pass,
//   a bent baseline and a slant, solid sides (the same letters stepped along `extrude`), the sung part lit up from the left with a soft edge,
//   motion blur along `blur`, optionally a box behind them, and a soft fade towards the left and right border of the widget.
// Build:  qsb --qt6 -o wordart.frag.qsb wordart.frag      (done by widgets/lyrics/WordArt.qml, cached)
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float wipe;         // 0..1 = how much of the word is sung
    float soft;         // width of the edge between sung and not yet sung, px
    float skew;
    vec2 itemSize;      // px
    vec2 extrude;       // depth of the sides, px
    vec2 blur;          // way during one exposure, px (0 = sharp)
    vec4 inner;         // the text inside the item: left, top, right, bottom, px
    vec4 bend;          // height of the curve (px), waves per px, phase, -
    vec4 border;        // x of the item's left side in the widget, scale, width of the widget, width of the fade
    vec4 lit;
    vec4 dim;
    vec4 side;
    vec4 box;           // alpha 0 = no box
    vec4 boxPad;        // left/right, top/bottom, -, -
};
layout(binding = 1) uniform sampler2D src;

const int SIDES = 9;
const int BLURS = 9;

// a point of the item -> the same point on the straight, upright text
vec2 straight(vec2 p) {
    vec2 c = 0.5 * (inner.xy + inner.zw);
    float a = bend.y * (p.x - c.x) + bend.z, y = -bend.x * sin(a), dy = -bend.x * bend.y * cos(a);
    vec2 q = vec2(p.x + dy * (p.y - c.y - y), p.y - y);
    q.x += skew * (q.y - c.y);
    return q;
}
float letters(vec2 p) { return texture(src, straight(p) / itemSize).a; }
float plate(vec2 p) {
    vec2 q = straight(p), c = 0.5 * (inner.xy + inner.zw), h = 0.5 * (inner.zw - inner.xy) + boxPad.xy, d = abs(q - c) - h;
    return clamp(0.5 - max(d.x, d.y), 0.0, 1.0);
}
vec4 over(vec4 top, vec4 under) { return top + under * (1.0 - top.a); }
// QML hands colours over premultiplied
vec4 tone(vec4 c, float a) { return c * a; }

vec4 word(vec2 p) {
    float x = straight(p).x, front = mix(inner.x, inner.z + soft, wipe);
    float sung = 1.0 - smoothstep(front - soft, front, x);
    vec4 face = tone(mix(dim, lit, sung), letters(p));
    float s = 0.0;
    bool boxed = box.a > 0.0;
    for (int i = 1; i <= SIDES; i++) {
        vec2 q = p - extrude * (float(i) / float(SIDES));
        s = max(s, boxed ? plate(q) : letters(q));
    }
    if (boxed) return over(face, over(tone(box, plate(p)), tone(side, s)));
    return over(face, tone(side, s * mix(dim.a, 1.0, sung) * (1.0 - letters(p))));
}

void main() {
    vec2 p = qt_TexCoord0 * itemSize;
    vec4 c;
    if (dot(blur, blur) < 1.0) c = word(p);
    else {
        c = vec4(0.0);
        for (int i = 0; i < BLURS; i++) c += word(p + blur * (float(i) / float(BLURS - 1) - 0.5));
        c /= float(BLURS);
    }
    float x = border.x + p.x * border.y;
    c *= smoothstep(0.0, border.w, x) * smoothstep(0.0, border.w, border.z - x);
    fragColor = c * qt_Opacity;
}
