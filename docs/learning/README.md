# Lern-Notizen

Zu jeder Story steht hier kurz: **was** gebaut wurde, **warum** so und **welche Swift-Konzepte** dahinterstecken (Definition of Done, Backlog). Die Notizen sind zum Verstehen gedacht, nicht als Referenz-Doku.

| # | Thema | Stories |
|---|---|---|
| [01](01-fit-decoder.md) | FIT-Dateien lesen: Binärformat, Decoder, Tests | B-002, B-004, B-005 |
| [02](02-datenmodell-import.md) | Datenmodell mit SwiftData, Import, Duplikate, Papierkorb | B-003, B-007, B-010 … B-015, B-024 |
| [03](03-tour-detail.md) | Tour-Detail: Karte, Diagramme, Formatierung | B-016 … B-020 |
| [04](04-oberflaeche.md) | Fensteraufbau, eigene Seitenleiste, Liste, Lokalisierung | B-008, B-011, B-021, B-022, B-006 |
| [05](05-auswertung.md) | Auswertung: Summen, gewichtete Mittel, Balken, Trends, Mehrfachauswahl | B-030 … B-034 |
| [06](06-import-ordner.md) | Überwachter Ordner, Import-Protokoll, Einstellungen, Einrichtungsassistent, Profil | B-040 … B-044, B-027, B-029, B-049 |
| [07](07-barrierefreiheit.md) | Barrierefreiheit: VoiceOver, Audio Graphs, Tastatur, Kontraste | B-025 |
| [08](08-icon-dmg.md) | App-Icon (Icon Composer) und ad-hoc signiertes DMG | B-046 |
| [09](09-beispielfahrt.md) | Beispielfahrt: FIT-Datei anonymisieren und mitliefern | B-028, V-05 |
| [10](10-handbuch.md) | Benutzerhandbuch EN/DE und Demo-Modus für Screenshots | B-080 |
| [11](11-fahrten-zusammenfuegen.md) | Fahrten zusammenfügen und wieder trennen: Selbstbeziehung in SwiftData, Summen aus Teilen | B-095 |
| [12](12-teaser-seitenleiste.md) | Teaser in der Seitenleiste: neue Bereiche ankündigen, ohne Daten vorzutäuschen | B-111 |
| [13](13-tourenvergleich.md) | Tourenvergleich: Kennzahlen als `enum`, bester Wert, gewichteter Schnitt, Diagramme übereinander | B-098 … B-103 |
| [14](14-highlights.md) | Highlights: Ortsdatum, Serie, Rekorde, Hinweis nach jedem Import, Ziele in SwiftData | B-050 … B-053 |
| [15](15-tipp-mehrfachauswahl.md) | Tipp zur Mehrfachauswahl: einmal zeigen, dann für immer weg (`@AppStorage`) | B-113 |
| [16](16-gpx-export.md) | GPX-Export: XML von Hand schreiben, Erweiterungen, Segmente je Teil, Rundreise im Test | B-112 |
| [17](17-karte-aller-fahrten.md) | Karte aller Fahrten: Routen vereinfachen, kompakt speichern, Vorschau in der Liste, eigene MapKit-Zeichnung, Kacheln für den Ausschnitt | B-104, B-064, B-106, B-107, B-114 |
| [18](18-bikes-datenmodell.md) | Mehrere Bikes: Datenmodell, aktives Bike, Kennzahlen, Umstieg aus 1.4 | B-074 |
| [19](19-bereich-profil.md) | Bereich „Profil“: Kacheln, Bike-Editor, selbst gezeichnete Symbole, Foto verkleinern | B-134 |
| [20](20-bike-zuordnen.md) | Fahrten einem Bike zuordnen: Menü „Import für“, Zuweisen mit ⌘Z, Bike im Tour-Detail | B-135 |
| [21](21-bike-anzeige.md) | Das Bike zeigen: Symbol in der Liste, Zeile im Vergleich, PDF, `<desc>` im GPX | B-136 |
| [22](22-bike-filter.md) | Bike-Filter je Bereich: gemerkt, Ziele über alle Bikes, Karte (B-110) | B-137, B-110 |
| [23](23-kalorien-mit-profil.md) | Kalorien „mit Profil“: Grundumsatz nach Mifflin-St Jeor, Rückfall, Einstellung (Gerüst) | B-067 |
| [24](24-umstieg-erststart.md) | Umstieg auf 1.5: Hinweis nach dem Update, Schritt „Erstes Bike“ im Assistenten | B-138 |
| [25](25-architektur-aufraeumen.md) | Architektur aufräumen: Sicherheits-Fix, zwei Module, Dienste, geteilte Bibliothek, Einstellungen, Start | B-162 … B-169 |
| [26](26-aehnliche-strecken.md) | Ähnliche Strecken: Rasterindex, Ähnlichkeit in beide Richtungen, Suche im Hintergrund, Verlauf, beste Minute | B-116 … B-120, B-122 |
| [27](27-gespeicherte-strecken.md) | Gespeicherte Strecken: berechnete Mitgliedschaft, Migration mit neuer Tabelle, Mediathek-Backup, Hilfe-Menü | B-121, P-22, B-084 |
| [28](28-kartenstile.md) | Kartenstile: Kacheln von OpenStreetMap, Regeln der Server, PDF aus Kacheln, Fenster „Karte anpassen“, Kalendertag als Filter, Doku, die sich selbst prüft | B-061, B-130, B-177 |
| [29](29-kurvigkeit-und-steigung.md) | Steigung im Diagramm, Lastenrad, Kurvigkeit mit Grenzen aus echten Fahrten, kurvige Straßen aus KMZ-Dateien | B-200, B-201, B-180 bis B-183, B-202, V-13 |
| [30](30-ios-app.md) | iOS-App 0.1: zweites Target, Übersicht mit Kacheln (Liquid Glass, `Map`), Checks für iOS, Anleitung „aufs iPhone“ mit kostenloser Apple-ID | B-204 bis B-207 |
| [31](31-ios-0-2.md) | iOS-App 0.2: Austausch über den iCloud-Ordner, Stand vom Mac, Fahrtenliste und Höhenprofil, GPS-Aufnahme mit Absturzschutz, Bike in der GPX | V-14, B-178, B-208 bis B-214 |
| [32](32-testflight.md) | TestFlight: App in App Store Connect, Archiv hochladen, Tester einladen, Datenschutzangaben „Keine Daten erhoben“ (vorbereitet) | B-219 |
| [33](33-iphone-datenbank.md) | Eigene Datenbank auf dem iPhone hinter einem Schalter, Aufnahme wird Fahrt, Papierkorb (vorbereitet) | B-216, B-217 |
| [34](34-review.md) | Review vor dem nächsten großen Schritt: acht Bereiche, 66 Funde, 18 kleine PRs, was das zweite Gerät ändert | B-250 bis B-261 |
| [35](35-review-sicherheit.md) | Review Architektur und Sicherheit: 54 Funde, Speicher-Grenzen für Dateien, Kopien zwischen Mac und iPad, Datenschutztext, Abdeckung richtig messen | B-343 bis B-352 |
| [36](36-gemeinsame-texte.md) | Gemeinsame Texte für Mac und iPad: Ordner `Shared/` statt Kopien, eigene Formate statt `RideFormat` der App, Prüfung auf doppelte Dateinamen | B-355 |
| [37](37-carplay.md) | CarPlay als Driving-Task-App: Berechtigung, zweite Szene, ruhige Tafel; ein Namensvorschlag aus Orten und Startzeit für jede Aufnahme | B-340, B-327, B-368 |
| [38](38-robuster.md) | Robuster: Schema-Abdruck im Test, Lesefehler statt `try?`, Test-Server für Kartenkacheln, Kopieren in der Teilen-Erweiterung, Link der Live-Aktivität für CarPlay | B-353 bis B-361, B-379 |
| [39](39-kein-neuladen-bei-aufnahme.md) | Kein Neuladen während der Aufnahme: Watchdog `0x8BADF00D`, Auslöser im sysdiagnose, `ReloadHold` | B-380 |
| [40](40-leichter-im-hintergrund.md) | Leichter im Hintergrund: `LibraryReading` und `@ModelActor`, Speicher messen mit `footprint`, Karte im Hintergrund abbauen | B-381, B-382 |
| [41](41-weiter-nach-abbruch.md) | Weiter nach dem Abbruch: Speicherberichte von iOS lesen, Aufnahme beim Start fortsetzen, Live-Aktivität übernehmen, CarPlay Simulator mit dem iPhone am Kabel | B-383, B-384 |
| [42](42-geplante-touren.md) | Geplante Touren: GPX mit geschätzten Zeiten erkennen, neue CloudKit-Tabelle, Doppel nach dem Sync, alte Sicherungen im Test | B-372, B-373, B-385, B-386 |
| [43](43-navigation-und-3d-karte.md) | Navigation entlang einer geplanten Tour und 3D-Karte: Spike zu Abbiegehinweisen, Position auf der Linie, Tour im Aufnahme-Protokoll, Kamera in MapKit | V-26, B-374, B-375, B-377 |
| [44](44-google-route-als-datei.md) | Google-Maps-Route als Datei: Bedingungen der Dienste, Web-Ansicht mit Download, App Group, ein falscher Pfeil durch einen winzigen Rückschritt | V-27, V-28, B-390, B-404, B-405 |
| [45](45-bosch-teilfahrt-und-querformat.md) | Eine Fahrt aus Bosch-Datei und Aufnahme, Knöpfe der Aufnahme im Querformat: Safe Area und Auto-Layout | B-406, B-407 |
| [46](46-hoehenprofil-voraus.md) | Höhenprofil der kommenden Strecke: zwei Höhenquellen verbinden, Glätten, zwei Reihen in Swift Charts | B-408 |
| [47](47-navigation-fertig.md) | Navigation fertig: Live-Aktivität in Stufen, Rückweg als Luftlinie, Tour gegen Fahrt, Vergleich in der Karte | B-376, B-378, B-409, B-411 |

**Begriffe, die oft vorkommen**
- **Swift Package (`WattspurKit`)**: ein eigenständiges Code-Modul ohne Oberfläche. Es lässt sich mit `swift test` allein testen und später unverändert in der iOS-App nutzen.
- **SwiftUI**: Oberflächen werden beschrieben („so soll es aussehen“), nicht Schritt für Schritt gezeichnet. Ändern sich Daten, zeichnet SwiftUI die betroffenen Teile neu.
- **Swift Testing** (`import Testing`, `@Test`, `#expect`): das moderne Test-Framework von Apple.
