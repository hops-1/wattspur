# Farben auf iPhone, iPad und Mac: Abgleich und Vorschlag

Stand: 6.12.2026 (App-Farbe am Mac und Spur magenta gebaut, Rest offen) · Wunsch Nils: „das Farbschema auf iPhone/iPad und Mac in allen Ansichten gleich“ · aus dem Code gelesen, nicht am Bildschirm geprüft

## Schon gleich

Diese Farben kommen aus dem Kit (`MapPalette`) oder aus `Shared/` und sind auf allen Geräten dieselben:

- Strecke gefärbt nach Kurven, Schräglage, Untergrund, Höhe und Steigung
- Vergleich von Fahrten (vier Farben), Kurvenreiche Straßen
- Geplante Tour: Blau (`PlannedTourColor.line`), im Vergleich mit einer Fahrt violett gepunktet, Abweichungen gelb
- Farben der Fahrzeuge

## Abweichungen

| Nr. | Wo | iPhone und iPad | Mac | Wirkung |
|---|---|---|---|---|
| 1 | Farbe der App (Knöpfe, Schalter, Auswahl) | Magenta, `.tint(.track)` | Akzentfarbe des Systems (vom Nutzer gewählt, meist Blau), 94 Stellen mit `accentColor` | Dieselbe App sieht verschieden aus |
| 2 | Spur einer Fahrt in einer Farbe | Magenta (`MapPalette.track`) | Akzentfarbe des Systems (`RouteColors.mac`) | Auf dem Mac ist die Spur blau, am iPhone magenta |
| 3 | „Schon gefahren“ und „Neu“ auf der Karte der Fahrt | nicht vorhanden | Blau (Akzentfarbe) und Orange (`MapPalette.newPaths`), mit Legende „Wege“ | Nur am Mac; Blau ist dasselbe Blau wie die geplante Tour |
| 4 | Diagramme der Fahrt: Tempo, Trittfrequenz, Leistung | Systemfarben Blau, Violett, Orange (`RideChartCarousel`) | Eigene Werte aus `MapPalette.metric*` (0A6ED1, 7A4FC9, C2410C), auch am iPad bei den Trends | Ähnlich, nicht gleich; dunkler Modus anders |
| 5 | Diagramm Höhe | Magenta (Spurfarbe) | eigene Farbe oder nach Steigung | Nicht geprüft, wahrscheinlich anders |
| 6 | Diagramm Schräglage | `.indigo` | `MapPalette`-ähnlich 4C51BF / 8C93FF (`metricLean`) | Ähnlich, nicht gleich |
| 7 | Diagramm Puls | Rot (`.red`) | nicht vorhanden | nur iPhone |
| 8 | Legenden der Karte | Glas, einzeilig (`LegendStyle.compact`) | Material, mehrzeilig | Gestaltung, nicht die Farben |

## Vorschlag zur Vereinheitlichung (Story B-412)

1. **Eine Quelle für alle Farben:** Alles, was heute `.blue`, `.orange`, `.indigo`, `.red` oder `accentColor` für Daten nimmt, liest `MapPalette` (Kit). Neu dort: `metricHeartRate`, `metricElevation`.
2. **Spur:** Magenta auf allen Geräten. `RouteColors.mac` nimmt `MapPalette.track` statt der Akzentfarbe des Systems (Abweichung 2).
3. **Neu und schon gefahren:** „Schon gefahren“ ist die Spur selbst (Magenta), „Neu“ war zuerst Orange. Weil Orange und das Gelborange der Abweichungen sowie Magenta zu nah beieinander lagen, gilt (Entscheidung von Nils, Variante D): Schon gefahren Magenta, Neu tiefes Blau (1F5BD8 / 6FA0FF), Abweichungen Türkis (00B4C8 / 2ED8E8) mit weißem Rand, so breit wie die Spur. Die geplante Tour bleibt violett gepunktet. Der Mac sieht aus wie das iPhone. Am iPhone und iPad kommt „Neue Wege“ später als Eintrag im Menü der Spurfarbe dazu (neue Story), die Mac-Legende „Wege“ passt sich an.
4. **Diagramme am iPhone:** Tempo, Trittfrequenz, Leistung und Schräglage aus `MapPalette`, Höhe und Puls bekommen je ein Paar dort.
5. **App-Farbe am Mac:** Entscheidung Nils am 6.12.2026: **A, Magenta wie am iPhone.** Gebaut (PR 408): `Color.track` am Mac, `.tint(Color.track)` an den Fenstern, die Spur und alle Stellen mit `accentColor` oder `controlAccentColor` nehmen `MapPalette.track`. Punkt 4 ist gebaut (8.12.2026): Diagramme am iPhone und iPad lesen `MapPalette`, dort neu `metricElevation`, `metricLean`, `metricHeartRate`. „Neue Wege“ am iPhone und iPad ist seit dem 14.12.2026 gebaut (B-422): Eintrag im Menü der Spurfarbe mit Legende „Schon gefahren“ / „Neu“, gerechnet nur für die gezeigte Fahrt.

Aufwand: S bis M, kein neues Feld, keine Schema-Änderung.
