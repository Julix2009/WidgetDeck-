# Widgets im Detail

[Zurück zur README](../README.md)

Alle Widgets liegen auf demselben Glas-Panel. Frosted Glass (Milchglas), Liquid Glass und der undurchsichtige Stil *Deckend* (mit festen Paletten *AMOLED*, *Dunkelgrau*, *Nord*, *Gruvbox*, *Hell*, bei installierter Shell Serpantinum auch *Serpantinum* mit deren Farben) gelten also für jedes Widget gleich, Raster, Einrasten und mehrere Monitore ebenso. Die Einstellungen eines Widgets stehen im Builder rechts im Eigenschaften-Panel: unter *Stil* das Design mit seinen Optionen, *Text & Farben* und die *Box* mit dem Glas, unter *Inhalt* die *Anzeige*, das *Verhalten* und die *Daten*, unter *Layout* Position, Größe und Monitor. Der einfache Modus zeigt die wichtigsten davon untereinander. Die Spalte „Schlüssel“ ist der Name, den `widgetdeck ipc setProp <id> <schlüssel> <json>` erwartet.

Widgets mit zwei Größen haben im Builder die Knöpfe *Klein* und *Groß*. Das Aussehen eines Widgets (Glas-Stil, Regler, Farben) lässt sich mit *Stil kopieren* und *Stil einfügen* auf andere übertragen. Bei Liquid Glass gibt es außerdem die optionale *Kantenlinse* (*Linsenstärke*, *Kantenbiegung*, *Regenbogensaum*, *Linsen-Tönung*) und die Presets *Kristall* und *Wassertropfen*; bei Linsenstärke 0 bleibt alles wie zuvor. Alle anderen haben eine Standardgröße, die du über Breite und Höhe frei ändern kannst.

Inhalt: [Uhr](#uhr--datum) · [CPU & RAM](#cpu--ram) · [Netzwerk](#netzwerk) · [Temperaturen](#temperaturen--lüfter) · [Uptime](#uptime--status) · [Luftqualität](#luftqualität) · [Wetter](#wetter) · [Wetter-Karte](#wetter-karte) · [Formel 1](#formel-1-inoffiziell) · [Fokus-Timer](#fokus-timer) · [To-do](#to-do) · [Schnellzugriff](#schnellzugriff) · [Musik](#musik) · [Stundenplan](#stundenplan-webuntis--untis-mobile) · [Schulfortschritt](#schulfortschritt) · [Songtext](#songtext) · [System-Info](#system-info-fastfetch) · [Visualizer](#musik-visualizer) · [Laufwerke](#laufwerke) · [Eigener Befehl](#eigener-befehl)

## Uhr & Datum

*Uhr mit Datum in dreizehn Stilen.* Größe: Standard 380×190 (logische Pixel, Breite × Höhe); die Stile passen sich an die Größe an, runde Stile am besten quadratisch ziehen.

**Uhr-Stile** (Einstellung „Uhr-Stil“): *Digital* (Glaskarte wie bisher), *Blüte* (analoge Uhr mit gewelltem Rand, Stundenpunkten und Datum), *Poster* (riesige Uhrzeit und Datum nebeneinander), *Grußkarte* (Linie, Begrüßung nach Tageszeit, Wochentag, Datum, Uhrzeit, Linie), *Gestapelt* (Stunden über Minuten in zwei Farben), *Tagesring* (Anteil des vergangenen Tages als Ring mit leuchtendem Punkt) und *Pixel* (Punktmatrix-Ziffern). Von diesen stehen alle außer *Digital* ohne Glas-Behälter frei auf dem Wallpaper; mit „Glas hinter dem Uhr-Stil“ kommt die Glaskarte zurück.

Immer auf der Glaskarte (wie *Digital*) sitzen: *Zweifarbig* (Stunden in der Akzentfarbe, Datum darunter), *Datums-Chip* (Uhrzeit mit Datum daneben), *Nur Zeiger* (analog ohne Zifferblatt), *Minimal* (nur die Uhrzeit), *Material* (dicke runde Ziffern, Stunden über Minuten, Farben über Kreuz) und *Material-Zeiger* (zwei kurze Zeiger, die Sekunden als wandernder Punkt).

**Stärke:** Der Regler geht von −5 (dünn) bis 5 (sehr dick) und wirkt auf die Ziffern, bei *Pixel* auf die Punkte und bei den Zeiger-Uhren auf die Zeiger. Ab 1 werden die Ziffern mit jeder Stufe 15 % größer und nehmen die dickste Schriftstärke; ihre Form bleibt, und die Box wächst automatisch mit. Ins Minus geht es auch mit einer Schrift, die nur eine Strichstärke ist (z. B. „Inter ExtraBold“): dann wird ihre Familie („Inter“) dünner verwendet.

Ein leeres Zeit- oder Datumsformat bedeutet „automatisch“. Das Widget braucht keine Zusatzpakete und keinen Netzwerkzugriff.

<details>
<summary>Alle Einstellungen</summary>

| Einstellung | Schlüssel | Standard | Werte |
|---|---|---|---|
| Zeitformat (leer = automatisch) | `time_pattern` | leer | Text |
| Datumsformat (leer = automatisch) | `date_pattern` | leer | Text |
| Datum anzeigen | `show_date` | an | an / aus |
| Design | `design` | Digital | Digital / Blüte / Poster / Grußkarte / Gestapelt / Tagesring / Pixel / Zweifarbig / Datums-Chip / Nur Zeiger / Minimal / Material / Material-Zeiger |
| Glas hinter dem Design | `design_glass` | aus | an / aus |
| Sekunden (Zeiger / blinkender Doppelpunkt) | `show_seconds` | an | an / aus |
| Stärke von Ziffern, Punkten und Zeigern (0 = normal) | `thickness` | 0 | -5 – 5 |
| Blütenblätter | `petals` | 10 | 5 – 16 |
| Blüte dreht sich langsam | `spin` | aus | an / aus |
| Größe der Uhrzeit | `time_scale` | 3.6 | 1.5 – 7 |
| Ausrichtung | `align` | Links | Links / Mitte / Rechts |

</details>

## CPU & RAM

*Auslastung von Prozessor und Arbeitsspeicher.* Größe: Standard 380×190 (logische Pixel, Breite × Höhe).

Zeigt Auslastung von Prozessor und Arbeitsspeicher als Ringe oder Balken. Keine Netzwerkzugriffe, keine Zusatzpakete.

<details>
<summary>Alle Einstellungen</summary>

| Einstellung | Schlüssel | Standard | Werte |
|---|---|---|---|
| Darstellung | `design` | Ringe | Ringe / Balken |
| CPU anzeigen | `show_cpu` | an | an / aus |
| RAM anzeigen | `show_ram` | an | an / aus |
| Abfrage (Sekunden) | `poll_s` | 1 | 0.25 – 5 |

</details>

## Netzwerk

*Download / Upload live, 60-s-Kurve, WLAN, Signal, Ping.* Größe: Standard 440×250 (logische Pixel, Breite × Höhe).

Download und Upload live mit einer Kurve der letzten 60 Sekunden, WLAN-Name und Signal sowie die Ping-Zeit.

* **Datenquellen:** `ip` (iproute2) für die Raten, `ping` (iputils) alle 3 Sekunden zum Ping-Ziel, `nmcli` (NetworkManager, optional) alle 5 Sekunden für WLAN-Name und Signal.
* **Netzwerkzugriff:** Das Widget schickt standardmäßig ein ICMP-Echo an `1.1.1.1`. Das Ziel ist in den Einstellungen änderbar, zum Beispiel auf deinen Router.
* Ohne NetworkManager zeigt das Widget „Wi-Fi“ ohne Namen.

<details>
<summary>Alle Einstellungen</summary>

| Einstellung | Schlüssel | Standard | Werte |
|---|---|---|---|
| Ping-Ziel | `ping_target` | 1.1.1.1 | Text |
| Kurve der letzten 60 s | `show_curve` | an | an / aus |

</details>

## Temperaturen & Lüfter

*CPU, GPU, SSD und Lüfter aus hwmon.* Größe: Standard 440×270 (logische Pixel, Breite × Höhe).

Liest Sensoren aus `/sys/class/hwmon`: CPU (`coretemp`, `k10temp`), GPU (`amdgpu`, `i915`, `xe`, `nouveau`, sonst `nvidia-smi`), SSD und Lüfter. Fehlende Sensoren werden ausgelassen, das Widget braucht keine Zusatzpakete.

<details>
<summary>Alle Einstellungen</summary>

| Einstellung | Schlüssel | Standard | Werte |
|---|---|---|---|
| Darstellung | `design` | Ringe | Ringe / Balken |
| Warnschwelle (°C) | `warn_at` | 80 | 30 – 110 |
| Lüfter anzeigen | `show_fans` | an | an / aus |

</details>

## Uptime & Status

*Laufzeit, Kernel und fehlgeschlagene systemd-Dienste.* Größe: Standard 380×200 (logische Pixel, Breite × Höhe).

Zeigt Laufzeit, Kernel-Version und die Anzahl fehlgeschlagener systemd-Dienste (System- und Benutzerdienste). Braucht systemd. Das Widget liest nur lokale Systemdaten.

<details>
<summary>Alle Einstellungen</summary>

| Einstellung | Schlüssel | Standard | Werte |
|---|---|---|---|
| Kernel-Version anzeigen | `show_kernel` | an | an / aus |
| Abfrage (Sekunden) | `poll_s` | 30 | 5 – 600 |

</details>

## Luftqualität

*Europäischer AQI, PM2.5, PM10, Ozon (Open-Meteo).* Größe: Standard 400×230 (logische Pixel, Breite × Höhe).

Europäischer AQI mit Stufe (zum Beispiel „Poor“), PM2.5, PM10 und Ozon.

* **Datenquelle:** Open-Meteo Air Quality API (`air-quality-api.open-meteo.com`), ohne Schlüssel. Es werden nur Koordinaten gesendet.
* Alle 30 Minuten, solange das Widget sichtbar ist; der letzte Wert bleibt offline mit Zeitstempel („As of HH:MM“) stehen.
* Ohne eigene Koordinaten gilt der Standort aus den Einstellungen.

<details>
<summary>Alle Einstellungen</summary>

| Einstellung | Schlüssel | Standard | Werte |
|---|---|---|---|
| Breite (leer = Standort aus den Einstellungen) | `lat` | leer | Text |
| Länge (leer = Standort aus den Einstellungen) | `lon` | leer | Text |

</details>

## Wetter

*Temperatur und Wetterlage, Liquid Glass mit Regen- und Schnee-Partikeln.* Größe: Standard 440×200 (logische Pixel, Breite × Höhe).

Temperatur und Wetterlage; auf Liquid Glass optional mit Regen- und Schneepartikeln.

* **Datenquelle:** Open-Meteo (`api.open-meteo.com`), nur Koordinaten. Eine Abfrage alle 10 Minuten für alle Wetter-Widgets und Monitore zusammen (gemeinsamer Zwischenspeicher mit Sperre).
* *Test: Wetter erzwingen* zeigt Regen, Schnee oder trocken ohne echtes Wetter.

<details>
<summary>Alle Einstellungen</summary>

| Einstellung | Schlüssel | Standard | Werte |
|---|---|---|---|
| Details anzeigen | `show_details` | an | an / aus |
| Wetter-Partikel (nur Liquid Glass) | `particles` | an | an / aus |
| Dichte der Partikel (max. 40 Tropfen) | `particle_density` | 1 | 0.1 – 1 |

</details>

## Wetter-Karte

*Wetter mit 3D-Icons: jetzt, die nächsten Stunden und Tage (gleiche Daten wie das Wetter-Widget).* Größe: Klein 380×220, Groß 520×340 (logische Pixel, Breite × Höhe).

![Wetter-Karte: Milchglas und Liquid Glass, groß und klein](images/weather-card.webp)

Ein zweites Wetter-Widget mit 3D-Icon: jetzt, die nächsten 4–8 Stunden und die nächsten 3–7 Tage (große Größe), optional mit Temperaturbalken. Die kleine Größe zeigt Icon, Ort, Temperatur, Höchst- und Tiefstwert und vier Stunden.

* **Datenquelle:** dieselbe wie beim Wetter-Widget (gleiches Skript, gleicher Standort, gleiche Einheiten, eine Abfrage pro 10 Minuten für alle zusammen). Offline steht „As of HH:MM“ mit den letzten Werten da.
* **Icons:** 16 Icon-Sets (Klar, Überwiegend klar und Teils bewölkt je für Tag und Nacht, dazu Bewölkt, Nebel, Nieselregen, Regen, starker Regen, Gewitter, Schnee, Schneeregen, Hagel und „unbekannt“). Es sind eigene 3D-Renderings aus Blender (Cycles), erzeugt von `tools/blender/render.sh` aus einer prozeduralen Szene (`tools/blender/icon_scenes.py`). Die fertigen Bilder liegen im Repository (`qml/widgets/weathercard/icons3d/`); **Blender braucht nur, wer sie neu erzeugen will.**
* **Animationen:** Aus, Dezent (Standard) oder Voll; bei „Aus“ läuft nichts. Beim Darüberfahren dreht sich das Icon zur Maus.
* *Himmel-Verlauf* färbt die Karte nach Wetter und Tageszeit, nur auf Frosted Glass.
* *Test: Wetter erzwingen* und *Test: Tag / Nacht* zeigen jedes Icon ohne echtes Wetter.

<details>
<summary>Alle Einstellungen</summary>

| Einstellung | Schlüssel | Standard | Werte |
|---|---|---|---|
| Angezeigte Stunden (große Größe) | `hours` | 6 | 4 – 8 |
| Angezeigte Tage (große Größe) | `days` | 3 | 3 – 7 |
| Temperaturbalken | `day_bars` | an | an / aus |
| Gefühlte Temperatur anzeigen | `show_feels` | aus | an / aus |
| Himmel-Verlauf (nur Milchglas) | `sky_gradient` | an | an / aus |
| Animationen | `animations` | Dezent | Aus / Dezent / Voll |
| Schriftart | `font` | leer | Schrift |

</details>

## Formel 1 (inoffiziell)

*Nächstes Rennwochenende: Streckenumriss, Countdown, alle Sessions in Ortszeit, letztes Ergebnis und Wertung (inoffizielles Fan-Widget).* Größe: Klein 420×240, Groß 580×540 (logische Pixel, Breite × Höhe).

**Designs** (Einstellung „Design“): *Klassische Karte* wie bisher, dazu *Strecke* (große Streckenzeichnung mit Name und Countdown), *Großer Countdown*, *Startampel* (für jeden Tag näher am Rennen leuchtet eine der fünf Lampen mehr, am Renntag alle, während des Rennens aus), *WM-Turm* (Fahrerwertung wie im Fernsehen, Plätze über „Platzierungen“) und *Renn-Ticket*. Alle außer der Karte stehen ohne Glas-Behälter; mit „Glas hinter dem Design“ kommt er zurück.

![Formel-1-Karte: Milchglas und Liquid Glass, groß und klein (erfundene Demo-Daten)](images/f1-card.webp)

> **Inoffizielles Fan-Widget.** Keine Verbindung zu Formula 1, FIA, Teams oder Fahrern. „Formula 1“, „F1“ und „FIA“ sowie verwandte Marken gehören ihren Inhabern. Es werden keine Logos, Team- oder Fahrerbilder mitgeliefert oder geladen, und es wird nichts von Webseiten gelesen. Der Screenshot zeigt **erfundene Demo-Daten** (die *Test*-Optionen des Widgets).

Zeigt das nächste Rennwochenende: Streckenumriss, Countdown, alle Sessions in deiner Ortszeit (drei Trainings, Qualifying, Rennen; am Sprint-Wochenende Training 1, Sprint-Qualifying, Sprint, Qualifying, Rennen), das letzte Ergebnis (Podium) und die Fahrerwertung (Plätze 3 bis 10 in der großen Größe). Die Landesflagge neben dem Ort ist ein Emoji und erscheint nur mit installierter Emoji-Schrift (zum Beispiel `noto-fonts-emoji`); der Ländername steht immer da.

**Einrichtung:** keine. Widget im Builder hinzufügen, `python` muss installiert sein.

**Datenquellen und Anfragen**

| Quelle | Wofür | Takt |
|---|---|---|
| [Jolpica-F1](https://github.com/jolpica/jolpica-f1) (`api.jolpi.ca`, Nachfolger von Ergast), ohne Schlüssel | Kalender, Ergebnisse, Wertung | Kalender höchstens einmal pro Tag, Ergebnisse und Wertung alle 6 Stunden; bis ein Ergebnis da ist, alle 10 Minuten |
| [OpenF1](https://openf1.org) (`api.openf1.org`) | abgesagte Rennen; optional die Live-Ansicht (Flagge, die ersten Drei) | zusammen mit dem Kalender; Live nur während einer Session und bei sichtbarem Widget |

* Alle Daten holt **ein** gemeinsamer Feed (`qml/widgets/f1/f1.py`, nur Python-Standardbibliothek, nur HTTPS mit Zertifikatsprüfung), nicht pro Widget oder Monitor. Der Zwischenspeicher liegt in `~/.cache/widgetdeck/f1.json` und wird offline weiterverwendet („As of HH:MM“).
* **Rate-Limits:** Nach einem Fehler wird die Quelle 5 Minuten in Ruhe gelassen, bei weiteren Fehlern verdoppelt bis höchstens 2 Stunden. HTTP 429 und `Retry-After` werden befolgt. Im Normalbetrieb sind es wenige Anfragen pro Tag (`widgetdeck-doctor` zeigt die Zahl der letzten 24 Stunden); Jolpica erlaubt laut `NOTICE.md` 4 pro Sekunde und 500 pro Stunde.
* **Lizenzen:** Die Jolpica-F1-Daten stehen unter CC BY-NC-SA 4.0 (nur nicht-kommerzielle Nutzung, Namensnennung; [Bedingungen](https://github.com/jolpica/jolpica-f1/blob/main/TERMS.md)). OpenF1 ist ein inoffizielles Projekt. Einzelheiten stehen in [`NOTICE.md`](../NOTICE.md).
* **Streckenumrisse:** 40 Strecken aus dem MIT-lizenzierten GeoJSON von [bacinger/f1-circuits](https://github.com/bacinger/f1-circuits), mit `tools/f1/build_circuits.py` stark vereinfacht (ohne Namen und Logos). Die fertige Datei liegt im Repository, dafür wird nichts nachgeladen. Fehlt eine Strecke, bleibt der Umriss weg.
* **Zustände:** bevorstehend (Countdown, nächste Session markiert), Session läuft, Rennen beendet, Saison beendet, abgesagt oder verschoben, offline, noch keine Daten (Knopf *Neu laden*).
* **Countdown:** einmal pro Minute, in der letzten Stunde einmal pro Sekunde; nur der Text ändert sich.
* **Live-Ansicht** (standardmäßig aus): zeigt Flaggenstatus und die ersten Drei von OpenF1. Verlangt OpenF1 für Echtzeitdaten eine Anmeldung, bleibt die Karte in der normalen Ansicht. Dieser Teil wurde nicht gegen eine echte Live-Session geprüft.
* **Erinnerung** (standardmäßig aus): eine `notify-send`-Meldung (Paket `libnotify`) 15 Minuten vor den gewählten Sessions.
* **Test-Optionen:** *Test: Wochenende* (normal, Sprint, Session läuft, Rennen gerade beendet, Saison beendet, abgesagt, noch kein Ergebnis) und *Test: Strecke* verwenden erfundene Daten und brauchen kein Netz.

<details>
<summary>Alle Einstellungen</summary>

| Einstellung | Schlüssel | Standard | Werte |
|---|---|---|---|
| Letztes Ergebnis anzeigen | `show_results` | an | an / aus |
| Fahrerwertung anzeigen | `show_standings` | an | an / aus |
| Wertungsplätze (große Größe) | `standings` | 3 | 3 – 10 |
| Streckenumriss | `show_track` | an | an / aus |
| Umriss einmal einzeichnen | `draw_in` | an | an / aus |
| Zeitformat | `time_format` | Vom System | Vom System / 24 h / 12 h |
| Live-Daten während einer Session (OpenF1) | `live_data` | aus | an / aus |
| Vor Sessions erinnern | `reminder` | aus | an / aus |
| Erinnern: Training (nur Stil true) | `rem_practice` | aus | an / aus |
| Erinnern: Qualifying (nur Stil true) | `rem_quali` | an | an / aus |
| Erinnern: Rennen und Sprint (nur Stil true) | `rem_race` | an | an / aus |

</details>

## Fokus-Timer

*Pomodoro: Fokus- und Pausenphasen mit Ring, Sessions heute (ein Timer für alle Instanzen und Monitore).* Größe: Klein 200×200, Groß 300×380 (logische Pixel, Breite × Höhe).

Ein Ring mit der Restzeit, der Phase und den heutigen Sessions. Es gibt **einen** Timer für alle Instanzen und Monitore: Er lebt mit der Shell (`qml/widgets/focustimer/FocusTimerService.qml`), nicht mit einem Widget-Fenster. Ausblenden, Verschieben, Größenwechsel oder ein abgezogener Monitor halten ihn nicht an.

* **Phasen:** Fokus (25 min), kurze Pause (5 min), lange Pause (15 min nach 4 Fokus-Sessions). Alle Längen sind Einstellungen und für alle Instanzen gleich.
* **Größen:** Groß (300×380): Ring, Phase, Session-Punkte, Fokuszeit heute, *Start / Pause*, *Überspringen*, *Zurücksetzen*. Klein (200×200): Ring, Zeit und Phase; die Tasten erscheinen beim Darüberfahren, ein Klick auf den Ring startet oder pausiert.
* **Steuerung von außen:** `focus-timer toggle | start | pause | reset | skip | status [--json]`. Der Befehl spricht per Quickshell-IPC (Target `focustimer`) mit dem laufenden WidgetDeck und startet es nicht. Exit-Status 0 = erledigt, 1 = WidgetDeck läuft nicht, 2 = unbekannter Befehl. Tastenkürzel: Beispiele stehen auskommentiert in `hypr/widgetdeck.lua.in`.
* **Fokus-Modus** (Einstellung *Benachrichtigungen im Fokus pausieren*, aus): Während einer laufenden Fokus-Phase ist „Nicht stören“ an, danach kommt der vorherige Zustand zurück. Ein selbst gesetztes „Nicht stören“ wird nie aufgehoben. Funktioniert mit dem Benachrichtigungsmodul von WidgetDeck, **dunst** (`dunstctl set-paused`), **mako** (`makoctl mode`, Modus `do-not-disturb`), **swaync** (`swaync-client -dn / -df`) und Benachrichtigungs-Shells, die einer Flag-Datei folgen (`~/.cache/quickshell/dnd/state`, `1` = still).
* **Phasenende:** ein kurzer Ton (eigene Arbeit, `qml/widgets/focustimer/chime.wav`) über das erste vorhandene Programm aus `pw-play`, `paplay`, `ffplay`, `canberra-gtk-play`, `aplay`, dazu eine Benachrichtigung per `notify-send` (Paket `libnotify`); beides einzeln abschaltbar. Eine Phase, die endete, während die Shell nicht lief oder der Rechner schlief, wird einmal und leise gezählt.
* **Statistik:** `~/.config/widgetdeck/focus-stats.json` (je Tag abgeschlossene Fokus-Sessions und Fokus-Sekunden; die letzten 365 Tage). Eine beschädigte Datei wird nach `focus-stats.json.damaged-<Datum>` kopiert und neu begonnen. Der laufende Zustand steht in `focus-state.json`, ein Neustart der Shell oder des Rechners macht dort weiter.
* *Test: Phasen von Sekunden* (Fokus 10 s, kurze Pause 4 s, lange Pause 6 s) lässt einen Satz in einer Minute durchlaufen.

<details>
<summary>Alle Einstellungen</summary>

| Einstellung | Schlüssel | Standard | Werte |
|---|---|---|---|
| Fokus (Minuten) (gilt für alle Instanzen) | `focus_min` | 25 | 1 – 180 |
| Kurze Pause (Minuten) (gilt für alle Instanzen) | `short_min` | 5 | 1 – 60 |
| Lange Pause (Minuten) (gilt für alle Instanzen) | `long_min` | 15 | 1 – 120 |
| Fokus-Sessions bis zur langen Pause (gilt für alle Instanzen) | `cycles` | 4 | 1 – 12 |
| Nächste Phase automatisch starten (gilt für alle Instanzen) | `auto_next` | aus | an / aus |
| Benachrichtigungen im Fokus pausieren (gilt für alle Instanzen) | `focus_mode` | aus | an / aus |
| Ton am Ende einer Phase (gilt für alle Instanzen) | `sound` | an | an / aus |
| Lautstärke (gilt für alle Instanzen) | `volume` | 70 | 0 – 100 |
| Benachrichtigung am Ende einer Phase (gilt für alle Instanzen) | `notify` | an | an / aus |

</details>

## To-do

*Aufgabenliste auf dem Desktop.* Größe: Klein 280×240, Groß 360×380 (logische Pixel, Breite × Höhe).

Ins Feld unten klicken, Aufgabe tippen, Enter. Ein Klick auf eine Zeile hakt sie ab (oder wieder auf), das ✕ löscht sie, „Erledigte löschen“ räumt alle abgehakten weg. Offene Aufgaben stehen oben. Alle To-do-Widgets auf allen Monitoren zeigen dieselbe Liste.

Die Tastatur bekommt das Widget nur nach einem Klick ins Eingabefeld. Sie geht zurück, sobald der Mauszeiger das Widget verlässt, bei Esc oder nach 30 Sekunden ohne Tippen; ein angefangener Text bleibt dabei stehen (nur Esc verwirft ihn).

Gespeichert wird in `~/.config/widgetdeck/todo.json`. Ist die Datei nicht lesbar, bleibt sie unverändert und das Widget sagt das. Aufgaben lassen sich auch von außen anlegen, zum Beispiel für einen Tastenkurzbefehl:

```bash
quickshell -p ~/.config/quickshell/widgetdeck ipc call todo add "Blumen gießen"
```

<details>
<summary>Alle Einstellungen</summary>

| Einstellung | Schlüssel | Standard | Werte |
|---|---|---|---|
| Erledigte anzeigen | `show_done` | an | an / aus |
| Textgröße | `text_scale` | 1.0 | 0.8 – 1.8 |

</details>

## Schnellzugriff

*Bis zu sechs Programme mit einem Klick starten.* Die Größe folgt der Anzahl: bis zwei Apps 240×160, drei 340×160, vier 240×260, fünf und sechs 340×260 (logische Pixel, auf das Raster aufgerundet).

Auf das große Feld oder das „+“ (erscheint, wenn die Maus über dem Widget ist) klicken: Es öffnet sich die Liste der installierten Programme mit Suche. Ein Klick fügt eine App hinzu, Enter nimmt den ersten Treffer, Esc oder ein Klick daneben schließt. Jedes Widget hat seine eigene Liste. Auf dem Desktop lässt sich nichts entfernen, damit das nicht aus Versehen passiert: Entfernt wird im Builder.

Dasselbe geht im Builder: Widget auswählen, rechts unter „Apps“ stehen die gewählten Programme klein, mit ✕ zum Entfernen und „+“ zum Hinzufügen (in dieser Auswahl lässt sich eine App auch wieder abwählen) (im erweiterten Modus im Reiter *Inhalt*).

Die Größe wird nur angepasst, wenn sich die Liste ändert. Die Position bleibt gleich, ein gewachsenes Widget kann also ein Nachbar-Widget überdecken. Programme, die ein Terminal brauchen (etwa btop), starten im ersten installierten Terminal (`$TERMINAL`, kitty, foot, alacritty, ghostty, wezterm, konsole, xterm).

## Musik

*Aktueller Titel (MPRIS) mit Cover.* Größe: Klein 380×160, Groß 460×180; Plattenspieler: Klein 300×340, Groß 580×260 (logische Pixel, Breite × Höhe).

**Stile** (Einstellung „Stil“): *Normal* und *Plattenspieler* wie bisher, dazu *Poster* (hohes Cover mit Titel und Wellen-Fortschritt), *Drehscheibe* (rundes, drehendes Cover mit Fortschrittsring; ein Klick auf das Cover hält an), *Typografie* (riesiger Titel frei auf dem Wallpaper), *Kassette* (Spulen drehen sich, das Band wandert) und *Kapsel* (kompakt). Poster, Drehscheibe, Typografie und Kassette stehen ohne Glas-Behälter; mit „Glas hinter dem Stil“ kommt er zurück.

![Musik: Normal und Plattenspieler (Liquid Glass)](images/music-turntable.webp)

Zeigt den aktuellen Titel eines beliebigen MPRIS-Players. Die Option *Style* schaltet live zwischen **Normal** (Cover, Fortschrittsbalken, Tasten) und **Plattenspieler** um: drehende Platte mit dem Cover als Label und ein Tonarm, der beim Start auf die Platte schwenkt, dem Fortschritt folgt und bei Pause abhebt. Ein Klick auf Platte oder Tonarm schaltet Play/Pause.

* **Datenquelle:** MPRIS über D-Bus; die Sprungrichtung (vor / zurück) beim Titelwechsel liest das Widget dort mit. Das Widget selbst hat keinen Netzwerkzugriff.
* Bei Pause, ohne Player oder wenn das Widget nicht sichtbar ist, läuft nichts.

<details>
<summary>Alle Einstellungen</summary>

| Einstellung | Schlüssel | Standard | Werte |
|---|---|---|---|
| Stil | `design` | Normal | Normal / Schallplattenspieler / Poster / Drehscheibe / Typografie / Kassette / Kapsel |
| Drehzahl (U/min) (nur Stil turntable) | `rpm` | 33 U/min | 33 U/min / 45 U/min |
| Tonarm folgt dem Fortschritt (nur Stil turntable) | `arm_follows` | an | an / aus |
| Vinyl-Farbe (nur Stil turntable) | `vinyl_color` | Schwarz | Schwarz / Aus dem Cover |
| Lichtreflex (nur Stil turntable) | `glare` | an | an / aus |
| Cover anzeigen (nur Stil normal) | `show_cover` | an | an / aus |
| Steuerung anzeigen (nicht bei Schallplattenspieler und Kapsel) | `show_controls` | an | an / aus |
| Farben aus dem Albumcover (nicht beim Schallplattenspieler) | `cover_colors` | aus | an / aus |
| Fortschrittsbalken (nicht bei Schallplattenspieler und Drehscheibe) | `show_progress` | an | an / aus |
| Player (leer = automatisch) | `player` | leer | Text |
| Songwechsel-Animation | `anim_enabled` | an | an / aus |
| Animationsstil | `anim_style` | Slide | Crossfade / Slide / Zoom |
| Dauer (ms) | `anim_duration` | 440 | 200 – 900 |
| Stärke des Zoom-Effekts | `anim_zoom` | 0.06 | 0 – 0.2 |

</details>

## Stundenplan (WebUntis / Untis Mobile)

*Dein WebUntis-Stundenplan (Untis-Mobile-Zugang): aktuelle / nächste Stunde, Tag und Woche.* Größe: Klein 380×220, Groß 640×460 (logische Pixel, Breite × Höhe).

![Stundenplan: Liquid Glass, Tagesansicht](images/timetable-liquid.webp)
![Stundenplan: Wochenansicht](images/timetable-week.webp)

Zeigt deinen eigenen WebUntis-Stundenplan: aktuelle und nächste Stunde (kleine Größe) oder Tageszeitleiste und Wochenraster (große Größe). Entfall ist rot durchgestrichen, Vertretung grün, Prüfung gelb; parallele Gruppen werden zusammengefasst (`+2 parallel`, die eigene Gruppe wählst du in den Widget-Eigenschaften); Pausen, Freistunden, Wochenende und Ferien erkennt das Widget am Zeitraster der Schule. Die Screenshots zeigen die Datenquelle *Demo (erfundene Stunden)*.

**Einrichtung (einmalig)**

1. Pakete installieren: `python`, `zbar`, `libsecret` und ein laufender Secret Service (gnome-keyring, KeePassXC mit aktiviertem Secret Service oder KWallet).
2. In WebUntis *Profil → Freigaben → Untis Mobile → Anzeigen* öffnen (der QR-Code) und davon einen Screenshot oder ein Foto **lokal** speichern.
3. `widgetdeck-untis-setup` ausführen und den Pfad der Bilddatei angeben (oder die Werte von Hand eintippen). Das Skript liest den QR-Code mit `zbarimg`, prüft den Zugang mit einem Login und legt den Schlüssel im Schlüsselbund ab (`secret-tool`, `application widgetdeck kind untis`).
4. Das Bild löschen und andere Kopien entfernen (Downloads, Papierkorb, Cloud-Sync). Wer das Bild hat, kann deinen Stundenplan lesen.
5. Das Widget *Stundenplan* im Builder hinzufügen oder im Einrichtungsassistenten ankreuzen. Alternativ im Builder unter *Einstellungen → Stundenplan (Untis Mobile)* auf *Einrichten …* klicken.

Ohne Secret Service bietet das Setup eine private Datei (`chmod 600`, `~/.local/share/widgetdeck-private/untis.json`) an, nur mit deiner Zustimmung. `widgetdeck-untis-setup --remove` löscht Schlüssel und Zwischenspeicher.

**Datenquelle und Hinweise**

* **Gelesen** werden nur dein eigener Stundenplan (Stunden, Entfall, Vertretung, Raum, Kürzel von Lehrkräften und Klassen, Gruppe, kurze Notiz, Prüfungsmarkierung) und das Zeitraster der Schule über die Schnittstelle der Untis-Mobile-App (`getUserData2017`, `getTimetable`). **Nicht gelesen** werden Noten, Abwesenheiten, Hausaufgaben und Nachrichten; Gespeichert werden nur Datum, Zeit, Slot, Kürzel von Fach, Raum und Lehrkraft, Klasse, Gruppe, Status und eine kurz bereinigte Notiz (so beschreibt es der Kopf von `qml/widgets/timetable/untis.py`).
* Abruf alle 15 Minuten, solange das Widget sichtbar ist. Der Zwischenspeicher `~/.cache/widgetdeck/timetable.json` hat die Rechte 600; offline steht „As of HH:MM“ da.
* Der Schlüssel steht nie im Code, in Konfigurationen, Logs oder auf der Kommandozeile. Der Server der Schule bekommt nur einen aus dem Schlüssel berechneten Einmalcode, per HTTPS mit Zertifikatsprüfung.
* **Abgelaufener Zugang:** Wird der Schlüssel widerrufen („Geräte abmelden“ in WebUntis), zeigt das Widget „Zugang abgelaufen, bitte neu einrichten“ und behält den letzten Stand. Lösung: `widgetdeck-untis-setup` mit einem neuen QR-Code.
* **Lizenz und Rate-Limit:** Die Schnittstelle der Untis-Mobile-App ist nicht offiziell dokumentiert, und eine Schule kann sie abschalten (das Setup meldet dann „Der Server hat den Zugang verweigert“ und speichert nichts). WidgetDeck steht in keiner Verbindung zum Hersteller von Untis; Namen und Marken gehören ihren Inhabern. WidgetDeck drosselt selbst auf einen Abruf alle 15 Minuten; veröffentlichte Limits des Dienstes sind nicht bekannt.
* `widgetdeck-doctor` prüft den Secret Service, ob ein Schlüssel existiert (ja/nein), ob der Server antwortet und ob der letzte Abruf geklappt hat.

<details>
<summary>Alle Einstellungen</summary>

| Einstellung | Schlüssel | Standard | Werte |
|---|---|---|---|
| Ansicht (große Größe) | `default_view` | Heute | Heute / Morgen / Woche |
| Meine Gruppe (leer = alle) | `group` | leer | Text |
| Raum anzeigen | `show_room` | an | an / aus |
| Lehrkraft anzeigen | `show_teacher` | an | an / aus |
| Datenquelle | `source` | Untis Mobile | Untis Mobile / Demo (erfundene Stunden) / Demo (Ferien) |

</details>

## Schulfortschritt

*Wie viel Prozent vom Schultag oder von der Schulwoche vorbei sind, als Ring.* Größe 200×200. Gezählt werden die Stunden des Stundenplans; das Widget nutzt also die Daten des [Stundenplan](#stundenplan-webuntis--untis-mobile)-Widgets und braucht keinen eigenen Zugang.

| Einstellung | Wirkung |
|---|---|
| Anzeige | *Schulwoche* (Standard) oder *Schultag* |
| Meine Gruppe | leer = alle Stunden zählen, sonst nur die der eigenen Gruppe |
| Stunden anzeigen | zeigt zusätzlich die Zählung, zum Beispiel „5 von 30“ |

## Songtext

*Der Text des laufenden Lieds, synchron zur Wiedergabe: Die Zeile, die gerade gesungen wird, leuchtet hell auf, die übrigen sind gedimmt, und der Text scrollt weich mit (wie bei Spotify).* Größe 520×300. Instrumentale Pausen erscheinen als ♪.

**Zwei Stile** (Einstellung „Stil“): *Zeilen* ist die bisherige Ansicht. *Wortkunst* zeigt die gesungene Zeile groß und bewegt auf dem Wallpaper, am besten in 1600×640: Die Wörter haben eine massive Kante, füllen sich beim Singen von links nach rechts und nehmen ihre Farben aus dem Wallpaper. Jede Zeile bekommt eine Szene: *Kamerafahrt* (Wörter in einer Reihe, das gesungene in der Mitte), *Rolle*, *Zeile baut sich auf*, *Klappende Wörter*, *Welle*, *Textplakat* (die Zeile füllt den Platz in Reihen), *Großes Rad*, *Aus der Tiefe*, *Fallende Wörter*, *Treppe*, *Hereinschießen* oder *Schwingende Wörter*; *Gemischt* wechselt durch alle, die zu Länge und Tempo der Zeile passen, und wiederholt eine Szene erst, wenn die anderen dran waren. Auch der Abgang der Zeile wechselt (vier Arten). Bei Pause und ohne synchronisierten Text verschwindet die Wortkunst. Solange ein Lied läuft, blendet sie die anderen Widgets auf diesem Monitor aus (abschaltbar mit „Andere Widgets ausblenden, solange ein Lied läuft“). Ohne Shader-Compiler (`qt6-shadertools`) und ohne vorgebauten Shader erscheinen die Wörter ohne Kante.

**Voraussetzung:** ein Player mit MPRIS (Spotify, Browser, mpv …) und Internet. Der Player muss Titel, Interpret und möglichst die Länge melden; die Position liest das Widget vom Player.

**Datenquelle:** [LRCLIB](https://lrclib.net) (frei, ohne Schlüssel). Pro Lied geht eine Anfrage mit Interpret, Titel, Album und Länge hin (dazu die IP-Adresse, wie bei jeder Verbindung); findet sie nichts, folgt eine Suche. Treffer werden 30 Tage in `~/.cache/widgetdeck/lyrics/` gespeichert (Dateirechte 600), „nichts gefunden“ einen Tag, ein Netzfehler nie. **Wort für Wort:** LRCLIB kennt nur den Beginn jeder Zeile, nicht jedes Wortes. Das Widget verteilt die Zeit einer Zeile deshalb nach der Länge der Wörter und dem Tempo des Lieds (6 bis 18 Buchstaben pro Sekunde, abgelesen an den Zeilen ohne Pause dahinter; nie länger als bis zur nächsten Zeile): Die Wörter der gesungenen Zeile leuchten nacheinander auf, ein gesungenes Wort ist hell, ein kommendes gedimmt. Das ist eine Schätzung, kein echtes Wort-Timing. Gibt es keinen synchronisierten Text, sagt das Widget es. Die Songtexte gehören den Rechteinhabern; WidgetDeck liefert keine mit.

| Einstellung | Schlüssel | Standard | Werte |
|---|---|---|---|
| Stil | `design` | Zeilen (`lines`) | Zeilen / Wortkunst (`kinetic`) |
| Textgröße | `text_scale` | 1.3 | 0.8 – 2.4 |
| Szene (Wortkunst) | `scene` | Gemischt (`mix`) | `mix` / `row` / `stack` / `build` / `flip` / `wave` / `poster` / `wheel` / `zoom` / `drop` / `stairs` / `dash` / `swing` |
| Farben (Wortkunst) | `colors` | Aus dem Wallpaper (`wallpaper`) | `wallpaper` / `theme` (Akzentfarbe) |
| Glas hinter dem Design (Wortkunst) | `design_glass` | aus | an / aus |
| Titel und Interpret am Liedanfang (Wortkunst) | `title_card` | an | an / aus |
| Andere Widgets ausblenden, solange ein Lied läuft (Wortkunst) | `clear_stage` | an | an / aus |
| Ausrichtung | `align` | Links | Links / Mitte |
| Wort für Wort aufleuchten | `word_highlight` | an | an / aus |
| Aktuelle Zeile in der Akzentfarbe | `accent_current` | aus | an / aus |
| Titel und Interpret anzeigen | `show_title` | aus | an / aus |
| Nur Text (ohne Glas-Behälter) | `no_glass` | aus | an / aus |
| Text früher (−) oder später (+), Sekunden | `later` | 0 | −1.5 – 1.5 |
| Player (leer = automatisch) | `player` | leer | Text |

**Synchron zum Ton:** Bluetooth-Kopfhörer spielen den Ton verspätet (oft 150 bis 300 ms), der Player weiß davon nichts. Das Widget liest die Verzögerung des Ausgabegeräts alle 10 Sekunden aus PipeWire (`pw-dump`) und zieht sie ab. Beim Spotify-Programm kommt etwa eine halbe Sekunde dazu, wenn ein Lied von selbst ins nächste übergegangen ist: Dann läuft Spotifys Position dem Ton das ganze Lied voraus. Nach einem Skip oder Sprung stimmt sie. Passt ein Lied trotzdem nicht, hilft der Regler „Text früher oder später“.

## System-Info (fastfetch)

*Überblick über deinen Rechner im Stil von `fastfetch`: Benutzer@Rechner, System, Gerät, Kernel, Laufzeit, Pakete, Shell, Fenstermanager, CPU, GPU, RAM und Speicher, dazu ein kleines Logo und Farbblöcke.* Größe 560×330. RAM und Speicher haben einen feinen Füllbalken (über 90 % in der Fehlerfarbe).

**Voraussetzung:** `fastfetch` (`sudo pacman -S fastfetch`, Repository extra). Ohne ihn zeigt das Widget einen Hinweis. Die Daten kommen lokal von `fastfetch --json`; es gibt keinen Netzwerkzugriff. Das Widget fragt etwa einmal pro Minute ab, solange es sichtbar ist; die Laufzeit zählt dazwischen von selbst weiter.

| Einstellung | Standard | Wirkung |
|---|---|---|
| Logo anzeigen | an | kleines ASCII-Logo deiner Distribution (die kleine Fassung, sonst höchstens 12 Zeilen), in der Akzentfarbe |
| Benutzer@Rechner anzeigen | an | Titelzeile |
| Hardware anzeigen | an | Gerät, CPU, GPU |
| Software anzeigen | an | Pakete, Shell, Fenstermanager |
| Farbblöcke anzeigen | an | die Farbrollen des Themes als kleine Blöcke |
| Abfrageintervall (Sekunden) | 60 | 10 bis 600 |

## Musik-Visualizer

*Audio-reaktive Balken (cava).* Größe: Standard 460×150 (logische Pixel, Breite × Höhe).

Audio-reaktive Balken. `cava` läuft über PipeWire (Quelle: Standard, einstellbar) und wird für alle Visualizer mit gleichen Einstellungen nur **einmal** gestartet. Das Widget braucht das Paket `cava` und hat keinen Netzwerkzugriff.

<details>
<summary>Alle Einstellungen</summary>

| Einstellung | Schlüssel | Standard | Werte |
|---|---|---|---|
| Anzahl Balken | `bars` | 32 | 6 – 96 |
| Darstellung | `design` | Balken | Balken / Gespiegelt / Linie / Kreis (Balken rundherum, links und rechts gespiegelt; am schönsten in einem quadratischen Widget) |
| Farbverlauf | `gradient` | an | an / aus |
| Zweite Farbe (Verlauf) | `color2` | theme:secondary | Farbe |
| Abstand | `gap` | 0.35 | 0.05 – 0.8 |
| Flüssigkeit (Bilder pro Sekunde) | `fps` | 30 | 20 / 30 / 45 / 60 (jedes Bild zeichnet das Widget neu: weniger = weniger CPU) |
| Audioquelle (auto = Standard) | `source` | auto | Text |

</details>

## Laufwerke

*Wie voll deine Laufwerke sind, als Balken oder Ringe (df).* Größe: Standard 380×240 (logische Pixel, Breite × Höhe).

Zeigt für jedes eingehängte Laufwerk, wie voll es ist (Prozent wie bei `df`, also vom Platz, den Benutzer füllen können) und wie viel frei ist. Ein Gerät erscheint nur einmal, auch wenn es an mehreren Stellen eingehängt ist (btrfs-Subvolumes, Bind-Mounts). Netzwerk- und Cloud-Laufwerke (NFS, SMB, rclone und andere FUSE-Laufwerke) erscheinen nur mit dem Schalter. Ab der Warnschwelle wird ein Laufwerk in der Fehlerfarbe des Themes gezeigt. Das Widget liest nur lokale Systemdaten (`df`); passt nicht alles hinein, wird die Liste abgeschnitten (Ringe: so viele, wie nebeneinander passen).

<details>
<summary>Alle Einstellungen</summary>

| Einstellung | Schlüssel | Standard | Werte |
|---|---|---|---|
| Darstellung | `design` | Balken | Balken / Ringe |
| Netzwerk- und Cloud-Laufwerke | `show_network` | aus | an / aus |
| Einhängepunkte ausblenden (durch Komma getrennt) | `hide` | /boot, /efi | Text |
| Warnung ab (Prozent voll) | `warn_at` | 90 | 50 – 100 |
| Abfrage (Sekunden) | `poll_s` | 60 | 10 – 3600 |

</details>

## Eigener Befehl

*Zeigt die Ausgabe eines Shell-Befehls und führt ihn alle paar Sekunden neu aus.* Größe: Standard 420×200 (logische Pixel, Breite × Höhe).

Führt den eingetragenen Befehl mit `sh -c` aus (höchstens 30 Sekunden) und zeigt seine Ausgabe (stdout und stderr, Farbcodes entfernt, höchstens 16 KB) als reinen Text. Ein Klick auf das Widget führt den Befehl sofort aus. Endet der Befehl mit einem Fehlercode, steht „Fehler N“ oben rechts. Widgets mit gleichem Befehl und Intervall teilen sich einen Prozess. Beispiele: `uptime -p`, `checkupdates | wc -l`, `curl -s wttr.in/?format=3`.

**Sicherheit:** Der Befehl läuft mit deinen Rechten. Er kommt nur aus deinen eigenen Einstellungen (`widgets.json`); übernimm keine Layout-Dateien von anderen, ohne die Befehle darin anzusehen.

<details>
<summary>Alle Einstellungen</summary>

| Einstellung | Schlüssel | Standard | Werte |
|---|---|---|---|
| Befehl (sh -c) | `command` | leer | Text |
| Titel | `title` | leer | Text |
| Ausführen alle (Sekunden) | `poll_s` | 60 | 1 – 86400 |
| Festbreitenschrift | `mono` | an | an / aus |
| Lange Zeilen umbrechen | `wrap` | aus | an / aus |
| Textgröße | `text_scale` | 0.9 | 0.5 – 3 |

</details>

## GitHub-Aktivität

Der Beitragskalender mit Summe und Serie. **Benutzername einmal** unter *Einstellungen → GitHub* eintragen (`config.json`: `github_user`), er gilt für alle Instanzen. Eine Anmeldung ist nicht nötig; gelesen wird die öffentliche Beitragsseite. Bleibt das Feld leer, wird das Konto des angemeldeten `gh` benutzt.

| Schlüssel | Bedeutung | Standard |
|---|---|---|
| `colors` | `green` oder `accent` | `green` |
| `show_totals`, `show_legend` | Kopfzeile bzw. Legende und Name | an |

Zwischenspeicher: `~/.cache/widgetdeck/github-<name>.json`, 30 Minuten. Braucht `python`.
