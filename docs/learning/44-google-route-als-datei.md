# 44 – Google-Maps-Route als Datei

Stories: V-27, V-28, B-390, B-404 und B-405 (iOS 1.8.1, 30.11. und 1.12.2026). Davor: [Lern-Notiz 43](43-navigation-und-3d-karte.md). Handbuch: [Eine Route aus Google Maps](../user-guide/de/10-planned-tours.md#eine-route-aus-google-maps).

## Was gebaut wurde
- **Planung:** Aus dem Link selbst zu rechnen wurde verworfen. Apples Vertrag erlaubt nicht, berechnete Routen zu speichern; über Googles Dienst dürfte eine Route nur 30 Tage bleiben (BACKLOG, „iOS 1.8.1“).
- **Hinweis (B-390):** `SharedItem` erkennt Google-Maps-Links; die Teilen-Erweiterung erklärt den Weg über eine Datei.
- **Test-Schalter (B-404):** Die App zeigt einen Web-Umwandler, die Nutzerin oder der Nutzer bedient ihn selbst, Wattspur fängt nur die GPX-Datei auf. `RouteConverter` und `RouteLinkDrop` im Kern, `iOS/RouteConverterSheet.swift`.
- **Pfeil-Fix (B-405):** Die Spitze eines winzigen Rückschritts zählt nicht mehr.

## Was die Stories gelernt haben
- **Erst lesen, dann planen.** Die Bedingungen der Dienste haben den ersten Plan umgeworfen, bevor Code entstand.
- **Echte Dateien finden echte Fehler.** Ein halber Meter Rückschritt ließ zwei Drehungen zu mehr als einer halben Drehung zusammenzählen: Aus „links“ wurde „Kehre rechts“. Erfundene Testlinien waren dafür zu sauber.
- **Tests gegen eine erfundene Gegenstelle.** Für die Web-Ansicht gibt es im Debug-Build `-WattspurDemoConverterPage`: Eine Seite auf dem Mac ersetzt den Umwandler, kein Test ruft den fremden Dienst auf.
- **`.gitignore` bedenken.** `*.gpx` ist ausgeschlossen; eine neue erfundene Test-Datei braucht `git add -f`. Lokal liefen die Tests, in der sauberen Kopie nicht.

## Swift-Konzepte
- **`WKDownload` mit `async`-Delegate:** Die Web-Ansicht fragt, wohin die Datei soll, und meldet, wann sie fertig ist.
- **`UIViewRepresentable` mit `Coordinator`:** So kommt eine UIKit-Ansicht in SwiftUI; der Coordinator ist ihr Delegate.
- **`UserDefaults(suiteName:)`:** Einstellungen der App Group lesen App und Erweiterung gemeinsam; `@AppStorage(…, store:)` bindet einen Schalter daran.
- **`Regex`-Literal mit `wholeMatch`:** Der ganze Rechnername muss passen, sonst gälte `google.example.com` als Google.
- **Wert im Kern, Wirkung in der App:** `RouteConverter.step(to:tapped:download:)` entscheidet ohne Web-Ansicht und lässt sich mit erfundenen Adressen prüfen.

## Selbst nachprüfen
1. `swift test --no-parallel --filter 'TurnInstructions|RouteConverter|RouteLinkDrop|SharedItem|PlannedTourReader'` im Paket `WattspurKit`: alle Tests grün.
2. Die iPhone-App im Simulator mit `-WattspurDemoRouteLink <erfundener Google-Link> -WattspurDemoConverterPage <Seite auf dem Mac>` starten: Das Blatt zeigt die Seite.
