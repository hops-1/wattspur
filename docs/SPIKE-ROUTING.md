# Spike V-29: eigenes A*-Routing auf OpenStreetMap-Daten

Stand: 13.12.2026 · Vorarbeit zu B-410 · kein App-Code · Prototyp in [`spikes/routing`](../spikes/routing)

## Kurzfassung

- **A\* reicht für „zurück zur Route“.** Auf einem Mac (M4) liegen zehn erfundene Abweichungen unter 2 ms (Aufschlag 0,6), quer durch ein Gebiet von 10 × 10 km unter 25 ms.
- **Die Längen passen zu [BRouter](https://brouter.de/brouter-web/):** bei gleichem Start und Ziel höchstens 3 % Unterschied.
- **Wegedaten: Die Kacheln von OpenFreeMap genügen**, wenn man die Anschlüsse aus der Geometrie wiederfindet ([Folge-Spike](#folge-spike-wegenetz-aus-openfreemap-kacheln)). Der öffentliche Overpass-Server scheidet als Backend einer App aus.
- **Empfehlung:** eigenes A\* im Kit, die Kacheln entlang der Tour zusammen mit der Tour laden. Ein eigener Speicher ist dafür nicht nötig.

## Wie der Prototyp rechnet

- Graph aus den OSM-Wegen mit `highway`. Kosten je Kante: Länge mal Faktor (mindestens 1) aus `highway`, `cycleway`, `bicycle`, `surface`, `tracktype`; `oneway` mit den Ausnahmen für Räder.
- Ziel ist jeder Punkt der Route ab der Stelle, an der man sie verlassen hat. Jeder ausgelassene Meter kostet einen Aufschlag, damit die Tour nicht für einen kleinen Gewinn abgekürzt wird.
- Schätzung für A\*: Luftlinie zum nächsten Ziel samt dessen Aufschlag. Sie überschätzt nie, darum ist das Ergebnis dasselbe wie mit Dijkstra (in jedem Lauf geprüft).

## Messung

Testgebiet: Göttingen (neutraler Ort), Breite 51,49 bis 51,58, Länge 9,86 bis 10,005. Eine Overpass-Abfrage vom 13.12.2026: 21,2 MB JSON, gepackt 2,7 MB. Graph: 73 073 Knoten, 148 076 Kanten, etwa 2,9 MB im Speicher, aus dem JSON in 0,4 s gebaut. Die Route (22,7 km) und die Abweichungen sind erfunden.

| Fall | abgekommen (Luftlinie) | Weg zurück | BRouter, gleiches Ziel | ausgelassen | A\* | besuchte Knoten A\* / Dijkstra |
|---|---|---|---|---|---|---|
| 1 | 155 m | 495 m | 498 m | 0 m | 0,2 ms | 73 / 441 |
| 2 | 114 m | 120 m | 120 m | 660 m | 0,1 ms | 12 / 459 |
| 3 | 312 m | 941 m | 942 m | 0 m | 0,9 ms | 455 / 3092 |
| 4 | 717 m | 1188 m | 1190 m | 0 m | 0,2 ms | 42 / 404 |
| 5 | 411 m | 950 m | 955 m | 351 m | 0,3 ms | 80 / 1746 |
| 6 | 854 m | 2069 m | 2071 m | 0 m | 1,1 ms | 371 / 926 |
| 7 | 268 m | 1224 m | 1191 m | 0 m | 0,3 ms | 287 / 1248 |
| 8 | 229 m | 277 m | 275 m | 295 m | 0,1 ms | 37 / 247 |
| 9 | 776 m | 1388 m | 1406 m | 1553 m | 1,1 ms | 504 / 5979 |
| 10 | 1501 m | 1791 m | 1794 m | 479 m | 1,4 ms | 1114 / 10309 |

![Route (magenta) und die zehn Wege zurück (blau)](spike-routing-karte.png)

Karte: © OpenStreetMap-Mitwirkende.

**Aufschlag für ausgelassene Strecke** (0,3 / 0,6 / 1,0 je Meter): Die meisten Fälle bleiben gleich. In den Fällen 5, 9 und 10 entscheidet er: Bei 0,3 oder 0,6 geht es weiter vorn auf die Route, bei 1,0 eher dorthin zurück, wo man sie verlassen hat. Der Wert gehört auf einer echten Fahrt ausprobiert.

**Schätzfunktion:** A\* besucht meist nur einen Bruchteil der Knoten, ist aber nicht immer schneller, weil die Schätzung jedes Ziel einzeln ansieht (hier bis etwa 1000). Ein Raster über die Ziele würde das beheben.

## Woher die Wegedaten kommen können

| Quelle | Befund | Folgen |
|---|---|---|
| Overpass, öffentlich | Die [Regeln](https://dev.overpass-api.de/overpass-doc/en/preface/commons.html) nennen als Problem, eine App für mehr als OSM-Mapper aufzubauen und sich auf die öffentlichen Server zu stützen | nicht als Backend |
| Eigene Kacheln oder Streifen entlang der Tour | im Testgebiet 2,7 MB gepacktes JSON je 100 km²; ein Streifen von 100 × 4 km wäre danach etwa 11 MB (Stadt, eigenes Format vermutlich kleiner) | eigener Speicher und ein Weg, die Daten zu erzeugen; offline; der Anbieter erfährt das Gebiet der Tour, nicht die Position |
| Kacheln von OpenFreeMap | entlang einer Tour für den Belag erlaubt ([SPIKE-UNTERGRUND](SPIKE-UNTERGRUND.md)); als Wegenetz brauchbar (Folge-Spike unten) | kein eigener Speicher |
| BRouter-Dateien | je 5° × 5° um Mitteleuropa 126 bis 254 MB (Liste auf brouter.de, 13.12.2026); eigenes Format, keine Swift-Bibliothek gefunden; Bedingungen für das Laden durch eine App nicht gefunden | großer Download, Leser selbst schreiben |
| [`valhalla-mobile`](https://github.com/Rallista/valhalla-mobile) (Valhalla 3.9.2) | rechnet auf dem Gerät aus geladenen Kacheln, Rad und Auto; nicht ausprobiert | ersetzt das eigene A\*; große Abhängigkeit, Kacheln selbst bereitstellen |
| FOSSGIS-Server | [Bedingungen](https://fossgis.de/arbeitsgruppen/osm-server/nutzungsbedingungen): höchstens 1 Anfrage je Sekunde, keine Garantie | die Position geht an den Dienst, braucht Netz |
| MapKit | siehe B-410 | nur vorübergehend und nur auf Apple-Karten |

## Folge-Spike: Wegenetz aus OpenFreeMap-Kacheln

13.12.2026, dasselbe Gebiet: 64 Kacheln (Zoom 14, etwa 150 km²), 5,6 MB, gepackt 3,6 MB. Die Ebene `transportation` macht davon nur 0,6 MB aus. Sie hat `class`, `subclass`, `oneway`, `bicycle`, `access`, `surface` (nur `paved` / `unpaved`), `layer` und `brunnel`.

Kacheln sind zum Zeichnen gemacht: Linien sind vereinfacht und an den Kachelrändern geschnitten. Wo Wege sich treffen, muss man aus der Geometrie wiederfinden. Verglichen wurden 600 zufällige Start-Ziel-Paare mit dem Netz aus den vollen OSM-Daten, mit möglichst gleichen Regeln:

| Anschlüsse | Strecken | Länge ±5 % | über 10 % länger | über 10 % kürzer | kein Weg | gleicher Verlauf (Median) |
|---|---|---|---|---|---|---|
| nur gemeinsame Punkte | 0,3–2,5 km | 10 % | 22 % | 0 % | 63 % | 46 % |
| dazu Linienenden auf einer Linie | 0,3–2,5 km | 69 % | 11 % | 2 % | 5 % | 91 % |
| dazu Kreuzungen auf gleicher Ebene | 0,3–2,5 km | **90 %** | 2 % | 2 % | 1 % | 100 % |
| dazu Kreuzungen auf gleicher Ebene | 3–8 km | **94 %** | 0 % | 1 % | 0 % | 97 % |

„Gleicher Verlauf“ ist der Anteil des Weges, der höchstens 15 m neben dem Weg aus den vollen Daten liegt. 500 Paare sind kurz, 100 lang. Wie nah „sich berühren“ heißt (0,6 bis 2,2 m), ändert das Ergebnis kaum. Das Netz hat 64 000 Knoten und etwa 2,6 MB im Speicher.

Die zehn Abweichungen von oben, gleicher Start und gleiches Ziel (volle Daten → Kacheln, in Metern): 495 → 552 · 120 → 113 · 941 → 940 · 1188 → 1189 · 950 → 1067 · 2069 → 2070 · 1224 → 1191 · 277 → 278 · 1388 → 1204 · 1791 → 1776.

**Was fehlt oder schiefgehen kann:**

- Ein Weg über eine Kreuzung, die es nicht gibt, ist möglich (Linien ohne `brunnel`, die nur übereinander liegen). Unter den untersuchten Fällen kam keiner vor (unten).
- Ohne `oneway:bicycle`, `tracktype` und Radspuren an Straßen: Einbahnstraßen, die für Räder offen sind, gelten als gesperrt.
- Abbiegeverbote fehlen.
- Ein Gebiet, ein Kartenstand. Auf dem Land und im Gebirge nicht geprüft.

### Die Wege, die über 10 % kürzer sind (B-414, 13.12.2026)

12 der 500 kurzen Paare. **Keiner geht auf eine falsche Verbindung zurück:**

- **11 Paare:** Derselbe Weg ist auch in den vollen Daten befahrbar (abschnittsweise nachgerechnet, höchstens 8 % länger). Gewählt wurde nur anders: Den Kacheln fehlt `tracktype`, darum meiden sie schlechte Feldwege (`grade4`, `grade5`) nicht.
- **1 Paar:** Die Kachel (Stand 22.11.2026) kennt eine Straße noch als Straße, die in der OSM-Abfrage vom 13.12.2026 als Baustelle steht. Kacheln sind ein paar Wochen alt.

**Folge:** Feldwege mit schlechtem Belag kann der berechnete Weg nicht erkennen, wenn die Kachel nur den Weg nennt. Der Netzaufbau liegt jetzt im Kit (`WattspurCore/Routing`) und liefert auf denselben Kacheln dasselbe Netz wie der Prototyp (64 248 Knoten, 133 115 Kanten). Auf einem Mac (M4) braucht er für 64 Kacheln etwa 0,2 s (Lesen 0,06 s, Netz 0,12 s).

**Folgen für die App:** Ein Streifen von 100 × 4 km sind grob 200 Kacheln und etwa 15 MB, innerhalb der Grenzen des Betreibers (3 000 Kacheln, 50 MB). Dieselben Kacheln dienen B-400 (Untergrund). Die Zustimmung vom 7.12.2026 nennt nur den Belag; ob das Routing eine Rückfrage braucht, entscheidet Nils.

## Grenzen dieses Spikes

- Keine Abbiegeverbote, keine Höhen, keine Zugangsbedingungen mit Uhrzeit; die Kostenfaktoren sind eine erste Schätzung.
- Start am nächsten Knoten, nicht an der nächsten Kante; die Fahrtrichtung zählt nicht (der Weg kann mit einer Kehre beginnen).
- Ein einziges, städtisches Gebiet; die meisten Abweichungen sind kurz.
- Gemessen auf dem Mac, nicht auf dem iPhone.
- Mit BRouter ist nur die Länge bei gleichem Ziel verglichen, nicht der Verlauf und nicht die Wahl des Ziels.

## Wenn gebaut wird

1. Kacheln lesen und Netz bauen im Kit: erledigt (B-414).
2. Kit: Graph-Format, A\* mit Zielen entlang der Route, Tests; Anschluss an `RouteGuidance` (heute `Back` mit Richtung und Luftlinie). Größe M.
3. Daten: Kacheln mit der Tour laden, auf dem Gerät speichern, gemeinsam mit B-400. Größe M. `PRIVACY.md` ergänzen.
4. Auto erst danach und eher mit einer fertigen Engine: Abbiegeverbote sind dort Pflicht.

## Nachstellen

```bash
cd spikes/routing
swift test
curl -A "routing-spike/0.1" -o area.json --data-urlencode 'data=[out:json][timeout:120];way[highway](51.49,9.86,51.58,10.005);(._;>;);out body;' https://overpass-api.de/api/interpreter
mkdir -p out && swift run -c release spike area.json out 0.6
```

Kacheln: `https://tiles.openfreemap.org/planet` nennt die aktuelle Adresse; die 8 × 8 Kacheln des Gebiets als `tiles/x-y.pbf` speichern, dann:

```bash
swift run -c release spike tiles area.json tiles out/cases.csv
```

`area.json`, `tiles/` und `out/` gehören nicht ins Repository.
