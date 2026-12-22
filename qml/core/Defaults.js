.pragma library
// Style model shared by the desktop widgets and the builder.
// The same keys are stored in widgets.json (style: {...}); anything missing falls back to these defaults.

// "solid" = no glass at all: an opaque card (nothing shines through, no blur, no refraction)
var MODES = [["frosted", "Frosted Glass"], ["liquid", "Liquid Glass"], ["solid", "Solid"]];
var BUILDER_MODES = [["frosted", "Frosted Glass"], ["liquid", "Liquid Glass"]];          // the builder window itself is never opaque
// t = the registry entry of the type (Registry.js, or a plugin's widget.json); its `freeForms` lists the designs that are free shapes without a glass card
function designKey(t) { var p = t && t.props ? t.props : []; for (var i = 0; i < p.length; i++) if (p[i].design === true) return p[i].key; return ""; }
function isFreeDesign(t, props) { var k = designKey(t); return !!(k && props && t.freeForms && t.freeForms.indexOf(props[k]) >= 0); }
// the design itself draws no glass (a free shape, and "Glass behind the design" is off)
function plainDesign(t, props) { return isFreeDesign(t, props) && props.design_glass !== true; }
// a widget that draws no glass at all (setting "Text only", or a free-shape design)
function isFreeForm(t, props) { return !!props && (props.no_glass === true || plainDesign(t, props)); }
// the setting behind the builder switch "Box behind the widget": free-shape designs have their own "glass behind it" key
// (true = box), every other widget uses no_glass (true = no box)
function boxKey(t, props) { return isFreeDesign(t, props) ? "design_glass" : "no_glass"; }
function hasBox(t, props) { return !isFreeForm(t, props); }
// `only` can name several modes: "frosted,solid"
function shownIn(p, mode) { return !p.only || String(p.only).split(",").indexOf(mode) >= 0; }

// kind: color | range | int | bool | font | choice   (only: show the control only for that glass mode)
// Liquid defaults are the look of the MacShell widget layer the shader is derived from (see LIQUID_DEFAULTS); the sliders only offset from it.
var STYLE_PROPS = [
    // section: the heading in the builder. "Text & colours" works without a box, too, and stands on its own; the others are the fine tuning of the box
    { key: "mode",         label: "Glass style",             kind: "choice", def: "frosted", options: MODES },
    // scales the WHOLE content (text, spacing, icons) like a zoom: the widget lays itself out in a box of size / scale, so nothing leaves the box
    { key: "ui_scale",     label: "Widget scale",       kind: "range",  def: 1,    min: 0.5, max: 2,   step: 0.05, section: "Text & colours" },
    { key: "font",         label: "Font",            kind: "font",   def: "", section: "Text & colours" },
    { key: "font_size",    label: "Font size",          kind: "int",    def: 16,   min: 8,   max: 64,  step: 1, section: "Text & colours" },
    { key: "fg",           label: "Text colour",             kind: "color",  def: "theme:on_surface", section: "Text & colours" },
    { key: "accent",       label: "Accent colour",           kind: "color",  def: "theme:primary", section: "Text & colours" },
    { key: "bg",           label: "Background tint",      kind: "color",  def: "theme:surface", only: "frosted,solid", section: "Surface" },
    { key: "tint_color",   label: "Theme tint: colour",     kind: "color",  def: "theme:primary_container", only: "liquid", section: "Surface" },
    { key: "theme_tint",   label: "Theme tint: amount",    kind: "range",  def: 0.20, min: 0, max: 1, step: 0.01, only: "liquid", section: "Surface" },
    { key: "dark",         label: "Glass light/dark",      kind: "choice", def: "auto", only: "liquid", options: [["auto", "Auto (theme)"], ["dark", "Dark"], ["light", "Light"]], section: "Surface" },
    { key: "bg_alpha",     label: "Opacity",             kind: "range",  def: 0.55, min: 0,   max: 1,   step: 0.01, only: "frosted,liquid", section: "Surface" },
    { key: "blur",         label: "Blur (px)",             kind: "range",  def: 16,   min: 0,   max: 48,  step: 1,    only: "liquid", section: "Surface" },
    { key: "saturation",   label: "Saturation",             kind: "range",  def: 1.25, min: 1,   max: 2,   step: 0.01, only: "liquid", section: "Surface" },
    { key: "grain",        label: "Grain",               kind: "range",  def: 0.03, min: 0,   max: 0.15, step: 0.005, only: "liquid", section: "Surface" },
    { key: "radius",       label: "Corner radius",           kind: "int",    def: 24,   min: 0,   max: 80,  step: 1, section: "Edge" },
    { key: "border_color", label: "Border colour",           kind: "color",  def: "theme:outline", only: "frosted,solid", section: "Edge" },
    { key: "border_alpha", label: "Border",                kind: "range",  def: 0.14, min: 0,   max: 0.6, step: 0.01, only: "frosted,solid", section: "Edge" },
    { key: "bezel",        label: "Edge thickness",            kind: "range",  def: 1.0,  min: 0.3, max: 2,   step: 0.01, only: "liquid", section: "Edge" },
    { key: "refraction",   label: "Refraction",       kind: "range",  def: 1.0,  min: 0,   max: 2,   step: 0.01, only: "liquid", section: "Edge" },
    { key: "aberration",   label: "Colour fringe",              kind: "range",  def: 1.0,  min: 0,   max: 3,   step: 0.01, only: "liquid", section: "Edge" },
    { key: "merge",        label: "Merge (px)",    kind: "range",  def: 0,    min: 0,   max: 40,  step: 1,    only: "liquid", section: "Edge" },
    { key: "highlight",    label: "Highlight strength",      kind: "range",  def: 0.45, min: 0,   max: 1.5, step: 0.01, only: "liquid", section: "Light and shadow" },
    { key: "light_angle",  label: "Light angle (°)",       kind: "range",  def: 236.46, min: 0, max: 359, step: 1,    only: "liquid", section: "Light and shadow" },
    { key: "light_follow", label: "Highlight follows the mouse",  kind: "bool",   def: false, only: "liquid", section: "Light and shadow" },
    { key: "glass",        label: "Glass shine",            kind: "bool",   def: true, only: "frosted", section: "Light and shadow" },
    { key: "shadow",       label: "Shadow",              kind: "range",  def: 0.35, min: 0,   max: 1.5, step: 0.01, section: "Light and shadow" },
    // Edge lens (see glass.frag): the edge bends the backdrop like a drop of water; the controls below "Strength" only show while the lens is on
    { key: "lens",            label: "Lens strength",      kind: "range", def: 0,    min: 0, max: 1,   step: 0.01, only: "liquid", section: "Edge lens" },
    { key: "lens_refraction", label: "Edge bending",       kind: "range", def: 1.0,  min: 0, max: 3,   step: 0.01, only: "liquid", needs: "lens", section: "Edge lens" },
    { key: "lens_aberration", label: "Rainbow fringe",     kind: "range", def: 0.6,  min: 0, max: 2,   step: 0.01, only: "liquid", needs: "lens", section: "Edge lens" },
    { key: "lens_tint",       label: "Lens tint",          kind: "range", def: 0.07, min: 0, max: 0.6, step: 0.01, only: "liquid", needs: "lens", section: "Edge lens" },
    { key: "hover_on",     label: "Hover effect",          kind: "bool",   def: true, only: "liquid", section: "Mouse" },
    { key: "hover_strength", label: "Hover strength",        kind: "range",  def: 1.0,  min: 0, max: 2, step: 0.05, only: "liquid", needs: "hover_on", section: "Mouse" },
    { key: "hover_duration", label: "Hover duration (ms)",    kind: "range",  def: 440,  min: 150, max: 900, step: 10, only: "liquid", needs: "hover_on", section: "Mouse" }
];

// The default look: tint 0.42, blur 16 px, rim 0.45, grain 0.03, shadow 1, corner radius ~29.8 px, light from the top left
// (the values of MacShell's widget layer, which the shader is derived from).
var LIQUID_DEFAULTS = {
    bg_alpha: 0.42, refraction: 1.0, bezel: 1.0, aberration: 1.0, blur: 16, saturation: 1.25, highlight: 0.45,
    light_angle: 236.46, grain: 0.03, dark: "auto", light_follow: false, merge: 0, shadow: 1.0, radius: 29.77,
    tint_color: "theme:primary_container", theme_tint: 0.20,
    lens: 0, lens_refraction: 1.0, lens_edge: 0.10, lens_aberration: 0.6, lens_fresnel: 1.0, lens_specular: 1.0, lens_tint: 0.07, lens_dome: 0.3
};

var LIQUID_PRESETS = {
    // "Pearl" = the default look
    "Pearl":  { bg_alpha: 0.42, refraction: 1.0, bezel: 1.0, aberration: 1.0, blur: 16, saturation: 1.25, highlight: 0.45, grain: 0.03, shadow: 1.0, light_angle: 236.46 },
    "Clear":   { bg_alpha: 0.18, refraction: 1.3, bezel: 1.0, aberration: 1.3, blur: 6,  saturation: 1.20, highlight: 0.60, grain: 0.03, shadow: 0.8, light_angle: 236.46 },
    "Subtle": { bg_alpha: 0.75, refraction: 0.6, bezel: 0.8, aberration: 0.6, blur: 24, saturation: 1.15, highlight: 0.35, grain: 0.03, shadow: 0.8, light_angle: 236.46 },
    // "Crystal" = clear glass with a lens edge: moderate blur, clear middle, the edge bends the backdrop inwards with a rainbow fringe and a fine bright rim,
    // a light tint instead of a milky veil. More see-through: lower "Lens tint".
    "Crystal": { lens: 1, lens_refraction: 1.0, lens_edge: 0.10, lens_aberration: 0.6, lens_fresnel: 1.0, lens_specular: 1.0, lens_tint: 0.07, lens_dome: 0.3,
                 blur: 8, saturation: 0.95, highlight: 0.35, grain: 0.02, shadow: 0.6, light_angle: 236.46, tint_color: "#8899aa", theme_tint: 1.0 },
    // "Water drop" = like a drop of water: the edge bends the backdrop and splits it into a faint rainbow, the rim is a soft glow instead of a white
    // outline (little highlight, little edge light), a clear middle.
    "Water drop": { lens: 1, lens_refraction: 1.0, lens_edge: 0.12, lens_aberration: 0.6, lens_fresnel: 0.35, lens_specular: 0.45, lens_tint: 0.07, lens_dome: 0.3,
                 blur: 8, saturation: 0.95, highlight: 0.10, grain: 0.02, shadow: 0.6, light_angle: 236.46, tint_color: "#8899aa", theme_tint: 1.0 },
    "Christmas": { dark: "dark", tint_color: "#174637", theme_tint: 0.90, bg_alpha: 0.75, blur: 18,
                   highlight: 0.50, lens: 0, fg: "#fff0c7", accent: "#ff9394" }
};

// applied when the glass mode of a widget is switched
var MODE_PRESETS = {
    frosted: { bg_alpha: 0.55, radius: 24, border_alpha: 0.14, shadow: 0.35, glass: true },
    liquid:  Object.assign({}, LIQUID_DEFAULTS),
    solid:   { radius: 24, border_alpha: 0.16, shadow: 0.35, glass: false }
};

// Fixed colours for the Solid style (independent of the wallpaper / Matugen): background, border, text, accent
var SOLID_PRESETS = {
    "AMOLED":    { bg: "#000000", border_color: "#3a3a3a", border_alpha: 0.7, fg: "#ffffff", accent: "#8ab4ff" },
    "Dark grey": { bg: "#1e1f24", border_color: "#4a4d57", border_alpha: 0.6, fg: "#e8e9ee", accent: "#8ab4ff" },
    "Nord":      { bg: "#2e3440", border_color: "#4c566a", border_alpha: 0.8, fg: "#eceff4", accent: "#88c0d0" },
    "Gruvbox":   { bg: "#282828", border_color: "#504945", border_alpha: 0.9, fg: "#ebdbb2", accent: "#fabd2f" },
    "Light":     { bg: "#f4f4f6", border_color: "#c9cad2", border_alpha: 0.9, fg: "#1a1a1f", accent: "#2f6bff" },
    // follows the colours of the Serpantinum shell live (only offered when its colour file exists, see ThemeStore.shellColors)
    "Serpantinum": { bg: "shell:mantle", border_color: "shell:surface2", border_alpha: 1.0, fg: "shell:text", accent: "shell:blue" }
};
// the built-in presets of a glass style (Frosted has none)
function presetsFor(mode) { return mode === "liquid" ? LIQUID_PRESETS : (mode === "solid" ? SOLID_PRESETS : {}); }

var XMAS_MODES = [["auto", "Auto"], ["on", "On"], ["off", "Off"]];
var BUILDER_DEFAULT = { glass: "frosted", opacity: 0.78, liveCapture: false, splash: true, christmasMode: "auto", neutralSurfaces: true,
                        themeEnabled: true, themeSource: "auto", themeFile: "", themeMode: "dark", themeScheme: "scheme-tonal-spot" };
var SCHEMES = [["scheme-tonal-spot", "Tonal Spot"], ["scheme-vibrant", "Vibrant"], ["scheme-expressive", "Expressive"], ["scheme-content", "Content"],
               ["scheme-monochrome", "Monochrome"], ["scheme-fidelity", "Fidelity"], ["scheme-fruit-salad", "Fruit Salad"],
               ["scheme-neutral", "Neutral"], ["scheme-rainbow", "Rainbow"]];

function styleDefaults() {
    var d = {};
    for (var i = 0; i < STYLE_PROPS.length; i++) d[STYLE_PROPS[i].key] = STYLE_PROPS[i].def;
    return d;
}
function resolveStyle(partial, typeDefaults) {
    var d = styleDefaults(), k, mode = (partial && partial.mode) || (typeDefaults && typeDefaults.mode) || d.mode;
    if (mode === "liquid") for (k in LIQUID_DEFAULTS) d[k] = LIQUID_DEFAULTS[k];     // per-mode defaults for missing keys
    if (typeDefaults && mode !== "liquid") for (k in typeDefaults) d[k] = typeDefaults[k];   // type tweaks are for the frosted look
    if (partial) for (k in partial) d[k] = partial[k];
    return d;
}
function hexRgb(h) {
    h = String(h || "#ffffff").replace("#", "");
    return [parseInt(h.substr(0, 2), 16) / 255, parseInt(h.substr(2, 2), 16) / 255, parseInt(h.substr(4, 2), 16) / 255];
}
