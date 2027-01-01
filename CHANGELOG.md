# Änderungsprotokoll

Alle nennenswerten Änderungen an WidgetDeck stehen hier. Das Format folgt
[Keep a Changelog](https://keepachangelog.com/de/1.1.0/), die Versionen folgen [Semantic Versioning](https://semver.org/lang/de/).

## [Unveröffentlicht]

### Hinzugefügt
- Layout der neuen Uhr-, Musik- und F1-Stile an jede Widget-Größe angepasst: nichts läuft mehr über den Rand; breite Widgets bekommen eine Seite-an-Seite-Anordnung, hohe eine untereinander (Poster, Drehscheibe, Strecke, Countdown, Poster-Uhr).
- Neue Designs im Formel-1-Widget: Strecke, Großer Countdown, Startampel, WM-Turm und Renn-Ticket (die bisherige Karte bleibt Standard); die neuen stehen ohne Glas-Behälter.
- Neue Stile im Musik-Widget: Poster, Drehscheibe, Typografie, Kassette und Kapsel (Normal und Plattenspieler bleiben). Poster, Drehscheibe, Typografie und Kassette stehen ohne Glas-Behälter frei auf dem Wallpaper; Wellen-Fortschrittslinie.
- Uhr-Stile im Widget „Uhr & Datum“ (Einstellung „Uhr-Stil“): Blüte (analog, mit gewelltem Rand), Poster, Grußkarte, Gestapelt, Tagesring und Pixel, neben der bisherigen Digitaluhr. Die neuen Stile stehen ohne Glas-Behälter frei auf dem Wallpaper (auf Wunsch mit Glas dahinter).
- Palette „Serpantinum“ für den Stil „Deckend“ (Issue #2): folgt live den Farben der Shell Serpantinum aus `$XDG_STATE_HOME/serpantinum/qs_colors.json` (Karte `mantle`, Rand `surface2`, Text `text`, Akzent `blue`); wird nur angeboten, wenn die Datei existiert, und fällt ohne sie auf die Matugen-Farben zurück. Neue Farbquelle `shell:<Name>` in der Style-Konfiguration.
- Stil „Deckend“ ausgebaut: feste Farbpaletten unabhängig vom Wallpaper (AMOLED, Dunkelgrau, Nord, Gruvbox, Hell), eigene Presets für jeden Glas-Stil (sie gehören dem Stil, in dem sie gespeichert wurden), Auswahl im Einrichtungsassistenten, Schalter „Alle Widgets“ in den Einstellungen und Anzeige der Stile im `widgetdeck-doctor`. Umschalten zwischen den Stilen funktioniert live (Anregung aus Issue #2).
- Neuer Stil „Deckend“ (Solid): eine ganz undurchsichtige Karte ohne Blur und ohne Shader, mit einstellbarer Hintergrundfarbe, Rand, Schatten und Eckenradius; pro Widget wählbar. Der Builder selbst bleibt bei Frosted oder Liquid.
- Neue README (Deutsch und Englisch) mit Galerie und neuen Bildern: Gesamtansichten in Liquid Glass (Preset Wassertropfen) und Frosted Glass, Builder mit Glas-Panel und eigenen Presets sowie Bilder zu Songtext und System-Info (alle mit erfundenen Demo-Daten und selbst erzeugtem Wallpaper).
- Songtext: Einstellung „Wort für Wort aufleuchten“ (Standard an): Die Wörter der gesungenen Zeile leuchten nacheinander auf; das Timing ist aus der Länge der Wörter geschätzt, weil LRCLIB nur den Zeilenanfang kennt.
- Neues Widget „Songtext“: zeigt nur den Text des laufenden Lieds, synchron zur Wiedergabe – die gesungene Zeile leuchtet hell auf, die anderen sind gedimmt, der Text scrollt mit (Quelle: LRCLIB, ein Abruf pro Lied, lokal zwischengespeichert; Position vom MPRIS-Player). Mit der Einstellung „Nur Text (ohne Glas-Behälter)“ steht der Text frei auf dem Wallpaper; jedes Widget kann diese Einstellung über den Schlüssel `no_glass` anbieten.
- Builder: eigene Glas-Presets speichern, anwenden und löschen (*Aktuellen Look als Preset speichern*; in `config.json` unter `user_presets`).
- Visualizer: Einstellung „Flüssigkeit (Bilder pro Sekunde)“ (20, 30, 45, 60; Standard jetzt 30 statt 45).
- Neues Widget „System-Info“ im Stil von fastfetch (System, Kernel, Laufzeit, Pakete, CPU, GPU, RAM, Speicher, kleines Logo, Farbblöcke) mit Liquid Glass; braucht `fastfetch`, das der Installer optional anbietet.
- Widget „Stundenplan“ (WebUntis über den Untis-Mobile-Zugang des eigenen Kontos): aktuelle/nächste Stunde, Tag und Woche, Entfall/Vertretung/Prüfung, parallele Gruppen, Offline-Cache; Einrichtung mit `widgetdeck-untis-setup` (Schlüssel nur im Schlüsselbund), Prüfung in `widgetdeck-doctor`.
- Knöpfe „Small/Large“ für Widgets mit mehreren Größen; die Größe wechselt weich über Breite und Höhe.
- Liquid Glass: optionale „Kantenlinse“ (Stärke, Kantenbiegung, Regenbogensaum, Tönung) – der Rand biegt den Hintergrund wie ein Wassertropfen; neue Presets „Crystal“ und „Water drop“. Ältere Widgets bleiben unverändert (Stärke 0).

### Geändert
- Widgets nach jedem Start zu groß – die eigentliche Ursache: Eine vererbte Variable `QT_SCALE_FACTOR` (zum Beispiel 1.4 von einer anderen Quickshell-Leiste) vergrößerte alle Widgets um diesen Faktor (1,25 × 1,4 = 1,75). Der Starter `widgetdeck` entfernt `QT_SCALE_FACTOR`, `QT_SCREEN_SCALE_FACTORS` und `QT_AUTO_SCREEN_SCALE_FACTOR` jetzt vor dem Start (mit `WIDGETDECK_KEEP_QT_SCALE=1` bleiben sie).
- Widgets nach dem Boot zu groß (weitere Härtung): Die Selbst-Neustarts waren im Boot-Moment nach 30 Sekunden aufgebraucht, obwohl der Bildschirm erst später stabil wurde. Jetzt sind es bis zu 8 Neustarts innerhalb von 10 Minuten (mindestens 25 Sekunden Abstand); behalten Fenster trotz neu erzeugter Oberfläche die falsche Skalierung, fordern sie ebenfalls einen Neustart an.
- Widgets nach dem Start zu groß (Fortsetzung): Direkt nach dem Boot kann Qt einen veralteten Bildschirm melden (z. B. 1463×914, also Skalierung 1,75) während Hyprland längst 1,25 hat. WidgetDeck prüft jetzt, ob Größe und Skalierung zu den Angaben von hyprctl passen, veröffentlicht widersprüchliche Daten nie (so wird auch das gespeicherte Layout nicht verfälscht) und startet sich nach 8 Sekunden Widerspruch selbst neu, höchstens zweimal innerhalb von 5 Minuten.
- Widgets nach dem Start zu groß: Ein Widget-Fenster, das erzeugt wurde, als der Monitor noch eine andere Skalierung hatte (nach Boot, Login oder Standby), behielt diese Skalierung und wurde um den Unterschied zu groß oder zu klein gezeichnet (1,75 gegen 1,25 ergibt Faktor 1,4). WidgetDeck vergleicht jetzt das Pixelverhältnis jedes Fensters mit der Skalierung, die Hyprland meldet, und erzeugt das Fenster bei Abweichung neu (höchstens dreimal pro Fenster).
- Monitore: Eine Änderung von Größe, Skalierung oder Anzahl der Monitore wird erst übernommen, wenn sie 2 Sekunden unverändert bleibt. Direkt nach dem Aufwachen aus dem Standby melden Quickshell und Hyprland kurz halb aktualisierte Werte; das hat die Widgets zuvor dauerhaft zu groß gemacht (bis zum Neustart von WidgetDeck).
- Stundenplan: Schlägt der Abruf fehl und es gibt noch keine gespeicherten Daten (zum Beispiel, weil das Netz direkt nach dem Login noch nicht steht), versucht das Widget es nach 30 Sekunden, 1, 2 und höchstens 5 Minuten erneut, statt 15 Minuten zu warten.
- Weniger Last und Speicher: Der Visualizer startet `cava` nur, solange das Widget sichtbar ist und läuft mit 30 statt 45 Bildern pro Sekunde; das Hintergrundbild des Liquid Glass wird nicht größer decodiert als die Textur, in der es landet (rund 5 MB weniger bei fünf Widgets).
- Builder: Namen und Beschreibungen in der Widget-Liste werden übersetzt.
- Schärfe: Bei gebrochener Skalierung (zum Beispiel 1,25 oder 1,5) liegen Widget-Fenster jetzt auf ganzen physischen Pixeln (Position und Größe werden auf den kleinsten passenden Schritt gerundet, gespeichert wird nichts Neues), und die Glas-Texturen nutzen das echte Pixelverhältnis des Fensters statt der gerundeten Bildschirmangabe. Das Wetter-Karten-Widget lädt seine Icons nicht mehr zu groß.
- README und Widget-Dokumentation auf den aktuellen Stand gebracht (Version, Schulfortschritt, Kantenlinse und Presets, Stil kopieren und einfügen, Builder wird nur bei Bedarf geladen); Bilder unverändert.
- Speicher: Der Builder wird nur noch geladen, solange er geöffnet ist (LazyLoader). Geschlossen spart das rund 20 MB, geöffnet-und-wieder-geschlossen gibt es etwa 50 MB frei; Funktion und Aussehen bleiben gleich.
- Builder: Werkzeugleiste der Fläche bricht bei schmalem Fenster um, lange Hinweis- und Widget-Namen werden gekürzt statt abgeschnitten; Preset-Knöpfe umbrechen.

### Behoben
- Stundenplan: Zwei Abrufe knapp hintereinander melden sich nicht mehr zweimal bei Untis an (mit demselben Einmal-Code).

## [1.6.3.1] - 2027-01-01

### Hinzugefügt
- Songtext „Wortkunst“: sieben neue Szenen (Textplakat, Großes Rad, Aus der Tiefe, Fallende Wörter, Treppe, Hereinschießen, Schwingende Wörter) und vier Arten, wie eine Zeile verschwindet. Eine Szene kommt erst wieder, wenn die anderen dran waren.

### Behoben
- Songtext mit Spotify: Der Vorsprung von Spotifys Position gilt nur noch für Lieder, die von selbst begonnen haben. Nach einem Skip oder Sprung kam der Text dadurch 0,6 Sekunden zu spät.

## [1.6.3.0] - 2026-12-30

### Hinzugefügt
- Songtext: neuer Stil „Wortkunst“. Die gesungene Zeile steht groß und bewegt auf dem Wallpaper, mit massiver Kante, Farben aus dem Wallpaper und fünf Szenen (Kamerafahrt, Rolle, Zeile baut sich auf, Klappende Wörter, Welle). Solange ein Lied läuft, blendet sie die anderen Widgets auf dem Monitor aus (abschaltbar).
- Songtext: Regler „Text früher oder später“ (±1,5 Sekunden).

### Behoben
- Songtext lief mit Bluetooth-Kopfhörern dem Ton voraus: Die Verzögerung des Ausgabegeräts wird jetzt aus PipeWire gelesen und abgezogen. Beim Spotify-Programm wird zusätzlich dessen Vorsprung (0,6 Sekunden) abgezogen.
- Songtext, Wort für Wort: Die Wörter folgen dem Tempo des Lieds und ziehen sich nicht mehr in die Pause nach einer Zeile.
- Update-Hinweis: Eine eigene Version, die neuer ist als die auf dem Server, wird nicht mehr als „Update verfügbar“ gemeldet.

### Entfernt
- Weihnachtsmodus: Schneefall, Weihnachtsfarben im Builder und das Preset „Christmas“.

## [1.6.2.2] - 2026-12-22

### Geändert
- Uhr: Nichts ragt mehr aus der Box. Mit „Stärke“ (ab 1) und „Widget skalieren“ wird die Box automatisch mit größer oder kleiner, von der Mitte aus und innerhalb des Bildschirms; zurück auf den alten Wert ergibt wieder die alte Größe. „Widget skalieren“ gilt genauso für Musik (Poster, Drehscheibe, Typografie, Kassette) und Formel 1 (Strecke, Countdown, Startampel, Ticket).
- Bestehende Layouts bleiben beim Update gleich groß; nur Uhren mit „Stärke“ über 0 bekommen einmalig ihre größere Box.

### Behoben
- Uhr „Digital“: Uhrzeit und langes Datum bleiben in der Box und werden dafür kleiner, statt über den Rand zu laufen.

## [1.6.2.1] - 2026-12-22

### Hinzugefügt
- Schriftart: Neben „Eigene Schrift“ steht jetzt bei jedem Widget der Knopf „Systemschrift“. Bisher kam man von einer eigenen Schrift nicht mehr zurück.

### Geändert
- Uhr, „Stärke“: Ab 1 werden die Ziffern mit jeder Stufe einfach 15 % größer und behalten ihre Form. Die gezeichnete Kontur aus 1.6.2.0 ist weg, weil sie die Ziffern unleserlich machte. Bei „Pixel“ verschmelzen die Punkte nicht mehr, und Zeiger werden höchstens doppelt so breit.
- Uhr: „Schriftgröße“ erscheint nur noch bei „Digital“, weil sich die anderen Stile nach der Größe des Widgets richten.

### Behoben
- „Widget skalieren“ wirkt jetzt auch bei Designs, die sich selbst an das Widget anpassen: alle Uhren außer „Digital“, Musik (Poster, Drehscheibe, Typografie, Kassette) und Formel 1 (Strecke, Countdown, Startampel, Ticket). Vorher änderte sich dort nur der Innenabstand. Sie werden von der Mitte aus größer oder kleiner, auch über den Rand hinaus. Wer hier einen anderen Wert als 1 eingestellt hat, sieht das Widget nach dem Update in anderer Größe.
- Uhr, „Stärke“ im Minus: wirkt jetzt auch mit Schriften, die nur eine Strichstärke sind (z. B. „Inter ExtraBold“).
- Uhr „Material“: Die Ziffern breiter Schriften überlappen sich nicht mehr.

## [1.6.2.0] - 2026-12-22

### Geändert
- Builder: Die Einstellungen der Widgets sind neu geordnet. *Stil*: das Design und direkt darunter seine Optionen, *Text & Farben* (bisher unter „Feineinstellungen“ versteckt) und die *Box* mit dem Glas. *Inhalt*: *Anzeige*, *Verhalten* und *Daten*; Test-Schalter sind eingeklappt. *Layout*: Position, Größe und Monitor. Der einfache Modus hat dieselbe Reihenfolge und dazu „Widget skalieren“. Gespeicherte Werte bleiben unverändert.
- Builder: Einstellungen, die gerade nichts bewirken, sind ausgeblendet, zum Beispiel Glas-Optionen ohne Box, „Stärke des Zoom-Effekts“ ohne Zoom oder die Lautstärke ohne Ton. Die Feineinstellungen haben Überschriften (Fläche, Rand, Licht und Schatten, Kantenlinse, Maus).
- Uhr: „Stärke“ endet nicht mehr bei der dicksten Schriftstärke. Jede Stufe bis 5 macht jeden Stil sichtbar dicker, auch „Gestapelt“ und „Material“. Dicke Ziffern rücken auseinander, statt kleiner zu werden, und dürfen über den Rand des Widgets hinausragen.
- Eigene Widgets: neues Feld `group` für Einstellungen, `when` nimmt auch eine Liste von Bedingungen.

## [1.6.1.2] - 2026-12-22

### Hinzugefügt
- Uhr: Neuer Regler „Stärke“ (−5 dünn bis 5 dick, 0 = wie bisher) für alle Uhr-Stile, auch im einfachen Modus. Er ändert die Schriftstärke der Uhrzeit, bei „Pixel“ die Größe der Punkte und bei den Zeiger-Uhren die Breite der Zeiger. Wie dick es höchstens wird, hängt von der Schriftart ab; „Gestapelt“ und „Material“ sind schon bei 0 am dicksten.

### Behoben
- Uhr-Stil „Gestapelt“: Die Ziffern werden jetzt immer gleich dick gezeichnet.

## [1.6.1.1] - 2026-12-20

### Hinzugefügt
- Weihnachts-Modus (Einstellungen → Start: Automatisch vom 1. Dezember bis 6. Januar, An oder Aus): Die Start-Animation des Builders hat fallenden Schnee, festliche Farben, einen Stern am W und eine Zeile mit dem Advents-Zähler (nach Weihnachten Grüße zum Fest und zum neuen Jahr). Im Builder fällt dezenter Schnee hinter den Bedienelementen, „Deck“ in der Kopfzeile ist grün. Außerhalb der Saison läuft im Modus „Automatisch“ nichts Zusätzliches.
- Neues Preset „Weihnachten“ (Rot, Grün und Gold) für Liquid Glass, in der Preset-Liste. Bestehende Widgets ändern sich nur, wenn du es anwendest.

## [1.6.1.0] - 2026-12-20

### Geändert
- Weniger unnötige Arbeit: Ringe und Zahlen bei CPU & RAM, Temperaturen und Netzwerk werden bei neuen Messwerten nicht mehr neu gebaut, der Visualizer baut nur das gezeigte Design (Balken oder Linie), und kleine Wetter-Symbole bauen den großen Teil nicht mehr unsichtbar mit. Aussehen und Verhalten bleiben gleich.
- Tests und CI: Die CI führt jetzt auch die Tests für Koordinaten, Paletten, GitHub, Migration, Update und die Shell-Helfer aus. `snapengine-test.js` kann jetzt scheitern. `visual-regression.sh check` kopiert zuerst das aktuelle `qml/` in die Testsitzung. `tools/nested/stop.sh` beendet nur noch die eigene Testsitzung statt aller `dbus-run-session`.

### Behoben
- Builder: Rückgängig war nach wenigen Sekunden leer, weil die Monitorliste bei jedem Abruf neu veröffentlicht wurde. Sie wird jetzt nur noch bei einer echten Änderung veröffentlicht.
- Layout-Migration: Scheiterte das Backup, wurde `widgets.json` trotzdem überschrieben. Jetzt wird erst nach einem erfolgreichen Backup geschrieben, ein fehlgeschlagenes Backup wird alle 30 Sekunden neu versucht, und wurde die Datei zwischendurch ersetzt, beginnt die Migration neu.
- Module „Leiste“ und „Benachrichtigungen“: Die Konfliktprüfung teilte sich einen Prozess, ein spätes Ergebnis konnte beim falschen Modul landen. Jede Prüfung ist jetzt getrennt, veraltete Ergebnisse werden verworfen.
- `update.sh`: Nach einem Fehler beim Update oder Rollback blieben die Widgets ausgeschaltet. Sie werden jetzt auf jedem Weg wieder gestartet.
- Systemstatus: Zeigte „OK“, bevor die erste Prüfung lief oder wenn `systemctl` nicht antwortete. Jetzt steht dort „Noch keine Daten“.
- Einrichtungsassistent: Startete beim zweiten Öffnen auf der letzten Seite, jetzt immer auf der ersten.
- Untis, GitHub und Formel 1: Eine abgebrochene Verbindung (unvollständige HTTP-Antwort) führte zu einer leeren Anzeige statt der zwischengespeicherten Daten, auch im `widgetdeck-doctor`.
- Hintergrundbild: Sind hyprpaper und wpaperd beide installiert, konnte das falsche gewählt werden. Es zählt jetzt der Dienst, der in der eigenen Sitzung läuft; reine Konfigurationsdateien gelten wie bisher.

## [1.6.0.0] - 2026-12-10

### Geändert
- Einheitliche Namen der Widget-Einstellungen in `widgets.json`: `design` und `design_glass` (vorher `clock_style`, `skin`, `layout`, `mode`, `clock_glass`, `skin_glass`), `poll_s` (vorher `interval` in ms und `interval_s`), `warn_at`, `text_scale`, `time_pattern` / `date_pattern`, `period`, `debug_weather`. Alte Dateien werden beim ersten Start umgeschrieben, die alte bleibt als `widgets.json.v3-backup-…` liegen; alte Namen in Tastenkürzeln und Skripten (`setProp`) gelten weiter.
- Liegt ein Fenster im echten Vollbild über den Widgets, pausieren Animationen, `cava` und Abfragen auf diesem Monitor.
- Builder: Es erscheinen nur noch Optionen, die im gewählten Design wirken (Uhr, Musik, Formel 1, Visualizer); Steuerung, Fortschritt und Cover-Farben lassen sich jetzt auch in den anderen Musik-Stilen schalten. Ein Klick auf eine Design-Kachel bringt die passende Größe mit. CPU & RAM, Temperaturen und Visualizer zeigen ihre Darstellung als Kacheln. „Stil kopieren“ nimmt den Schalter „Box hinter dem Widget“ mit. Beim Timer steht dabei, dass die Optionen für alle gelten.
- Nur noch Ort, Einheiten und Sprache lösen neue Abrufe aus, nicht mehr jede gespeicherte Einstellung.
- `playerctl` ist keine Abhängigkeit mehr.

### Behoben
- Eigener Befehl: Beim Tippen in den Einstellungen wurde jeder Zwischenstand ausgeführt (auf dem Weg zu `rm -rf ~/build` also `rm -rf ~`). Textfelder in den Widget-Einstellungen gelten jetzt erst bei Enter oder beim Verlassen des Felds; nur reine Anzeige-Texte (Titel, Zeit- und Datumsformat) wirken sofort.
- Eigener Befehl: Die Ausgabe wird schon beim Lesen begrenzt; ein Befehl wie `yes` füllt nicht mehr den Arbeitsspeicher.
- Wetter und Wettervorhersage laden nach einem Orts- oder Einheitenwechsel sofort neu.
- Fokus-Timer, Todo und Schnellzugriff nehmen wieder die Akzentfarbe des Stils (auch die festen Paletten von „Deckend“).
- Visualizer: `cava` bleibt nach einer Änderung der Einstellungen nicht mehr als verwaister Prozess zurück; fehlt `cava`, sagt das Widget es, statt alle 3 s neu zu starten.
- Blüten-Uhr mit Drehen: dreht sich zur vollen Minute nicht mehr ein Stück rückwärts.
- Schulfortschritt startet keinen eigenen Untis-Abruf mehr pro Instanz, sondern teilt den Abruf des Stundenplans; gleichzeitige Abrufe warten aufeinander (kein doppelter Login) und schreiben die Cache-Datei nicht mehr gleichzeitig.
- Todo: Eine Liste mit mehr als 200 Einträgen, lange Texte und zusätzliche Felder aus `todo.json` gehen beim Speichern nicht mehr verloren; ist die Liste voll, steht das im Eingabefeld.
- Laufzeit und System-Info: `systemctl` und `fastfetch` haben ein Zeitlimit; ein hängender Aufruf blockiert das Widget nicht mehr für immer.
- Daten-Feeds ohne Leser werden nach einer Minute ganz freigegeben (vorher wuchs z. B. der Songtext mit jedem Lied); ein Stream, der immer wieder endet, startet mit wachsender Pause neu (3 s bis 1 min).
- Songtext: findet Texte auch, wenn der Player eine um bis zu 30 s abweichende Liedlänge meldet; darüber wird der Text ohne Zeitstempel gezeigt. Reiner Text (ohne Zeitstempel) wird jetzt angezeigt und scrollt mit dem Lied, statt „keine synchronisierten Texte“ zu melden; dabei wird trotzdem nach einer synchronisierten Fassung gesucht. Nach einem Netzfehler wird es nach 30 s, 1, 2 … höchstens 10 min erneut versucht (vorher erst nach 6 h). Alte „nicht gefunden“-Einträge im Cache werden einmal neu abgefragt, Cache-Dateien älter als 40 Tage gelöscht.
- Musik und Songtext: Beim Pausieren bleibt der zuletzt gehörte Player vorn, statt auf irgendeinen anderen zu springen.
- Formel 1: Die Designs Countdown, Startampel, Strecke und Ticket zeigen „Läuft jetzt“, „Rennen beendet“ oder „Abgesagt“ statt „00 min 00 s“, und den Hinweis auf alte oder erfundene Daten. Das Ergebnis der letzten Saison zählt nicht mehr als Ergebnis der neuen.
- Stundenplan und Schulfortschritt: Stunden am Samstag werden angezeigt und mitgezählt.
- „Stand …“ zeigt das Datum dazu, wenn die Daten nicht von heute sind, und folgt der 12-/24-Stunden-Einstellung; Wetter und GitHub zeigen ihn jetzt auch.
- Fokus-Timer: Eine Sitzung, die über Mitternacht im Standby endete, zählt zum richtigen Tag; der Ring passt auch nach geänderter Dauer.
- Wetter und Luftqualität: nach einem Ortswechsel ohne Netz nie mehr die Werte des alten Orts; die Luftqualität hat einen Cache pro Ort; das Wetter erneuert sich wirklich alle 10 Minuten; die Vorhersage nimmt die eingestellte Schrift.
- Temperaturen: eine schlafende NVIDIA-Grafikkarte wird nicht mehr alle paar Sekunden geweckt; Lüfter und Ringe überlappen nicht mehr; die Namen folgen der Sprache der Oberfläche.
- Netzwerk: erkennt auch eine Verbindung nur über IPv6 (zum Beispiel VPN). Laufwerke: Gerätenamen mit Leerzeichen, NTFS zählt nicht mehr als Netzlaufwerk.
- Eigene Widgets: Ordnernamen mit Sonderzeichen, Typnamen wie ein eingebautes Widget und unbekannte Icons funktionieren.

## [1.5.6.0] - 2026-12-03

### Hinzugefügt
- Neues Widget „Laufwerke“: wie voll jedes eingehängte Laufwerk ist (Prozent wie bei `df`) und wie viel frei ist, als Balken oder Ringe (Pfeile in der Bibliothek, Vorschaukacheln in den Einstellungen). Ein Gerät erscheint nur einmal; Netzwerk- und Cloud-Laufwerke nur mit Schalter; `/boot` und `/efi` standardmäßig ausgeblendet; ab der Warnschwelle (Standard 90 %) in der Fehlerfarbe.
- Neues Widget „Eigener Befehl“: zeigt die Ausgabe eines Shell-Befehls (`sh -c`, höchstens 30 s, 16 KB, Farbcodes entfernt, als reiner Text) und führt ihn alle N Sekunden neu aus; ein Klick führt ihn sofort aus, ein Fehlercode erscheint oben rechts. Titel, Festbreitenschrift, Zeilenumbruch und Textgröße einstellbar.
- Musik-Visualizer: neue Darstellung „Kreis“ (Balken rundherum nach außen, links und rechts gespiegelt; bei Stille bleibt ein feiner Ring).
- Neue Symbole „Laufwerk“ und „Terminal“.

## [1.5.4.4] - 2026-12-03

### Hinzugefügt
- Eintrag im App-Menü und Launcher mit eigenem Symbol (das WidgetDeck-Logo): `install.sh` legt `widgetdeck.desktop` (öffnet den Builder) und `widgetdeck.svg` unter `~/.local/share` an, das PKGBUILD unter `/usr/share`. Ein selbst angelegter `widgetdeck.desktop` bleibt unverändert; die Deinstallation entfernt nur den Eintrag des Installers (das Symbol bleibt, solange ein eigener Eintrag es noch nutzen kann).

### Geändert
- Das Logo liegt jetzt in `share/widgetdeck.svg` (vorher `docs/images/logo.svg`).

## [1.5.4.3] - 2026-12-02

### Hinzugefügt
- Schnellzugriff-Widget: neuer Schalter „Titel im Kopf“ blendet den Text „QUICK APPS“ neben dem Kopf-Symbol aus.

## [1.5.4.2] - 2026-12-02

### Geändert
- `widgetdeck-doctor` warnt (`[WARN]`, zählt in der Zusammenfassung), wenn die installierte Hyprland-Version neuer ist als die getestete, und bittet darum, das in einem Bericht zu erwähnen (Anregung aus Issue #6). Die getestete Version ist jetzt 0.57.2 (vorher 0.55.4).

## [1.5.4.1] - 2026-12-02

### Hinzugefügt
- Schnellzugriff: Schalter „Namen unter den Symbolen“ (aus: die Symbole werden größer und sitzen mittig in der Kachel) und Einstellung „Farbe des Kopf-Symbols“.

## [1.5.4.0] - 2026-12-02

### Hinzugefügt
- Neue Stil-Einstellung „Widget skalieren“ (50 bis 200 %, unter „Schriftgröße“): zoomt den ganzen Inhalt eines Widgets gleichmäßig (Schrift, Abstände, Icons). Das Widget ordnet sich in einer Box von Größe geteilt durch Skalierung an, die Umschaltung zwischen kleinem und großem Layout (zum Beispiel beim Stundenplan) folgt dieser Größe, und nichts läuft mehr aus der Box. „Stil kopieren“ übernimmt die Skalierung nicht.

### Behoben
- Formel 1 und Wetterkarte schalten nach Breite und Höhe auf das große Layout; in einer breiten, niedrigen Box läuft der Text nicht mehr über den Rand.
- Formel 1: kleines und großes Layout überlagern sich in Zwischengrößen nicht mehr.

## [1.5.3.3] - 2026-12-01

### Behoben
- Kleine Schriftgröße: Texte rücken nicht mehr zusammen und liegen nicht mehr übereinander. Unter 16 werden nur die Buchstaben kleiner, Abstände, Ränder und Aufteilung der Widgets bleiben wie bei 16. Ab 16 ändert sich nichts.

## [1.5.3.2] - 2026-11-28

### Hinzugefügt
- Formel 1, Design „Strecke“: Datum und Uhrzeit des Qualifyings stehen über der Rennzeile.

## [1.5.3.1] - 2026-11-28

### Hinzugefügt
- Sechs weitere Uhr-Stile auf der Glaskarte: Zweifarbig, Datums-Chip, Nur Zeiger, Minimal, Material und Material-Zeiger.

## [1.5.3.0] - 2026-11-27

### Hinzugefügt
- Neues Widget „To-do“: Aufgaben direkt auf dem Desktop eintippen, abhaken und löschen; eine Liste für alle Instanzen und Monitore, gespeichert in `todo.json` neben dem Layout. Die Tastatur wird nur nach einem Klick ins Eingabefeld geholt und beim Verlassen des Widgets, mit Esc oder nach 30 s ohne Tippen zurückgegeben. Auch per `quickshell -p <qml> ipc call todo add "…"`.
- Neues Widget „Schnellzugriff“: bis zu sechs Programme mit einem Klick starten; die Widget-Größe folgt der Anzahl. Apps werden über eine Liste mit Suche ausgewählt, am Desktop oder im Builder (dort rechts unter *Apps*, klein mit Symbol). Entfernen geht nur im Builder, damit am Desktop nichts aus Versehen verschwindet.

## [1.5.2.1] - 2026-11-27

### Geändert
- Weniger Last und Akkuverbrauch (Issue #4): Netzwerk- und CPU-&-RAM-Widget starten viel weniger Programme (WLAN-Name und Signal nur noch alle 10 s), `cava` schläft nach 5 s Stille, die Uhr zeichnet ohne Sekundenanzeige nur zum Minutenwechsel neu, das Wallpaper wird je nach Bedarf alle 5, 15 oder 60 s gesucht und die Platzsuche beim Einrasten ist um ein Vielfaches schneller.

## [1.5.2.0] - 2026-11-27

### Behoben
- Datenverlust bei der Migration: Ohne vollständiges Backup wird nicht mehr migriert, beim Zurückspielen wird nichts mehr vorher gelöscht, und ein verlinkter Einstellungsordner (Dotfiles) wird wirklich kopiert statt nur der Link (Issue #4).
- Eine `widgets.json`, `config.json` oder `builder.json` mit Fehler wird nicht mehr mit leeren oder Standardwerten überschrieben; Speichern ist gesperrt, bis die Datei wieder lesbar ist, und es kommt eine Benachrichtigung (Issue #4).
- Formel 1: `fetch` und `live` sperren den Cache gemeinsam und schreiben über eigene Zwischendateien; ein nicht beschreibbarer Cache bricht die Ausgabe nicht mehr ab (Issue #4).
- Koordinaten mit Dezimalkomma werden verstanden statt auf ganze Grad gekürzt; ungültige Werte werden gemeldet und nicht halb gespeichert (Assistent, Einstellungen, Luftqualität) (Issue #4).
- Update: „die alte Version ist wiederhergestellt“ steht nur noch da, wenn das wirklich passiert ist (Issue #4).
- CPU & RAM: liest nur, solange das Widget-Fenster sichtbar ist, und ein fehlendes Intervall führt nicht mehr zu einer Endlosschleife (Issue #4).
- Englische Oberfläche ohne deutsche Texte (Update-Hinweis, `widgetdeck-update`, `update.sh`) (Issue #4).
- `--uninstall --purge` entfernt auch den Untis-Zugang und den von `widgetdeck-update` angelegten Klon (ohne eigene Änderungen) und meldet keinen Fehler mehr (Issue #4).
- Uhr `%j` stimmt auch in der Sommerzeit; Wetter zeigt bei fehlenden Werten nichts statt `NaN°`; Benachrichtigungen bleiben bei Timeout 0 stehen, der Timeout des Absenders wird als Millisekunden gelesen (vorher 1000-fach zu lang) und sie zeigen nur reinen Text (Issue #4).
- Formel 1: abgesagte Rennen werden nicht mehr abgefragt, Countdown tickt zur Minute, Erinnerungen kommen nach einem Neustart nicht doppelt (Issue #4).
- GitHub-Widget: Cache-Fehler brechen nichts ab, Pause nach „rate limited“. Stundenplan: nach abgelehntem Login Pause (1 h, 6 h, 24 h), keine Weiterleitungen, neue Zugangsdaten leeren den Cache (Issue #4).
- Pfade mit Leerzeichen funktionieren im Starter, in den Hyprland-Regeln und bei swaybg; fehlt eine End-Markierung, wird die Datei nicht angefasst (Issue #4).
- Kleinigkeiten: Rechte von `config.json` bleiben, Feeds melden Fehler statt das Widget abzuhängen, Fokus-Timer bucht die Länge der Phase, `netmon`/Visualizer prüfen Eingaben, ohne Monitore wird nicht gespeichert (Issue #4).

## [1.5.1.0] - 2026-11-26

- New widget “GitHub activity”: the contribution calendar with total and streak. Enter the user name once in the settings; no login needed.
- When a newer version exists, the builder asks: update now or not.
- Updates are looked for every hour and when the builder is opened (before: once a day).

## [1.5.0.2] - 2026-11-26

- Every widget has a switch “Box behind the widget” (builder, simple and advanced mode); without a box only the content is shown on the wallpaper.
- Builder: short fade and slide when switching between Editor, Library and Presets.

## [1.5.0.1] - 2026-11-26

- Setup assistant: the language (system, English, German) is now the first choice and applies at once.
- README: new screenshots and a list of the widgets that come in several designs.
- Update check and release script understand four-part version numbers.

## [1.5.0] - 2026-11-26

### Tray
- WidgetDeck zeigt ein Symbol im System-Tray (braucht `python-gobject`): Klick öffnet oder schließt den Builder, im Menü Einstellungen und Beenden. Abschaltbar in den Einstellungen.

### Farbquellen
- Farben nicht mehr nur über Matugen: vorhandene Farbdateien (Quickshell-Shells, pywal, Serpantinum u. a.) werden erkannt, eine eigene JSON-Datei lässt sich angeben, und ohne beides liest WidgetDeck die Farben selbst aus dem Wallpaper.

### Geändert
- Flächen in Builder und Widgets sind neutralgrau ohne Blaustich; nur die Akzente folgen der Farbquelle (abschaltbar unter „Farben“).
- Builder mit festem neutralem Hintergrund; nur die Akzentfarbe folgt Wallpaper bzw. Shell.
- Startanimation beim Öffnen des Builders (aus dem „W“ wird „WidgetDeck“); Klick oder Taste überspringt sie, in den Einstellungen abschaltbar.
- Musik: Stil „Kassette“ neu gestaltet (Cover und Akzentstreifen auf dem Etikett, Schrauben, Bandfenster; Fortschritt, Zeit und Knöpfe in einer eigenen Leiste).
- Formel 1: WM-Turm, Startampel und Renn-Ticket neu gestaltet (Leader groß mit Teamfarbe, Ampel mit zwei Lampen je Säule und Countdown-Kacheln, dunkler Rennpass).
- Einstellungen öffnen sich über das Zahnrad neben dem Schließen-Knopf, als Dialog über dem Builder: Kopf mit Akzentlinie, zwei Spalten mit Gruppenkästen, Fußleiste mit „Fertig“.
- Einfachere Widget-Namen: Uhr, CPU & RAM, Musik, Netzwerk, Temperaturen, Laufzeit, System, Songtext, Luft, Wetter, Vorhersage, Formel 1, Timer, Stundenplan, Fortschritt, Visualizer (Typ-Schlüssel und Layout bleiben gleich).
- Die Ebenenliste zeigt nur die Widgets des bearbeiteten Monitors.
- Builder neu gestaltet: deckende, schwebende Karten statt Glas; Seiten Editor, Bibliothek (Karten mit Live-Vorschau, mit Pfeilen durch die Designs blättern), Presets und Einstellungen; Ebenenliste links.
- Widget-Einstellungen mit Modus „Einfach“ (Design-Kacheln, Glas-Stil, Presets, wichtigste Optionen, Klein/Groß) und „Erweitert“ (Reiter Inhalt, Stil, Layout).
- Neu: Befehlssuche (Strg+K) und Rückgängig / Wiederholen (Strg+Z, Strg+Umschalt+Z). Die Einstellungen zum Builder-Glas entfallen; Widgets werden nicht mehr aus der Liste auf die Bühne gezogen, sondern in der Bibliothek hinzugefügt.

## [1.3.0] - 2026-11-26

### Geändert
- Layout der neuen Uhr-, Musik- und F1-Stile fuer jede Groesse (nichts laeuft ueber den Rand)
- Formel 1: neue Designs Strecke, Countdown, Startampel, WM-Turm, Renn-Ticket
- Neue Stile Poster, Drehscheibe, Typografie, Kassette, Kapsel
- Sieben Stile (Digital, Bluete, Poster, Grusskarte, Gestapelt, Tagesring, Pixel), ohne Glas-Behaelter frei auf dem Wallpaper
- Versionsangabe 1.2.0

## [1.2.0] - 2026-11-25

### Geändert
- Palette 'Serpantinum' fuer den Stil 'Deckend': folgt live qs_colors.json (Issue #2)
- Versionsangabe 1.1.0

## [1.1.0] - 2026-11-25

### Hinzugefügt
- Neuer Stil 'Deckend' (Solid): gar nicht durchsichtig, ohne Blur und Shader

### Geändert
- Stil 'Deckend' ausgebaut: feste Paletten, eigene Presets pro Stil, Assistent, Schalter 'Alle Widgets', Doctor (Issue #2)
- Vererbte QT_SCALE_FACTOR-Variablen entfernen (Widgets waren um den Faktor 1,4 zu gross)
- Selbstneustart bis zu 8x in 10 min (mind. 25 s Abstand), auch bei falscher Fenster-Skalierung
- Rueckmeldung beim Kopieren und Einfuegen des Stils

## [1.0.1] - 2026-11-12

### Geändert
- README neu (de/en) mit Galerie und aktuellen Bildern (Demo-Daten, eigenes Wallpaper), Versionsangabe 1.0.1
- Wort fuer Wort aufleuchten (Zeit der Zeile nach Wortlaenge verteilt)
- Versionsangabe 1.0.0

## [1.0.0] - 2026-11-12

### Hinzugefügt
- Neues Widget: Songtext (synchron zum laufenden Lied, gesungene Zeile leuchtet auf), Quelle LRCLIB mit lokalem Zwischenspeicher
- Neues Widget: System-Info im Stil von fastfetch (Liquid Glass), fastfetch als optionales Paket

### Geändert
- Widerspruechliche Bildschirmdaten (Qt gegen hyprctl) nie veroeffentlichen, nach 8 s Selbstneustart (max. 2x in 5 min)
- Einstellung 'Nur Text (ohne Glas-Behaelter)', allgemein ueber den Widget-Schluessel no_glass
- Widgets nach dem Start zu gross: Fenster mit falscher Skalierung werden erkannt und neu erzeugt
- Aenderungen erst nach 2 s Stabilitaet uebernehmen (Widgets blieben nach dem Aufwachen aus dem Standby zu gross)
- Bei Fehlschlag ohne Daten schneller erneut versuchen (30 s bis 5 min) statt 15 Minuten warten
- Visualizer sparsamer (30 fps, cava nur bei sichtbarem Widget), Hintergrundbild nicht groesser als Textur, eigene Glas-Presets, Widget-Liste uebersetzt
- Widget-Fenster auf ganze physische Pixel (gebrochene Skalierung), Glas-Texturen mit echtem Pixelverhältnis

## [0.9.0] - 2026-11-08

### Geändert
- Untis-Mock hält 'nächste Woche' wochentagsunabhängig für unveröffentlicht (schlug sonntags fehl)
- README (de/en) und widgets.md auf den aktuellen Stand, bestehende Bilder bleiben
- Builder wird nur noch geladen, solange er offen ist (LazyLoader)
- Liquid Glass: Kantenlinse (Wassertropfen-Look) + Builder-Layout ohne abgeschnittene Elemente
- Stil kopieren/einfügen per Shortcut (Strg+Umschalt+C/V und Strg+C/V), unabhängig davon, welches Element den Fokus hat

## [0.8.0] - 2026-11-04

### Geändert
- Stil kopieren und einfügen (Knöpfe im Glas-Bereich und Strg+Umschalt+C / V), auf mehrere markierte Widgets gleichzeitig

## [0.7.0] - 2026-11-04

### Geändert
- Netzwerk-Widget: alle Farben einstellbar (Download, Upload, WLAN, Ping, Fehler), Theme-Rolle oder eigene Farbe

## [0.6.0] - 2026-11-03

### Hinzugefügt
- Neues Widget Schulfortschritt: Prozent vom Schultag oder von der Schulwoche, gezählt in Stunden des Stundenplans

### Geändert
- README überarbeitet (de/en), docs/ ergänzt, neue Screenshots

## [0.5.0] - 2026-10-23

### Geändert
- Focus-timer: findet die QML-Dateien auch über einen Symlink (Entwickler-Installationen)
- Fokus-Timer: Installer, Deinstallation, Doctor, Tastenkürzel-Vorschläge, README (de/en), NOTICE, CI und Bilder-Skript
- Fokus-Timer: Widget (Ring, Klein/Groß aus der Größen-Tabelle), geteilte Einstellungen (shared) und Texte
- Fokus-Timer: gemeinsamer Dienst (Singleton) mit gespeichertem Zustand, Statistik, Ton, Benachrichtigung und Nicht-stören (WidgetDeck, dunst, mako, swaync, Flag-Datei); IPC-Target focustimer und Befehl focus-timer
- Fokus-Timer: Logik ohne UI (Phasen, Zielzeitpunkt, Wiederherstellung nach Neustart/Standby, Statistik) mit Tests und selbst erzeugtem Ton
- Tools/nested: nie auf die neueste Hyprland-Sitzung ausweichen (konnte die eigene sein); jede Hilfsfunktion sucht die verschachtelte Sitzung neu
- Qsgtiming.sh (Bilder pro Sekunde und Bildzeit über QSG_RENDER_TIMING)
- Bildvergleich (visual-regression.sh) mit gemessener Maske der beweglichen Teile; Animationen über Größen-Zeitverläufe
- Messwerkzeug (Speicher, CPU, Aufwachvorgänge, GPU, Prozess-Starts) für den Test-Aufbau; env.sh findet mehrere verschachtelte Sitzungen

## [0.4.0] - 2026-10-21

### Geändert
- Formel-1-Widget (inoffiziell): nächstes Rennwochenende mit Streckenumriss, Countdown, allen Sessions in Ortszeit, Ergebnis und Wertung
- Größen-Animation: eine zweite Animation stoppt die erste nicht mehr auf halbem Weg
- Linke Widget-Liste scrollt (Scrollbalken), damit auch 'Auf dem Desktop' erreichbar bleibt

## [0.3.0] - 2026-10-21

### Geändert
- Mehrere Monitore: Erkennung mit stabiler Kennung, Monitor-Wahl im Builder, Zuordnung und Layout pro Monitor, Hotplug, Glas pro Monitor, gemeinsame Daten-Feeds
- Wetter-Karte: Icons als echte 3D-Renderings (Blender/Cycles), Ebenen aus 5x3 Blickwinkeln, Hover-Drehung, Schlagschatten, Abschneiden behoben
- Wetter-Karte: neues Widget mit 3D-Icons (Sprite-Ebenen aus eigenem SDF-Renderer), Stunden- und Tagesliste, gemeinsame Daten mit dem Wetter-Widget

## [0.2.1] - 2026-10-19

### Geändert
- Secret-Scan ignoriert generische Konten (root), gitleaks erlaubt den öffentlichen RFC-6238-Testschlüssel
- Musik-Widget: zweiter Stil "Schallplattenspieler"

## [0.2.0] - 2026-10-19

### Geändert
- Ansicht als gespeicherter Zustand, größere Klickflächen, Wochenende, Abruf-Warteschlange
- Bindungsschleife in der Fußzeile behoben
- Secret-Scan: Schema-Name des QR-Codes erlaubt (Schlüssel-/Host-Muster bleiben aktiv)
- Secret-Scan: Platzhalter-Servername erlaubt
- ISO-Zeiten, leere Zeitraster-Beschriftung, unveröffentlichte Folgewoche (-7004), Wochenraster ohne leere Zeilen; Setup-Skript wie Update-Befehl im Terminal
- Secret-Service-Erkennung korrigiert (kein Dienst = 'no')
- Widget Stundenplan (Untis Mobile): Client, Setup, Anzeige, Doku, Tests
- Reiner MIT-Text, damit GitHub die Lizenz erkennt (Hinweis zum Shader steht in NOTICE.md)

## [0.1.0] - 2026-10-18

### Hinzugefügt
- Desktop-Widgets für Hyprland mit Quickshell: Uhr, CPU/RAM, Musik, Visualizer, Netzwerk, Temperaturen, Systemstatus, Luftqualität und Wetter (mit Regen- und Schneepartikeln).
- Zwei Glas-Stile: Frosted Glass und Liquid Glass (Shader, mit Rückfall auf Frosted).
- Visueller Builder mit Raster, Hilfslinien, Mehrfachauswahl, Ausrichten und Verteilen.
- Installationsskript (`install.sh`) mit Paketprüfung, Hyprland-Regeldatei samt Backup, `--dry-run`, `--prefix` und Deinstallation.
- Wetter, Luftqualität und Standort über Open-Meteo (ohne API-Schlüssel); Einheiten und Sprache folgen dem System.
- Update-Weg: `widgetdeck-update`, Update-Hinweis in den Einstellungen, Migrationen für die Einstellungen und Rollback.
- Eigenständig ohne fremde Dotfiles: eigene Icons (keine Icon-Schrift nötig), Schrift-Fallback, feste Standard-Palette (Matugen optional), Wallpaper-Erkennung für awww, swww, hyprpaper, swaybg und wpaperd mit eigener Dateiauswahl.
- Module: Widgets, Builder, Leiste und Benachrichtigungen/Power-Menü (die beiden letzten standardmäßig aus); Warnung vor Konflikten, nichts wird je selbst beendet.
- Einrichtungsassistent beim ersten Start; `widgetdeck-doctor`; Oberfläche und Installer auf Englisch und Deutsch.
- Installer: Prüfung der Hyprland-Config per `--verify-config`, XDG-Pfade, Lua-Config, schreibgeschützte (Nix-)Configs werden nur angezeigt.
- LICENSE, CONTRIBUTING, SUPPORT, Issue-Vorlage und GitHub-Prüfungen (shellcheck, qmllint, Übersetzungen, Secret-Scan).
