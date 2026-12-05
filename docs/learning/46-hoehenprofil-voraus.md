# 46 – Das Höhenprofil der kommenden Strecke

Story: B-408 (iOS 1.8.3, 5.12.2026). Davor: [Lern-Notiz 45](45-bosch-teilfahrt-und-querformat.md). Handbuch: [Geplante Touren](../user-guide/de/10-planned-tours.md).

## Was gebaut wurde
Beim Navigieren zeigt das Profil **Höhe** der Aufnahme das Gefahrene in Rosa und den Rest der Tour in Grau. Die Rechnung steht in `TourHeights` (Paket `WattspurKit`), die Oberfläche zeichnet nur.

## Was die Story gelernt hat
- **Zwei Höhenquellen passen nie genau.** Die Tour bringt Höhen aus einem Geländemodell mit, das iPhone misst eigene. Statt beide nebeneinander zu zeigen, wird die Tour so weit nach oben oder unten geschoben, dass sie an den letzten gemessenen Wert anschließt.
- **Glätten wie an anderer Stelle.** Der erste Versuch mit einem Median fester Breite verzerrte Touren mit wenigen Punkten. `RouteSlope.smoothed`, das auch das Tour-Detail nutzt, tut das nicht.
- **Der Rest kommt aus der Navigation.** `RouteGuidance` weiß schon, wie weit es noch ist. Daraus folgt die Stelle, ab der das Grau beginnt, auch abseits der Route.
- **Der Simulator hat keine Höhe.** Zum Ansehen standen kurz erfundene Werte im Code, die nicht eingecheckt wurden.

## Swift-Konzepte
- **`init?`:** Ein Initialisierer, der `nil` liefern darf. Eine Tour ohne Höhen ergibt kein `TourHeights`, und die Oberfläche bleibt, wie sie war.
- **`Task.detached`:** Die Rechnung läuft neben der Oberfläche und gibt hier zwei Ergebnisse als Tupel zurück.
- **Swift Charts, `series:`:** Zwei Reihen im selben Diagramm bleiben getrennte Linien.
- **`@ChartContentBuilder`:** Eine eigene Funktion, die Diagramm-Marken liefert, damit beide Reihen denselben Code nutzen.
- **Binäre Suche:** Die Höhe an einer Stelle wird in der sortierten Liste der Entfernungen gesucht und zwischen zwei Punkten interpoliert.

## Selbst nachprüfen
1. `swift test --no-parallel --filter TourHeights` im Paket `WattspurKit`: alle Tests grün.
2. Die iPhone-App im Simulator starten, eine erfundene Tour mit Höhen navigieren: Die Tour erscheint unter **Höhe** in Grau.
