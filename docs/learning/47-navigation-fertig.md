# 47 – Navigation fertig: Hinweis, Rückweg, geplant gegen gefahren

Stories: B-376, B-378, B-409 (iOS 1.9, Mac 1.12, 6.12.2026). Davor: [Lern-Notiz 46](46-hoehenprofil-voraus.md). Handbuch: [Geplante Touren](../user-guide/de/10-planned-tours.md).

## Was gebaut wurde
- **Live-Aktivität:** `ActivityRoute` (Paket `WattspurCore`) macht aus dem, was die Navigation zeigt, einen kleinen Zustand für die Aktivität. Er sagt auch, wann sofort aktualisiert werden muss (Stufen 500, 200, 50 m).
- **Rückweg:** `RouteGuidance.Back` liefert Richtung und Luftlinie zum nächsten Punkt der Route, der noch vor dir liegt; `Compass` benennt die Richtung.
- **Geplant gegen gefahren:** `TourComparison` legt Tour und Fahrt auf Punkte alle 10 m und findet Umwege, Abkürzungen und nicht gefahrene Stücke.

## Was die Stories gelernt haben
- **iOS drosselt Live-Aktivitäten.** Darum wird nur an Stufen und bei einem neuen Hinweis sofort aktualisiert, sonst im gewohnten Takt.
- **Die Aktivität kennt die Fahrtrichtung nicht.** Sie nennt die Himmelsrichtung; die App dreht den Pfeil zum Kurs.
- **Luftlinie ist ehrlich.** Der Rückweg verspricht keine Straße; ein Weg wäre ein Dienst (B-410).
- **Gleiche Karte, zwei Apps.** Das Paket für Karten darf kein SwiftUI; darum liegt dort nur der Bildausschnitt, die Ansichten in je einer App.

## Selbst nachprüfen
1. `swift test --no-parallel` im Paket `WattspurKit`: alle Tests grün.
2. Mit einer erfundenen Tour im Simulator navigieren und die Route verlassen: orange Linie und Zeile mit Richtung.

## Nachtrag 1.9.1: der Vergleich in der Karte (B-411)
- **Gleiche Rechnung, andere Ansicht.** `TourComparison` blieb, wie sie war; nur das eigene Blatt mit eigener Karte ist weg. Die Karte der Fahrt zeichnet die Tour und die Abweichungen als zwei weitere Überzüge, deshalb gelten alle Kartenstile.
- **`@Observable` als Brücke.** `RideTourModel` liest Fahrt und Tour einmal und rechnet neben der Oberfläche; die Karte und die Karte „Planned vs. Ridden“ lesen dasselbe Modell, damit der Schalter beide ändert.
- **Ein Vorschlag braucht zwei Schwellen.** Nur „viel von der Fahrt liegt auf der Tour“ passt auch für ein kurzes Stück einer langen Tour; darum muss auch die Hälfte der Tour gefahren sein (`TourSuggestion`).
