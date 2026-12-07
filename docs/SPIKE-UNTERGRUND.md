# Spike V-25: Untergrund und Kurvigkeit einer geplanten Tour

Stand: 5.12.2026 · Vorarbeit für B-400 · kein App-Code

## Ergebnis in einem Satz

**Beides geht auf dem Gerät: die Kurvigkeit ohne jeden Dienst aus der Linie, der Untergrund aus Vektorkacheln von OpenFreeMap, die Wattspur selbst der Linie zuordnet, allerdings nur als „befestigt“, „unbefestigt“ und „ohne Angabe“.**

## Empfehlung

1. **Quelle: OpenFreeMap** (Vektorkacheln im OpenMapTiles-Schema), Zuordnung in `WattspurCore`.
2. **Nur auf Knopfdruck**, mit einem Satz dazu, was das Gerät verlässt, und neuem Absatz in `PRIVACY.md`.
3. **Ehrlich anzeigen:** drei Anteile, „ohne Angabe“ wird nicht geraten. „Befestigt“ enthält auch Kopfsteinpflaster; „rau“ gegen „glatt“ gibt diese Quelle nicht her.
4. **Vor dem Bau** den Betreiber fragen, ob das Laden der Kacheln entlang einer Tour erlaubt ist (siehe „Bedingungen“). **Erledigt 7.12.2026: erlaubt** (siehe „Antwort des Betreibers“).
5. **Kurvigkeit** kann unabhängig davon und zuerst kommen.

## Wahl für Nils

**Gewählt am 6.12.2026: A, OpenFreeMap.** Die Anfrage an den Betreiber (Entwurf unten) schickt Nils vor dem Bau.

| Wahl | Was Wattspur zeigt | Was das Gerät verlässt | Kosten | Aufwand (geschätzt) |
|---|---|---|---|---|
| **A: OpenFreeMap (Empfehlung)** | befestigt, unbefestigt, ohne Angabe | Kachelnummern entlang der Tour und die IP-Adresse | keine | M bis L |
| B: eigene Wegedaten auf dem Gerät (BRouter-Dateien) | vermutlich feiner, nicht geprüft | nur, welches Gebiet von 5° × 5° geladen wird | keine, aber 10 bis 250 MB je Gebiet | L, mit eigenem Spike |
| C: bezahlter Zuordnungs-Dienst | je nach Dienst feiner, nicht geprüft | die ganze Linie der Tour | ab etwa 20 US-Dollar (Stadia) oder 69 Euro (GraphHopper) im Monat | M |
| D: nur Kurvigkeit, B-400 ohne Untergrund | Kurvigkeit | nichts | keine | S |

## Wie geprüft wurde

- Bedingungen und Datenschutz auf den Seiten der Anbieter gelesen (5.12.2026).
- Versuch mit Wegwerf-Skripten außerhalb des Repos in **drei beliebig gewählten Gebieten** in Deutschland (Stadt, Land, Mittelgebirge), je etwa 4 × 5 km, ohne Bezug zu echten Fahrten.
- **Erfundene Touren:** zufällige Wege von 8 bis 15 km entlang der Wege aus OpenStreetMap, auf wenige Punkte ausgedünnt (Median 48 bis 122 m Abstand, komoot hatte in V-22 37 m) und um etwa 1,5 m verrauscht.
- Verglichen wurde mit den Merkmalen aus OpenStreetMap (über Overpass). Ob OpenStreetMap draußen stimmt, ist **nicht** geprüft, und eine echte komoot-Tour auch nicht.
- Das Mittelgebirge fehlt im Vergleich und im Zuordnungs-Versuch: Der öffentliche Overpass-Server lehnte dreimal wegen Überlast ab. Für das Gebiet gibt es nur die Zahlen aus den Kacheln.

## Befunde

### Wie oft der Belag eingetragen ist

Anteil der Weglänge mit dem Merkmal `surface`:

| Wegart | Stadt (OSM) | Land (OSM) | Mittelgebirge (Kacheln) |
|---|---|---|---|
| alle Wege | 86 % | 73 % | 87 % |
| Straßen | 100 % | 89 % | 100 % |
| Feld- und Waldwege (`track`) | 96 % | 72 % | 83 % |
| Pfade (`path`) | 92 % | 75 % | 93 % |
| Zufahrten (`service`) | 51 % | 41 % | 65 % |

- Die Kacheln geben fast dieselben Anteile wie OpenStreetMap selbst (Stadt 85 %, Land 74 %).
- Die Gebiete sind klein und zufällig. Zum Vergleich: Die Datensatz-Arbeit [StreetSurfaceVis](https://www.nature.com/articles/s41597-024-04295-9) nennt für August 2024 nur 52 % der Straßenabschnitte in Deutschland mit `surface`.
- `tracktype` fehlt in den Kacheln. Auf dem Land hätte es zusätzlich 11 % aller Wege (20 % der Feld- und Waldwege) eine Angabe gegeben.
- Raten nach der Wegart ginge bei Straßen (97 bis 100 % der eingetragenen befestigt) und bei Feld- und Waldwegen (1 bis 10 %), bei Pfaden nicht (6 % auf dem Land, 69 % in der Stadt).

### Zuordnung auf dem Gerät

Je 25 erfundene Touren, Regel: alle 10 m der nächste Weg im Umkreis von 15 m mit ähnlicher Richtung, danach geglättet.

| Gebiet | Abweichung beim Anteil „befestigt“ (Median / 90 %) | gleiche Angabe an derselben Stelle |
|---|---|---|
| Stadt | 0,1 / bis 0,6 Prozentpunkte | etwa 100 % |
| Land | 0,8 / bis 10 Prozentpunkte | 94 bis 96 % |

- Eine Stelle ohne passenden Weg gab es im Median keine.
- Zufahrten waren hier aus den Touren ausgenommen. Mit ihnen liefen einzelne Zufallstouren lange über Betriebsgelände, deren Belag in den Kacheln fehlte; dann lag die Abweichung in der Stadt bei bis zu 35 Prozentpunkten.
- Die einfache Regel reicht für Anteile. Für eine gefärbte Linie auf der Karte sollte sie parallele Wege (Radweg neben Straße) besser trennen; wie oft das schiefgeht, ist nicht gemessen.
- Rechenzeit und Speicher in Swift sind nicht gemessen.

### Datenmenge

20 Kacheln (Zoomstufe 14, etwa 1,5 km Kantenlänge) waren in der Stadt 2,4 MB, auf dem Land 0,1 MB. Für eine Tour von 100 km sind das grob geschätzt 100 bis 150 Kacheln und 1 bis 15 MB.

### Kurvigkeit

Gerechnet mit dem vorhandenen `CurvatureAnalyzer`, ausgedünnte Linie gegen die volle:

| Punktabstand (Median) | Abweichung der Kurven je km (Median) | größte Abweichung | gleiche Reihenfolge der Touren (Rangkorrelation) |
|---|---|---|---|
| 48 bis 55 m | 0 % | 4 % | 0,99 bis 1,00 |
| 94 bis 108 m | 0 bis 1 % | 7 % | 1,00 |
| 166 bis 186 m | 2 bis 6 % | 22 % | 0,95 bis 0,99 |

- **Die Punkte einer Planung reichen.** Voraussetzung: Die Linie wird vorher auf kurze Schritte aufgefüllt, denn `CurvatureAnalyzer` trennt bei Sprüngen über 100 m und bei Zeitlücken über 30 s; eine geplante Tour bekommt dafür gleichmäßige künstliche Zeiten.
- Offen: Die Grenzen „kurvig“ (ab 190) und „sehr kurvig“ (ab 270) stammen aus gefahrenen Fahrten mit GPS-Rauschen. Ob sie zu geplanten Linien passen, muss man an echten Paaren aus Tour und Fahrt prüfen.

## Quellen im Einzelnen

| Quelle | Belag | Bedingungen (gelesen 5.12.2026) | Urteil |
|---|---|---|---|
| [OpenFreeMap](https://openfreemap.org/) | `surface` nur als befestigt / unbefestigt ([Schema](https://github.com/openmaptiles/openmaptiles/blob/master/layers/transportation/transportation.yaml)) | frei, auch gewerblich, kein Schlüssel, keine Grenze, keine Zusage zur Verfügbarkeit; Quellenangabe Pflicht | **gewählt als Empfehlung** |
| [Overpass](https://wiki.openstreetmap.org/wiki/Overpass_API) (öffentlich) | alle Merkmale | in Apps stark abgeraten, gewerblich fast immer gegen die Regeln | scheidet aus |
| [GraphHopper](https://www.graphhopper.com/pricing/) | laut Anbieter als Zusatz je Abschnitt, nicht geprüft | frei nur nicht gewerblich, sonst ab 69 Euro im Monat | nur bei Wahl C |
| [Stadia Maps](https://stadiamaps.com/pricing/) | nicht geprüft | frei nur nicht gewerblich, sonst ab 20 US-Dollar im Monat | nur bei Wahl C |
| Valhalla auf dem FOSSGIS-Server | `trace_attributes` kann Belag liefern (Doku) | Nutzungsbedingungen ließen sich nicht abrufen; laut Drittquellen nicht für Apps Dritter | nicht verwendet |
| openrouteservice | nicht geprüft | Bedingungen ließen sich nicht abrufen | offen |
| [BRouter](https://github.com/abrensch/brouter) | ob die Dateien `surface` und `tracktype` hergeben, nicht geprüft | MIT; Dateien je 5° × 5° (um Mitteleuropa etwa 10 bis 250 MB), eigenes Format | nur bei Wahl B |
| Kartenkacheln wie CyclOSM | nur Bilder | – | taugen nicht |

## Bedingungen und Datenschutz bei OpenFreeMap

- Die [Nutzungsbedingungen](https://openfreemap.org/tos/) verbieten automatisches Sammeln von Daten, außer für Offline-Downloads: höchstens 3 000 Kacheln und 50 MB je Download, höchstens 4 gleichzeitige Anfragen, eigener User-Agent, Quellenangabe „OpenFreeMap © OpenMapTiles Data from OpenStreetMap“. Eine Tour von 100 km läge weit darunter. **Ob „Kacheln entlang einer Tour für eine Auswertung laden“ darunter fällt, steht dort nicht.** Der Versuch hier hat 60 Kacheln mit eigenem User-Agent geladen.
- Laut [Datenschutzseite](https://openfreemap.org/privacy/) speichern die Zugriffsprotokolle keine IP-Adressen; Fehlerprotokolle können IP und Adresse der Anfrage 7 Tage halten. Betrieb bei Hetzner, davor kann Cloudflare liegen.
- **Was die Kacheln verraten:** Aus den angefragten Kacheln lässt sich der Korridor der Tour auf etwa 1,5 km ablesen, mit Start und Ziel. Das ist mehr als beim Ansehen eines Ausschnitts. Darum nur auf Knopfdruck, nie von selbst beim Import.
- Die Auswertung wird gespeichert und nicht wiederholt. Ob sie in die Datenbank (neues CloudKit-Feld) oder nur auf das Gerät kommt, entscheidet der Plan von B-400.

## Entwurf für die Anfrage an den Betreiber (nur bei Wahl A, Nils schickt sie)

> Hello,
>
> I am the developer of Wattspur, a small hobby project: a free ride recorder for iPhone and Mac, open source at https://github.com/hops-1/wattspur. So far only a few test users use it. I plan to release it in the App Store, and I expect the number of users to stay small.
>
> I would like to add one feature: when a user asks for it, the app downloads the zoom 14 tiles along one planned route (usually 50–200 tiles, a few MB, at most 4 parallel requests, with its own User-Agent) and reads the `surface` attribute on the device. The result is stored, so a route is fetched once, and there is no automatic or background loading.
>
> Is this covered by your offline download terms, and is it fine with you? The attribution would be shown next to the result.
>
> Thank you for OpenFreeMap!

## Antwort des Betreibers (7.12.2026)

Der Gründer von OpenFreeMap hat geantwortet: Das Vorhaben ist in Ordnung und fällt unter die Regeln für Offline-Downloads in den Bedingungen. Eine Tour von 50 bis 200 Kacheln, einmal auf Wunsch des Nutzers geladen, liegt weit darunter. Das gilt für den Bau von B-400:

- Höchstens 3 000 Kacheln und 50 MB je Download, höchstens 4 gleichzeitige Anfragen, eigener User-Agent (ohne Namen oder Kontaktdaten von Nils), nur auf Knopfdruck, nie im Hintergrund.
- **Das Attribut `surface` der Ebene `transportation` kennt nur zwei Werte: `paved` und `unpaved`.** Die rohen OSM-Werte (Asphalt, Schotter, Kopfsteinpflaster …) gibt die Quelle nicht her. Wege ohne das Attribut bleiben „ohne Angabe“. Die drei Anteile aus der Empfehlung stimmen damit; feinere Stufen gibt es nicht.
- Er bittet um Unterstützung über GitHub Sponsors, falls das Projekt dadurch Kartenkosten spart (nur ein Hinweis, keine Bedingung).

## Wenn gebaut wird (Zuschnitt für B-400)

1. Kurvigkeit einer geplanten Tour in Liste, Detail und Filter (S bis M, ohne Netz).
2. Kit: Kacheln lesen und Linie zuordnen, mit erfundenen Kacheln getestet (M).
3. Apps: Knopf, Hinweis, drei Anteile, Quellenangabe, Handbuch, `PRIVACY.md` (M).
4. Später, nur wenn die Anteile überzeugen: Linie nach Belag färben, Filter.
