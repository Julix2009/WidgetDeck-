.pragma library
// Built-in widget types. A type = label + default size + editable props + QML file.
// User types live in ~/.config/widgetdeck/widgets/<name>/{widget.json,Widget.qml} (see README) and are
// merged in by Store.qml with the same shape.
//
// prop kinds: text | bool | int | range | choice | color | font
// prop flags for the builder: simple: true = also shown in the simple mode; design: true = a choice shown as preview tiles
// prop flag group: where the builder shows the setting: "look" (tab Style, right below the design), "content" (what is shown), "behaviour",
//   "data" (source, interval) or "test" (demo and test switches, folded); see groupOf(). Without it: "content", a key debug_... is "test"
// prop flag live: true (text only) = the value is applied on every keystroke; without it a text prop is applied on Enter / when the
//   field loses focus, so half-typed values (a command, a ping target, coordinates) never reach a Feed
// prop flag when: the option is only shown while another option has a certain value: { key: "design", is: "flower" },
//   { key: "design", in: [values] } or { key: "design", not: "digital" } (a value or a list), or a list of them (all have to fit); see whenOk() below
// type field freeForms: [values of the design prop] = designs without a glass card (free shapes on the wallpaper); they get the option design_glass
// type field fits: true, or a condition like `when` = designs that size themselves to the box: "Widget scale" scales their box, too (boxFactor below)
// type field grows: the same for "Thickness": every step makes the box 15 % bigger, and the digits with it
// type field designSizes: { <design>: { small: [w, h], large: [w, h] } } = sizes that differ from `sizes` for one design
// prop flag shared: true = the value is the same for every instance of the type (setting it on one sets it on all; a new instance takes it over):
//   for widgets that show ONE shared thing (the focus timer)

var TYPES = {
    clock: {
        label: "Clock", desc: "Clock with date in several styles: digital, analogue, minimal, Material, flower, poster and more", icon: "clock", size: [380, 190], file: "ClockWidget.qml",
        freeForms: ["flower", "poster", "card", "stacked", "ring", "pixel"],
        fits: true,
        grows: { key: "design", not: ["flower", "ring", "hands", "material_hands"] },
        props: [
            { key: "design", group: "look", design: true, label: "Clock style", kind: "choice", def: "digital", options: [["digital", "Digital"], ["flower", "Flower (analogue)"], ["poster", "Poster"], ["card", "Greeting card"], ["stacked", "Stacked"], ["ring", "Day ring"], ["pixel", "Pixel"], ["split", "Two-tone"], ["chip", "Date chip"], ["hands", "Bare hands"], ["minimal", "Minimal"], ["material", "Material"], ["material_hands", "Material hands"]] },
            { key: "design_glass", group: "look", simple: true, label: "Glass behind the design", kind: "bool", def: false },
            { key: "thickness", group: "look", simple: true, label: "Thickness (0 = normal)", kind: "range", def: 0, min: -5, max: 5, step: 1 },
            { key: "time_scale", group: "look", simple: true, label: "Time size", kind: "range", def: 3.6, min: 1.5, max: 7, step: 0.1, when: { key: "design", is: "digital" } },
            { key: "align", group: "look", simple: true, label: "Alignment", kind: "choice", def: "start", options: [["start", "Left"], ["center", "Centre"], ["end", "Right"]], when: { key: "design", is: "digital" } },
            { key: "petals", group: "look", label: "Petals (flower)", kind: "int", def: 10, min: 5, max: 16, step: 1, when: { key: "design", is: "flower" } },
            { key: "spin", group: "look", label: "Flower turns slowly", kind: "bool", def: false, when: { key: "design", is: "flower" } },
            { key: "show_date", group: "content", simple: true, label: "Show date", kind: "bool", def: true, when: { key: "design", not: ["hands", "minimal", "material", "material_hands"] } },
            { key: "show_seconds", group: "content", simple: true, label: "Seconds (hand / blinking colon)", kind: "bool", def: true, when: { key: "design", in: ["flower", "pixel", "chip", "hands", "minimal", "material_hands"] } },
            { live: true, key: "time_pattern", group: "content", label: "Time format (empty = automatic)", kind: "text", def: "", when: { key: "design", is: "digital" } },
            { live: true, key: "date_pattern", group: "content", label: "Date format (empty = automatic)", kind: "text", def: "", when: { key: "design", in: ["digital", "chip", "split"] } }
        ]
    },
    sysmon: {
        label: "CPU & RAM", desc: "Processor and memory load", icon: "cpu", size: [380, 190], file: "SysmonWidget.qml",
        props: [
            { key: "design", group: "look", design: true, simple: true, label: "Display", kind: "choice", def: "rings", options: [["rings", "Rings"], ["bars", "Bars"]] },
            { key: "show_cpu", group: "content", simple: true, label: "Show CPU", kind: "bool", def: true },
            { key: "show_ram", group: "content", simple: true, label: "Show RAM", kind: "bool", def: true },
            { key: "poll_s", group: "data", label: "Poll interval (seconds)", kind: "range", def: 1, min: 0.25, max: 5, step: 0.25 }
        ]
    },
    music: {
        label: "Music", desc: "Current track (MPRIS) with cover", icon: "music", size: [460, 180], file: "MusicWidget.qml",
        sizes: { small: [380, 160], large: [460, 180] },
        freeForms: ["poster", "disc", "minimal", "cassette"],
        fits: { key: "design", in: ["poster", "disc", "minimal", "cassette"] },
        designSizes: { turntable: { small: [300, 340], large: [580, 260] }, poster: { small: [240, 360], large: [320, 480] }, disc: { small: [220, 260], large: [320, 380] },
                     minimal: { small: [420, 170], large: [640, 230] }, cassette: { small: [340, 220], large: [480, 310] }, pill: { small: [320, 90], large: [440, 120] } },
        props: [
            { key: "design", group: "look", design: true, label: "Style", kind: "choice", def: "normal", options: [["normal", "Normal"], ["turntable", "Turntable"], ["poster", "Poster"], ["disc", "Spinning disc"], ["minimal", "Typography"], ["cassette", "Cassette"], ["pill", "Capsule"]] },
            { key: "design_glass", group: "look", simple: true, label: "Glass behind the design", kind: "bool", def: false },
            { key: "cover_colors", group: "look", simple: true, label: "Colours from the album cover", kind: "bool", def: false, when: { key: "design", not: "turntable" } },
            { key: "vinyl_color", group: "look", label: "Vinyl colour", kind: "choice", def: "black", options: [["black", "Black"], ["cover", "From the cover"]], when: { key: "design", is: "turntable" } },
            { key: "rpm", group: "look", label: "Speed (RPM)", kind: "choice", def: "33", options: [["33", "33 RPM"], ["45", "45 RPM"]], when: { key: "design", is: "turntable" } },
            { key: "arm_follows", group: "look", label: "Tonearm follows the progress", kind: "bool", def: true, when: { key: "design", is: "turntable" } },
            { key: "glare", group: "look", label: "Light reflection", kind: "bool", def: true, when: { key: "design", is: "turntable" } },
            { key: "show_cover", group: "content", label: "Show cover", kind: "bool", def: true, when: { key: "design", is: "normal" } },
            { key: "show_controls", group: "content", simple: true, label: "Show controls", kind: "bool", def: true, when: { key: "design", not: ["turntable", "pill"] } },
            { key: "show_progress", group: "content", simple: true, label: "Progress bar", kind: "bool", def: true, when: { key: "design", in: ["normal", "poster", "minimal", "cassette", "pill"] } },
            { key: "anim_enabled", group: "behaviour", label: "Track change animation", kind: "bool", def: true, when: { key: "design", in: ["normal", "turntable"] } },
            { key: "anim_style", group: "behaviour", label: "Animation style", kind: "choice", def: "slide", options: [["crossfade", "Crossfade"], ["slide", "Slide"], ["zoom", "Zoom"]], when: [{ key: "anim_enabled", is: "true" }, { key: "design", in: ["normal", "turntable"] }] },
            { key: "anim_duration", group: "behaviour", label: "Duration (ms)", kind: "range", def: 440, min: 200, max: 900, step: 10, when: [{ key: "anim_enabled", is: "true" }, { key: "design", in: ["normal", "turntable"] }] },
            { key: "anim_zoom", group: "behaviour", label: "Zoom strength", kind: "range", def: 0.06, min: 0, max: 0.2, step: 0.01, when: [{ key: "anim_enabled", is: "true" }, { key: "anim_style", is: "zoom" }, { key: "design", in: ["normal", "turntable"] }] },
            { key: "player", group: "data", label: "Player (empty = automatic)", kind: "text", def: "" }
        ]
    },
    netmon: {
        label: "Network", desc: "Live download / upload, 60 s curve, Wi-Fi, signal, ping", icon: "wifi", size: [440, 250], file: "NetMonWidget.qml",
        props: [
            { key: "color_down", group: "look", label: "Colour: download (number and curve)", kind: "color", def: "theme:primary" },
            { key: "color_up", group: "look", label: "Colour: upload (number and curve)", kind: "color", def: "theme:tertiary" },
            { key: "color_signal", group: "look", label: "Colour: Wi-Fi icon and bars", kind: "color", def: "theme:primary" },
            { key: "color_ping", group: "look", label: "Colour: ping", kind: "color", def: "theme:on_surface" },
            { key: "color_error", group: "look", label: "Colour: no connection / ping too high", kind: "color", def: "theme:error" },
            { key: "show_curve", group: "content", simple: true, label: "Curve of the last 60 s", kind: "bool", def: true },
            { key: "ping_target", group: "data", simple: true, label: "Ping target", kind: "text", def: "1.1.1.1" }
        ]
    },
    thermals: {
        label: "Temperatures", desc: "CPU, GPU, SSD and fans from hwmon", icon: "thermometer", size: [440, 270], file: "ThermalsWidget.qml",
        props: [
            { key: "design", group: "look", design: true, simple: true, label: "Display", kind: "choice", def: "rings", options: [["rings", "Rings"], ["bars", "Bars"]] },
            { key: "show_fans", group: "content", simple: true, label: "Show fans", kind: "bool", def: true },
            { key: "warn_at", group: "behaviour", simple: true, label: "Warning threshold (°C)", kind: "int", def: 80, min: 30, max: 110, step: 1 }
        ]
    },
    sysstatus: {
        label: "Uptime", desc: "Uptime, kernel and failed systemd services", icon: "hourglass", size: [380, 200], file: "SysStatusWidget.qml",
        props: [
            { key: "show_kernel", group: "content", simple: true, label: "Show kernel version", kind: "bool", def: true },
            { key: "poll_s", group: "data", label: "Poll interval (seconds)", kind: "int", def: 30, min: 5, max: 600, step: 5 }
        ]
    },
    disks: {
        label: "Drives", desc: "How full your drives are, as bars or rings (df)", icon: "drive", size: [380, 240], file: "DisksWidget.qml",
        props: [
            { key: "design", group: "look", design: true, simple: true, label: "Display", kind: "choice", def: "bars", options: [["bars", "Bars"], ["rings", "Rings"]] },
            { key: "show_network", group: "content", simple: true, label: "Network and cloud drives", kind: "bool", def: false },
            { key: "hide", group: "content", label: "Hide mount points (comma-separated)", kind: "text", def: "/boot, /efi" },
            { key: "warn_at", group: "behaviour", simple: true, label: "Warning from (percent full)", kind: "int", def: 90, min: 50, max: 100, step: 1 },
            { key: "poll_s", group: "data", label: "Poll interval (seconds)", kind: "int", def: 60, min: 10, max: 3600, step: 10 }
        ]
    },
    command: {
        label: "Own command", desc: "Shows the output of a shell command and runs it again every few seconds; a click runs it at once", icon: "terminal", size: [420, 200], file: "CommandWidget.qml",
        props: [
            { key: "text_scale", group: "look", label: "Text size", kind: "range", def: 0.9, min: 0.5, max: 3, step: 0.05 },
            { key: "mono", group: "look", label: "Monospace font", kind: "bool", def: true },
            { key: "wrap", group: "look", label: "Wrap long lines", kind: "bool", def: false },
            { key: "command", group: "content", simple: true, label: "Command (sh -c)", kind: "text", def: "" },
            { live: true, key: "title", group: "content", simple: true, label: "Title", kind: "text", def: "" },
            { key: "poll_s", group: "data", simple: true, label: "Run every (seconds)", kind: "int", def: 60, min: 1, max: 86400, step: 1 }
        ]
    },
    fastfetch: {
        label: "System", desc: "fastfetch-style overview: system, kernel, uptime, packages, CPU, GPU, memory, disk (needs fastfetch)", icon: "cpu", size: [560, 330], file: "FastfetchWidget.qml",
        props: [
            { key: "show_logo", group: "content", simple: true, label: "Show logo", kind: "bool", def: true },
            { key: "show_title", group: "content", label: "Show user@host", kind: "bool", def: true },
            { key: "show_hardware", group: "content", simple: true, label: "Show hardware (device, CPU, GPU)", kind: "bool", def: true },
            { key: "show_software", group: "content", simple: true, label: "Show software (packages, shell, WM)", kind: "bool", def: true },
            { key: "show_colors", group: "content", label: "Show colour blocks", kind: "bool", def: true },
            { key: "poll_s", group: "data", label: "Poll interval (seconds)", kind: "int", def: 60, min: 10, max: 600, step: 10 }
        ]
    },
    lyrics: {
        label: "Lyrics", desc: "Synchronised lyrics of the playing song, the line being sung is highlighted (LRCLIB, needs a player with MPRIS)", icon: "music", size: [520, 300], file: "LyricsWidget.qml",
        style: { bg_alpha: 0.35 },
        freeForms: ["kinetic"],
        fits: { key: "design", is: "kinetic" },
        designSizes: { lines: { small: [380, 220], large: [520, 300] }, kinetic: { small: [900, 420], large: [1600, 640] } },
        props: [
            { key: "design", group: "look", design: true, label: "Style", kind: "choice", def: "lines", options: [["lines", "Lines"], ["kinetic", "Word art"]] },
            { key: "design_glass", group: "look", simple: true, label: "Glass behind the design", kind: "bool", def: false, when: { key: "design", is: "kinetic" } },
            { key: "text_scale", group: "look", simple: true, label: "Text size", kind: "range", def: 1.3, min: 0.8, max: 2.4, step: 0.05 },
            { key: "scene", group: "look", simple: true, label: "Scene", kind: "choice", def: "mix", options: [["mix", "Mixed"], ["row", "Camera move"], ["stack", "Rolling"], ["build", "Line builds up"], ["flip", "Flipping words"], ["wave", "Wave"], ["poster", "Word poster"], ["wheel", "Big wheel"], ["zoom", "Out of the depth"], ["drop", "Falling words"], ["stairs", "Stairs"], ["dash", "Shooting in"], ["swing", "Swinging words"]], when: { key: "design", is: "kinetic" } },
            { key: "colors", group: "look", simple: true, label: "Colours", kind: "choice", def: "wallpaper", options: [["wallpaper", "From the wallpaper"], ["theme", "Accent colour"]], when: { key: "design", is: "kinetic" } },
            { key: "align", group: "look", simple: true, label: "Alignment", kind: "choice", def: "start", options: [["start", "Left"], ["center", "Centre"]], when: { key: "design", is: "lines" } },
            { key: "word_highlight", group: "look", label: "Light up word by word", kind: "bool", def: true, when: { key: "design", is: "lines" } },
            { key: "accent_current", group: "look", label: "Current line in the accent colour", kind: "bool", def: false, when: { key: "design", is: "lines" } },
            { key: "no_glass", group: "look", simple: true, label: "Text only (no glass container)", kind: "bool", def: false, when: { key: "design", is: "lines" } },
            { key: "show_title", group: "content", label: "Show title and artist", kind: "bool", def: false, when: { key: "design", is: "lines" } },
            { key: "title_card", group: "content", simple: true, label: "Title and artist when a song begins", kind: "bool", def: true, when: { key: "design", is: "kinetic" } },
            { key: "clear_stage", group: "behaviour", simple: true, label: "Hide the other widgets while a song runs", kind: "bool", def: true, when: { key: "design", is: "kinetic" } },
            { key: "later", group: "behaviour", simple: true, label: "Lyrics earlier (−) or later (+), seconds", kind: "range", def: 0, min: -1.5, max: 1.5, step: 0.05 },
            { key: "player", group: "data", label: "Player (empty = automatic)", kind: "text", def: "" }
        ]
    },
    airquality: {
        label: "Air", desc: "European AQI, PM2.5, PM10, ozone (Open-Meteo)", icon: "leaf", size: [400, 230], file: "AirQualityWidget.qml",
        props: [
            { key: "lat", group: "data", label: "Latitude (empty = location from the settings)", kind: "text", def: "" },
            { key: "lon", group: "data", label: "Longitude (empty = location from the settings)", kind: "text", def: "" }
        ]
    },
    weather: {
        label: "Weather", desc: "Temperature and conditions, with rain and snow particles on Liquid Glass", icon: "cloud", size: [440, 200], file: "WeatherWidget.qml",
        props: [
            { key: "particles", group: "look", simple: true, label: "Weather particles (Liquid Glass only)", kind: "bool", def: true },
            { key: "particle_density", group: "look", label: "Particle density (max. 40 drops)", kind: "range", def: 1.0, min: 0.1, max: 1.0, step: 0.05, when: { key: "particles", is: "true" } },
            { key: "show_details", group: "content", simple: true, label: "Show details", kind: "bool", def: true },
            { key: "debug_weather", group: "test", label: "Test: force weather", kind: "choice", def: "auto", options: [["auto", "Real weather"], ["rain", "Rain"], ["snow", "Snow"], ["off", "Dry"]] }
        ]
    },
    weathercard: {
        label: "Forecast", desc: "Weather with 3D icons: now, the next hours and days (same data as the weather widget)", icon: "cloud", size: [520, 340], file: "WeatherCardWidget.qml",
        sizes: { small: [380, 220], large: [520, 340] },
        props: [
            { key: "animations", group: "look", simple: true, label: "Animations", kind: "choice", def: "subtle", options: [["off", "Off"], ["subtle", "Subtle"], ["full", "Full"]] },
            { key: "sky_gradient", group: "look", label: "Sky gradient (milk glass only)", kind: "bool", def: true },
            { key: "font", group: "look", label: "Font", kind: "font", def: "" },
            { key: "show_feels", group: "content", simple: true, label: "Show feels-like temperature", kind: "bool", def: false },
            { key: "day_bars", group: "content", simple: true, label: "Temperature bars", kind: "bool", def: true },
            { key: "hours", group: "content", label: "Hours shown (large size)", kind: "int", def: 6, min: 4, max: 8, step: 1 },
            { key: "days", group: "content", label: "Days shown (large size)", kind: "int", def: 3, min: 3, max: 7, step: 1 },
            { key: "debug_weather", group: "test", label: "Test: force weather", kind: "choice", def: "auto", options: [["auto", "Real weather"], ["clear", "Clear"], ["mostly_clear", "Mostly clear"], ["partly", "Partly cloudy"], ["cloudy", "Cloudy"], ["fog", "Fog"], ["drizzle", "Drizzle"], ["rain", "Rain"], ["heavy_rain", "Heavy rain"], ["thunder", "Thunderstorm"], ["snow", "Snow"], ["sleet", "Sleet"], ["hail", "Hail"], ["unknown", "Unknown code"]] },
            { key: "debug_time", group: "test", label: "Test: day / night", kind: "choice", def: "auto", options: [["auto", "Real"], ["day", "Day"], ["night", "Night"]] }
        ]
    },
    f1: {
        label: "Formula 1", desc: "Next race weekend: track outline, countdown, all sessions in local time, last result and standings (unofficial fan widget)", icon: "clock", size: [580, 540], file: "F1Widget.qml",
        freeForms: ["track", "countdown", "lights", "tower", "ticket"],
        fits: { key: "design", in: ["track", "countdown", "lights", "ticket"] },
        sizes: { small: [420, 240], large: [580, 540] },
        props: [
            { key: "design", group: "look", design: true, label: "Design", kind: "choice", def: "classic", options: [["classic", "Classic card"], ["track", "Circuit"], ["countdown", "Big countdown"], ["lights", "Start lights"], ["tower", "Standings tower"], ["ticket", "Race ticket"]] },
            { key: "design_glass", group: "look", simple: true, label: "Glass behind the design", kind: "bool", def: false },
            { key: "draw_in", group: "look", label: "Draw the outline in once", kind: "bool", def: true, when: [{ key: "show_track", is: "true" }, { key: "design", in: ["classic", "track", "ticket"] }] },
            { key: "show_track", group: "content", label: "Track outline", kind: "bool", def: true, when: { key: "design", in: ["classic", "track", "ticket"] } },
            { key: "show_results", group: "content", simple: true, label: "Show last result", kind: "bool", def: true, when: { key: "design", is: "classic" } },
            { key: "show_standings", group: "content", simple: true, label: "Show driver standings", kind: "bool", def: true, when: { key: "design", is: "classic" } },
            { key: "standings", group: "content", label: "Standings places (large size)", kind: "int", def: 3, min: 3, max: 10, step: 1, when: { key: "design", in: ["classic", "tower"] } },
            { key: "time_format", group: "content", label: "Time format", kind: "choice", def: "auto", options: [["auto", "From system"], ["24h", "24 h"], ["12h", "12 h"]] },
            { key: "reminder", group: "behaviour", simple: true, label: "Remind me before sessions", kind: "bool", def: false },
            { key: "rem_practice", group: "behaviour", label: "Remind: practice", kind: "bool", def: false, when: { key: "reminder", is: "true" } },
            { key: "rem_quali", group: "behaviour", label: "Remind: qualifying", kind: "bool", def: true, when: { key: "reminder", is: "true" } },
            { key: "rem_race", group: "behaviour", label: "Remind: race and sprint", kind: "bool", def: true, when: { key: "reminder", is: "true" } },
            { key: "live_data", group: "data", label: "Live data during a session (OpenF1)", kind: "bool", def: false },
            { key: "debug_scenario", group: "test", label: "Test: weekend", kind: "choice", def: "auto", options: [["auto", "Real data"], ["weekend", "Normal weekend"], ["sprint", "Sprint weekend"], ["running", "Session running"], ["finished", "Race just finished"], ["seasonend", "Season finished"], ["cancelled", "Race cancelled"], ["noresult", "No result yet"]] },
            { key: "debug_circuit", group: "test", label: "Test: circuit", kind: "choice", def: "auto", options: [["auto", "Real circuit"], ["albert_park", "Albert Park Circuit"],["shanghai", "Shanghai International Circuit"],["suzuka", "Suzuka International Racing Course"],["miami", "Miami International Autodrome"],["villeneuve", "Circuit Gilles-Villeneuve"],["monaco", "Circuit de Monaco"],["catalunya", "Circuit de Barcelona-Catalunya"],["red_bull_ring", "Red Bull Ring"],["silverstone", "Silverstone Circuit"],["spa", "Circuit de Spa-Francorchamps"],["hungaroring", "Hungaroring"],["zandvoort", "Circuit Zandvoort"],["monza", "Autodromo Nazionale Monza"],["madring", "Circuito de Madring"],["baku", "Baku City Circuit"],["sepang", "Sepang International Circuit"],["marina_bay", "Marina Bay Street Circuit"],["americas", "Circuit of the Americas"],["rodriguez", "Autódromo Hermanos Rodríguez"],["interlagos", "Autódromo José Carlos Pace - Interlagos"],["vegas", "Las Vegas Street Circuit"],["losail", "Losail International Circuit"],["yas_marina", "Yas Marina Circuit"],["bahrain", "Bahrain International Circuit"],["jeddah", "Jeddah Corniche Circuit"],["imola", "Autodromo Enzo e Dino Ferrari"],["mugello", "Autodromo Internazionale del Mugello"],["nurburgring", "Nürburgring"],["hockenheimring", "Hockenheimring"],["ricard", "Circuit Paul Ricard"],["magny_cours", "Circuit de Nevers Magny-Cours"],["istanbul", "Intercity Istanbul Park"],["portimao", "Autódromo Internacional do Algarve"],["estoril", "Autódromo do Estoril"],["sochi", "Sochi Autodrom"],["indianapolis", "Indianapolis Motor Speedway"],["galvez", "Autódromo Oscar y Juan Gálvez"],["kyalami", "Kyalami Grand Prix Circuit"],["watkins_glen", "Watkins Glen International"],["jacarepagua", "Autódromo Internacional Nelson Piquet"]] }
        ]
    },
    focustimer: {
        label: "Timer", desc: "Pomodoro: focus and break phases with a ring, sessions today (one timer for all instances and monitors)", icon: "hourglass", size: [300, 380], file: "FocusTimerWidget.qml",
        sizes: { small: [200, 200], large: [300, 380] },
        props: [
            { key: "focus_min", group: "content", simple: true, label: "Focus (minutes)", kind: "int", def: 25, min: 1, max: 180, step: 1, shared: true },
            { key: "short_min", group: "content", simple: true, label: "Short break (minutes)", kind: "int", def: 5, min: 1, max: 60, step: 1, shared: true },
            { key: "long_min", group: "content", label: "Long break (minutes)", kind: "int", def: 15, min: 1, max: 120, step: 1, shared: true },
            { key: "cycles", group: "content", label: "Focus sessions before the long break", kind: "int", def: 4, min: 1, max: 12, step: 1, shared: true },
            { key: "auto_next", group: "behaviour", label: "Start the next phase automatically", kind: "bool", def: false, shared: true },
            { key: "sound", group: "behaviour", simple: true, label: "Sound at the end of a phase", kind: "bool", def: true, shared: true },
            { key: "volume", group: "behaviour", label: "Volume", kind: "range", def: 70, min: 0, max: 100, step: 5, shared: true, when: { key: "sound", is: "true" } },
            { key: "notify", group: "behaviour", label: "Notification at the end of a phase", kind: "bool", def: true, shared: true },
            { key: "focus_mode", group: "behaviour", label: "Pause notifications during focus", kind: "bool", def: false, shared: true },
            { key: "debug_fast", group: "test", label: "Test: phases of seconds", kind: "bool", def: false, shared: true }
        ]
    },
    timetable: {
        label: "Timetable", desc: "Your WebUntis timetable (Untis Mobile access): now / next lesson, day and week", icon: "calendar", size: [380, 220], file: "TimetableWidget.qml",
        sizes: { small: [380, 220], large: [640, 460] },
        props: [
            { key: "default_view", group: "content", simple: true, label: "View (large size)", kind: "choice", def: "today", options: [["today", "Today"], ["tomorrow", "Tomorrow"], ["week", "Week"]] },
            { key: "group", group: "content", label: "My group (empty = all)", kind: "text", def: "" },
            { key: "show_room", group: "content", simple: true, label: "Show room", kind: "bool", def: true },
            { key: "show_teacher", group: "content", simple: true, label: "Show teacher", kind: "bool", def: true },
            { key: "source", group: "data", label: "Data source", kind: "choice", def: "auto", options: [["auto", "Untis Mobile"], ["demo", "Demo (invented lessons)"], ["demo-holiday", "Demo (holidays)"]] }
        ]
    },
    github: {
        label: "GitHub activity", desc: "Your GitHub contribution calendar with totals and streak", icon: "branch", size: [820, 230], file: "GithubWidget.qml",
        sizes: { small: [420, 200], large: [820, 230] },
        props: [
            { key: "colors", group: "look", simple: true, label: "Colours", kind: "choice", def: "green", options: [["green", "GitHub green"], ["accent", "Accent colour"]] },
            { key: "show_totals", group: "content", simple: true, label: "Show total and streak", kind: "bool", def: true },
            { key: "show_legend", group: "content", label: "Show legend and user name", kind: "bool", def: true }
        ]
    },
    schoolprogress: {
        label: "Progress", desc: "How much of the school day or the school week is over, in percent (counts the lessons of the timetable)", icon: "calendar", size: [200, 200], file: "SchoolProgressWidget.qml",
        props: [
            { key: "period", group: "content", simple: true, label: "Show", kind: "choice", def: "week", options: [["week", "School week"], ["day", "School day"]] },
            { key: "show_count", group: "content", simple: true, label: "Show the lessons (e.g. 5 of 30)", kind: "bool", def: true },
            { key: "group", group: "content", label: "My group (empty = all)", kind: "text", def: "" }
        ]
    },
    todo: {
        label: "To-do", desc: "A task list on the desktop: type, tick off, remove (one list everywhere)", icon: "check", size: [360, 380], file: "TodoWidget.qml",
        sizes: { small: [280, 240], large: [360, 380] },
        props: [
            { key: "text_scale", group: "look", simple: true, label: "Text size", kind: "range", def: 1.0, min: 0.8, max: 1.8, step: 0.05 },
            { key: "show_done", group: "content", simple: true, label: "Show done tasks", kind: "bool", def: true }
        ]
    },
    quickapps: {
        label: "Quick apps", desc: "Start up to six programs with one click; the size follows the number of apps", icon: "grid", size: [240, 160], file: "QuickAppsWidget.qml",
        props: [
            { key: "icon_color", group: "look", simple: true, label: "Header icon colour", kind: "color", def: "theme:primary" },
            { key: "show_title", group: "content", simple: true, label: "Title in the header", kind: "bool", def: true },
            { key: "show_names", group: "content", simple: true, label: "Names under the icons", kind: "bool", def: true }
        ]
    },
    visualizer: {
        label: "Visualizer", desc: "Audio-reactive bars (cava)", icon: "bars", size: [460, 150], file: "VisualizerWidget.qml",
        style: { bg_alpha: 0.45 },
        props: [
            { key: "design", group: "look", design: true, simple: true, label: "Display", kind: "choice", def: "bars", options: [["bars", "Bars"], ["mirror", "Mirrored"], ["line", "Line"], ["circle", "Circle"]] },
            { key: "bars", group: "look", simple: true, label: "Number of bars", kind: "int", def: 32, min: 6, max: 96, step: 1 },
            { key: "gap", group: "look", label: "Spacing", kind: "range", def: 0.35, min: 0.05, max: 0.8, step: 0.01, when: { key: "design", not: "line" } },
            { key: "gradient", group: "look", simple: true, label: "Gradient", kind: "bool", def: true, when: { key: "design", not: "line" } },
            { key: "color2", group: "look", label: "Second colour (gradient)", kind: "color", def: "theme:secondary", when: [{ key: "gradient", is: "true" }, { key: "design", not: "line" }] },
            { key: "fps", group: "behaviour", label: "Smoothness (frames per second)", kind: "choice", def: "30", options: [["20", "20 (lowest CPU)"], ["30", "30 (default)"], ["45", "45 (smoother)"], ["60", "60 (smoothest)"]] },
            { key: "source", group: "data", label: "Audio source (auto = default)", kind: "text", def: "auto" }
        ]
    }
};

function propDefaults(type, extra) {
    var t = (extra && extra[type]) || TYPES[type] || null, d = {};
    if (t) for (var i = 0; i < t.props.length; i++) d[t.props[i].key] = t.props[i].def;
    return d;
}
function resolveProps(type, partial, extra) {
    var d = propDefaults(type, extra);
    if (partial) for (var k in partial) d[k] = partial[k];
    return d;
}
// is an option shown? w = its `when` (may be missing), get(key) = the current value of another option
var GROUPS = ["look", "content", "behaviour", "data", "test"];
function groupOf(p) { return GROUPS.indexOf(p.group) >= 0 ? p.group : (/^debug_/.test(p.key) ? "test" : "content"); }

// how much bigger the box of a widget is because of "Widget scale" and "Thickness" (1 = not at all). Store.followBoxes() keeps the stored size in step.
function boxFactor(t, props, style) {
    var get = function (k) { return props[k]; }, on = function (c) { return c === true || (!!c && whenOk(c, get)); };
    return (t && on(t.fits) ? Math.max(0.4, Math.min(3, Number(style.ui_scale) || 1)) : 1)
         * (t && on(t.grows) ? 1 + 0.15 * Math.max(0, Math.min(5, Number(props.thickness) || 0)) : 1);
}
function whenOk(w, get) {
    if (!w) return true;
    if (w.key === undefined && w.length !== undefined) {           // a list (not Array.isArray: in a delegate's modelData it is a QML sequence)
        for (var i = 0; i < w.length; i++) if (!whenOk(w[i], get)) return false;
        return true;
    }
    var v = String(get(w.key)), has = function (l) { return [].concat(l).map(String).indexOf(v) >= 0; };
    if (w.is !== undefined) return has(w.is);
    if (w.in !== undefined) return has(w.in);
    return w.not === undefined || !has(w.not);
}
