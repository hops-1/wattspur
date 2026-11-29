# 42 – Geplante Touren, Teil 1

Stories: B-372, B-373, B-385 und B-386 (iOS 1.7 und Mac 1.11, 26. bis 28.11.2026). Davor: [Lern-Notiz 41](41-weiter-nach-abbruch.md). Handbuch: [Geplante Touren](../user-guide/de/10-planned-tours.md).

## Was gebaut wurde
- **Lesen (B-372):** `PlannedTourReader` im Kern nutzt den GPX-Leser der Fahrten. Er nimmt die Strecke (`trk`), sonst die Route (`rte`), und rechnet Strecke und Anstieg selbst.
- **Erkennen (B-372, V-22):** `GPXContent` sieht sich nur die ersten Punkte an. Ohne Zeiten ist es eine Tour. Fehlt die Zeit in den Metadaten und liegen die Punkte im Mittel mehr als 3 s und 20 m auseinander, sind die Zeiten wohl geschätzt. Dann fragt die App.
- **Speichern (B-372):** `PlannedRoute` ist eine neue Tabelle, `Ride.plannedRouteID` ein neues optionales Feld. Nichts Altes ändert sich. Die Punkte liegen als kompakte Bytes in einem Feld mit eigenem Speicherplatz.
- **iPhone, iPad, Mac (B-373, B-385):** Liste und Detail. Die Linie ist blau, weil die Aufnahme magenta ist. Gelesen wird im Hintergrund, nicht im `body` der Ansicht.
- **Sicherung (B-386):** Die Sicherung kopiert die ganze Datenbank. Die Touren waren darum schon dabei; neu sind nur die Tests.

## Was die Stories gelernt haben
- **Erst eine echte Datei ansehen.** Eine geplante Tour aus komoot hat Zeiten. Die Regel „ohne Zeiten = geplant“ hätte sie als Fahrt gespeichert (V-22).
- **Im Zweifel nichts verschwinden lassen.** Der überwachte Ordner fragt nicht. Bei geschätzten Zeiten anderer Planer nimmt er die Fahrt: Sie steht sichtbar in der Liste und lässt sich löschen.
- **Dieselbe Datei auf zwei Geräten** ergibt nach dem Sync zwei Einträge. `contentKey` (Zahl der Punkte, Länge, Anfang und Ende) führt sie zusammen. CloudKit kennt keine eindeutigen Felder.
- **Ein neuer Typ braucht das Schema in Production.** TestFlight und das DMG sprechen mit Production. Ohne diesen Schritt kommen die Touren dort nicht an. Vorher muss Development vollständig sein (`-WattspurInitCloudKitSchema YES`), sonst fehlt `plannedRouteID`: Diese Version setzt das Feld noch nie.
- **Alte Sicherungen prüfen.** Ein Test baut eine Datenbank mit dem Modell von früher (ohne Touren) und holt sie zurück.

## Swift-Konzepte
- **Aufzählung mit Wert:** `case estimatedTimes(komoot: Bool)` trägt die Zusatzfrage gleich mit.
- **Typisierte Fehler:** `throws(GPXImportError)` sagt in der Signatur, welche Fehler kommen können.
- **Generische Ansicht:** `TourChoiceSheet<Preview: View>` lässt jede App ihre eigene Karte hineingeben. So braucht der Ordner `Shared/` kein MapKit.
- **`@Attribute(.externalStorage)`:** große Daten darf SwiftData neben der Datenbank ablegen, sie werden erst beim Zugriff geladen.

## Nachtrag: Steigung und gekoppelte Stelle (B-392 bis B-395)
Gewünscht von Nils nach dem ersten Test am 29.11.2026.

- **Eine Rechnung, drei Ansichten.** `PlannedTourTrack` im Kern kennt zu jedem Meter der Tour Position, Höhe und Steigung. Karte, Profil und die Zeile mit den Werten fragen alle dort.
- **Wiederverwenden:** Die Steigung kommt aus `RideTrack` (100 m Strecke), die Tour-Karte am Mac ist die Karte der Fahrten. `MapCursor` ist ein Protokoll: Die Karte muss nicht wissen, ob die Stelle zu einer Fahrt oder einer Tour gehört.
- **Glätten braucht Ränder.** Ein Median über fünf Höhen mit einseitigem Fenster am Anfang hätte einen Anstieg dort flach gemacht. Das Fenster schrumpft darum auf beiden Seiten gleich. Ein Test mit gleichmäßigem Anstieg hat das gefunden.
- **Farben an einer Stelle:** Sie stehen im Kern (`RouteSlope`), weil die Karte (`WattspurMap`) und das Profil (`Shared/TourProfile.swift`) dieselben brauchen und `Shared/` kein MapKit kennt.

## Nachtrag: Steigung bei gefahrenen Touren (B-396)
- **Zwei Achsen, eine Regel.** `RideSlope` nutzt dieselben Stufen, dieselbe Glättung (`RouteSlope.smoothed`) und dieselben 100 m wie die geplante Tour. Neu sind nur die Pausen: Dort bricht die Linie, auch im Profil über die Zeit.
- **Karte und Profil fragen dieselbe Stelle:** Jedes Stück im Profil bekommt die Steigung in seiner Mitte, so passt die Farbe zur Karte.
- **`ChartContent`:** `SlopeMarks` in `Shared/TourProfile.swift` ist ein eigener Baustein für Diagramme, wie eine `View` für die Oberfläche.

## Selbst nachprüfen
1. `swift test --no-parallel --filter Planned` im Paket `WattspurKit`: 35 Tests grün.
2. Die Mac-App mit `-WattspurDemoTours YES` oder die iPhone-App im Simulator mit `-WattspurDemoTours 5` starten: Es erscheinen erfundene Touren.
