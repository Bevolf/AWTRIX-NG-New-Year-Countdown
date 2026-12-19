# AWTRIX NG – New Year Countdown

![Vorschau](preview.png)

Silvester-Countdown mit Feuerwerk für **AWTRIX NG** (32×8, z. B. Ulanzi TC001). Das Script läuft als Berry-App auf der Uhr und zählt bis zum nächsten 1. Januar um 00:00 Uhr herunter. Die Anzeige wird zum Jahreswechsel hin immer dramatischer, und um Mitternacht gibt es Feuerwerk und einen "HAPPY NEW YEAR"-Lauftext.

> *English:* A New Year's Eve countdown with fireworks for AWTRIX NG. It shows days and hours until midnight, takes over the display shortly before the new year, and celebrates with fireworks afterwards. Only shown in the app rotation for the last X days (configurable).

## Was macht das Script?

Je nachdem, wie viel Zeit bis Mitternacht bleibt, wechselt die Anzeige:

| Restzeit | Anzeige |
|---|---|
| mehr als 24 Stunden | Feuerwerks-Icon links, rechts im Wechsel **Tage + Stunden** (`12d 05h`) und **Stunden + Minuten**. Der Balken unten füllt sich in den letzten 23 Tagen. |
| unter 24 Stunden | `HH:MM:SS` mit Fortschrittsbalken |
| unter 60 Minuten | große `MM:SS`-Anzeige mit funkelnden Eck-Pixeln und Balken |
| unter 60 Sekunden | große Sekundenzahl, die ihre Farbe von Cyan nach Magenta ändert |
| letzte 10 Sekunden | riesige Ziffern mit Farbverlauf und Burst-Effekt bei jeder Sekunde |
| Mitternacht | Lichtblitz, Explosion und große `0` |
| danach | Feuerwerk, Lauftext `HAPPY NEW YEAR 2027!` und die neue Jahreszahl im Wechsel |

Der Look ist ein Neon-Farbschema aus Magenta, Cyan und Violett.

### Anzeige nur kurz vor Silvester

Mit der Option **Anzeigen ab x Tagen vorher** erscheint die App erst in den letzten X Tagen in der Rotation. Davor wird sie übersprungen (im Apps-Tab steht dann *skipped*). Mit `0` ist sie das ganze Jahr sichtbar. Das Skipping läuft über `should_show()`, `loop()` und die Timer laufen währenddessen normal weiter.

### Takeover vor Mitternacht

Ab einer einstellbaren Zeit vor Mitternacht (Standard: 60 Minuten) übernimmt die App das Display und pausiert die Rotation. So verpasst du den Countdown nicht. Nach der Feier wird die Rotation wieder freigegeben, und der Countdown auf das nächste Jahr beginnt.

### Demo-Modus

Der Demo-Modus spielt alle Phasen in einer 50-Sekunden-Schleife durch. Er lässt sich in den Einstellungen oder mit dem **Select-Button** der Uhr ein- und ausschalten. Praktisch zum Ausprobieren, ohne bis Silvester zu warten.

## Einstellungen

| Option | Standard | Bereich | Beschreibung |
|---|---|---|---|
| `showdays` | 30 | 0–365 Tage | App nur in den letzten X Tagen anzeigen (`0` = immer) |
| `takeover` | 60 | 0–240 Min. | Display so viele Minuten vor Mitternacht übernehmen (`0` = aus) |
| `celebrate` | 15 | 1–60 Min. | Dauer der Feier nach Mitternacht |
| `blink` | aus | an/aus | Doppelpunkte blinken lassen |
| `demo` | aus | an/aus | Demo-Modus |

## Installation

1. Öffne das Web-UI deiner AWTRIX-NG-Uhr und gehe zu den Scripts.
2. Lege ein neues Script an und füge den kompletten Inhalt von [`new_year_countdown.be`](new_year_countdown.be) ein.
3. Speichern, fertig. Die Optionen erscheinen im Apps-Tab über das ⚙-Symbol der App.

## Hinweise

- Ist die Uhrzeit der Uhr noch nicht synchronisiert, zeigt die App `TIME` an.
- Der Button **Show** im Web-UI, die API und der MQTT-Befehl `apps/switch` ignorieren `should_show()`. Zum Testen den Demo-Modus nutzen oder die Rotation selbst zur App kommen lassen.
- Ist `takeover` größer als `showdays`, hat das Takeover Vorrang.
- Das Vorschaubild ist eine Simulation der Display-Logik (32×8 Pixel), kein Foto der Uhr.

## Credits

- Ursprüngliches Script: **Custom Flow**
- Erweitert (Option "Anzeigen ab x Tagen", Neon-Farbschema): **Benjen Zareth**
