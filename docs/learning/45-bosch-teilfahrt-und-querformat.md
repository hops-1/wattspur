# 45 – Eine Fahrt aus Bosch und Aufnahme, Knöpfe im Querformat

Stories: B-406 und B-407 (iOS 1.8.2, 1.12.2026). Davor: [Lern-Notiz 44](44-google-route-als-datei.md). Handbuch: [iPhone und iCloud](../user-guide/de/09-iphone-and-icloud.md).

## Was gebaut wurde
- **B-406:** `RecordingPartsService` verbindet Bosch-Fahrten, die nur einen Teil einer Aufnahme abdecken, mit deren Rest. Eine spätere Bosch-Datei ersetzt den Rest.
- **B-407:** Quer gilt `ignoresSafeArea` nur noch für die Karte und die Höhen-Legende. Pfeil und Kompass stehen links neben dem Knopf für den Kartenstil.

## Was die Stories gelernt haben
- **Eine Schwelle hat zwei Seiten.** „Strecke ±10 %“ schützt vor falschen Treffern, ließ aber eine Bosch-Datei durchfallen, die zehn Minuten früher endete. Der Vergleich über die **gemeinsame Zeit** passte dagegen auf wenige Meter.
- **Mit den echten Dateien nachrechnen.** Ein Wegwerf-Test außerhalb des Repos zeigte in einer Minute, welche Regel nicht griff, und später, dass jede Reihenfolge eine Fahrt ergibt.
- **Neue Teile brauchen eine eigene Quelle.** Hätte der Rest die ganze Aufnahme als Datei, käme beim nächsten Neu-Lesen (neue Parser-Version) alles doppelt zurück. Darum schreibt `GPXWriter` dem Rest eine eigene Datei, ohne neues Datenfeld.
- **Nicht nachgestellt bleibt offen.** Die Knöpfe reagierten im Simulator. Behoben wurden zwei sichtbare Mängel; ob das den Fehler am Gerät löst, zeigt erst der Test.

## Swift-Konzepte
- **Safe Area:** der Teil des Bildschirms ohne Kameraaussparung, runde Ecken und Home-Strich. `ignoresSafeArea(edges:)` gilt für genau die Ansicht, an der es steht; was danach als `overlay` kommt, bleibt innerhalb.
- **Auto-Layout aus Swift:** Zwei Sätze von `NSLayoutConstraint` (darunter, daneben) werden je nach Ausrichtung an- und abgeschaltet.
- **Vorher prüfen, dann schreiben:** `filling(of:)` rechnet alles aus, ohne die Bibliothek zu ändern. Erst wenn nichts überlappt, wird eingefügt.
- **Optionale Ketten:** `joinCompleteParts(of:) ?? fill(…)` probiert die alte Regel und nur sonst die neue.

## Selbst nachprüfen
1. `swift test --no-parallel --filter RecordingParts` im Paket `WattspurKit`: alle Tests grün.
2. Die iPhone-App im Simulator starten, eine Aufnahme beginnen und das Gerät drehen: Knöpfe mit Abstand zum Rand, Pfeil links neben dem Kartenstil.
