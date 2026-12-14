# Geplante Touren

Ab Mac 1.11 und iPhone/iPad 1.7. Eine **geplante Tour** ist eine Strecke, die du noch fahren willst, zum Beispiel aus komoot: die Linie mit Höhen, ohne Zeiten. Sie zählt nicht als Fahrt und taucht in keiner Summe auf. Ab iPhone 1.8 führt Wattspur dich am iPhone entlang der Tour, siehe [Navigieren](#navigieren).

![Geplante Touren am Mac mit Karte und Höhenprofil](../images/de/planned-tours.png)

## Eine Tour aus komoot holen
Wattspur verbindet sich nicht mit komoot. Du gibst der App eine GPX-Datei:

1. Öffne die Tour in komoot und tippe auf **⋯**.
2. Wähle **GPX-Datei herunterladen**.
3. Gib die Datei an Wattspur: am iPhone und iPad über **Teilen › Wattspur**, am Mac durch Hineinziehen.

Ein **geteilter Link** auf eine Tour reicht nicht. Teilst du ihn am iPhone oder iPad an Wattspur, zeigt die App diese drei Schritte. Dateien aus anderen Planern gehen genauso.

## Eine Route aus Google Maps
Google Maps gibt keine Datei weiter, nur einen Link, und Wattspur lädt keine Links. So wird aus der Route trotzdem eine Tour:

1. Mach aus der Route eine **GPX-Datei**, mit einem Umwandler deiner Wahl.
2. Gib die Datei an Wattspur: am iPhone und iPad über **Teilen › Wattspur**, am Mac durch Hineinziehen.
3. Wähle die **Art**, wenn Wattspur danach fragt. Die Tour liegt unter **Touren**, am Mac und iPad unter **Geplante Touren**.

Teilst du am iPhone oder iPad den Google-Maps-Link selbst an Wattspur, zeigt die App diesen Weg (ab iPhone 1.8.1).

Gut zu wissen, wenn du die Datei mit einem Umwandler erzeugst:
- Solche Dateien haben meist **keine Höhen**: Dann gibt es kein Höhenprofil, keinen Anstieg und beim Navigieren keine Rest-Höhenmeter.
- Die Abbiegepfeile entstehen nur aus der Form der Linie, siehe [Navigieren](#navigieren).

## Fahrt oder geplante Tour?
- Eine Datei **ohne Zeiten** (eine Route, `rte`, oder eine Strecke ohne Zeiten) wird ohne Frage eine geplante Tour.
- Hat die Datei **geschätzte Zeiten**, wie bei komoot, fragt Wattspur **Fahrt oder geplante Tour?** und zeigt Karte, Name, Strecke und Höhenmeter. Bei komoot ist **Geplante Tour** vorgewählt, bei anderen Planern **Fahrt**. Als Fahrt zählt sie mit den Zeiten aus der Datei, an dem Tag, den sie nennen.
- Eine **aufgezeichnete** Fahrt bleibt eine Fahrt, wie bisher.
- Der **überwachte Ordner** am Mac fragt nicht: Dateien von komoot mit geschätzten Zeiten und Dateien ohne Zeiten werden Touren, alles andere Fahrten.

Wegpunkte (`wpt`) liest Wattspur nicht. Den Namen nimmt Wattspur aus der Datei, ohne Namen den Dateinamen. Dieselbe Tour noch einmal importiert ergibt keine zweite; lag sie im Papierkorb, kommt sie zurück.

## Art: Rad, Auto, Motorrad
Ab Mac 1.11.3 und iPhone/iPad 1.7.2. Jede Tour ist eine Tour für das **Fahrrad**, das **Auto** oder das **Motorrad**. Der Umschalter **Rad | Fahrzeuge** (siehe [Ansichten](04-views.md)) wirkt dann auch auf die Touren: Unter **Rad** stehen die Rad-Touren, unter **Fahrzeuge** die mit Auto und Motorrad. Hast du noch keine Fahrzeuge, erscheint der Umschalter, sobald eine Tour für Auto oder Motorrad da ist.

- **Beim Import:** Gibt es Fahrzeuge, fragt Wattspur nach der Art. Bei einer Datei mit geschätzten Zeiten steht die Wahl im Blatt **Fahrt oder geplante Tour?**. Für Dateien ohne Zeiten kommt das Blatt **Welche Art von Tour?**, einmal für alle Dateien eines Imports. Vorgewählt ist **Auto**, wenn du gerade **Fahrzeuge** siehst, sonst **Fahrrad**.
- Der **überwachte Ordner** fragt nicht: Seine Touren sind Rad-Touren. Das gilt auch für Touren, die schon vorher da waren.
- **Art ändern:** am Mac per Rechtsklick in der Liste oder mit dem Knopf mit dem Fahrzeug neben dem Namen (⌘Z nimmt es zurück), am iPhone und iPad mit langem Druck auf die Tour oder unten in der Tour. Der Umschalter geht mit, die Tour bleibt zu sehen.
- Eine Tour, die du noch einmal importierst, behält ihre Art.

Geräte mit einer älteren Version zeigen alle Touren zusammen.

## Suchen und filtern
Ab Mac 1.11.3 und iPhone/iPad 1.7.2.

- **Name:** das Suchfeld über der Liste.
- **Länge** und **Anstieg:** je ein Regler mit zwei Punkten, **von** und **bis**. Der Regler reicht bis zur längsten und steilsten Tour, die gerade zur Wahl steht. Steht ein Punkt am Ende, gilt dort keine Grenze. Mit einer Grenze beim Anstieg sind Touren ohne Höhen ausgeblendet.
- **Art** (nur unter **Fahrzeuge**): **Alle**, **Auto** oder **Motorrad**.

Am Mac liegen die Regler hinter dem Filter-Knopf neben dem Suchfeld, am iPhone und iPad hinter den Pillen **Länge**, **Anstieg** und **Art**.

## Am Mac
In der Seitenleiste **Geplante Touren** (⌘7).

- **Importieren:** Zieh eine GPX-Datei in die Liste oder wähle **GPX importieren …**.
- **Liste:** Name mit kleiner Routenform, Strecke, Anstieg und Quelle (komoot oder GPX).
- **Detail:** die Karte mit der geplanten Linie, nach Steigung gefärbt oder in **Blau** (deine Fahrten sind magenta), Strecke, Anstieg, Abstieg und das Höhenprofil.
- **Kartenstil:** der Knopf oben rechts auf der Karte, mit denselben Stilen wie bei Fahrten. Die Wahl gilt für beide.
- **Umbenennen, GPX teilen, Papierkorb:** mit den Knöpfen neben dem Namen oder per Rechtsklick in der Liste. Rückschritt legt die Tour in den Papierkorb, ⌘Z holt sie zurück.

## Am iPhone
Der Tab **Touren** steht zwischen **Fahrten** und **Karte**.

- **Importieren:** eine Datei an **Wattspur** teilen, oder mit **+** neben dem Suchfeld aus der Dateien-App holen. Waren es nur Touren, zeigt die App danach den Tab **Touren**.
- **Liste:** jede Tour als Karte mit ihrer Linie in Blau, mit Kilometern, Höhenmetern, Rundtour oder **Von A nach B** und der Quelle. Oben suchst du nach dem Namen. Die Pillen **Länge**, **Anstieg**, **Rundtouren**, **Von A nach B** und, bei Touren aus mehreren Quellen, **Quelle** grenzen die Liste ein (siehe oben); ✕ setzt sie zurück. Eine Rundtour endet höchstens 200 m vom Start.
- **Detail:** die Karte mit der Linie, darüber unten das Höhenprofil, darunter Strecke, Anstieg, Abstieg, Höhe, Kurvigkeit (ab 1.11.1, siehe [Kurvigkeit und Belag](#kurvigkeit-und-belag)), Art, Verlauf, Quelle und wann du sie importiert hast. **Navigieren** startet die Fahrt entlang der Tour (ab 1.8, siehe [Navigieren](#navigieren)). **Geplant vs. gefahren** zeigt die Fahrten dieser Tour (ab 1.9, siehe [Geplant gegen gefahren](#geplant-gegen-gefahren)).
- **GPX teilen**, **Umbenennen …**, **In den Papierkorb**, auch mit langem Druck auf eine Tour in der Liste.
- Quer gehalten stehen Liste und Tour nebeneinander, wie bei den Fahrten.

## Am iPad
In der Seitenleiste steht **Geplante Touren** nach **Fahrten**: links die Touren, rechts die gewählte Tour, wie am iPhone. In einem schmalen Fenster steht erst die Liste. Navigiert wird am iPhone.

## Navigieren
Ab iPhone 1.8. Wattspur führt dich entlang einer Rad-, Motorrad- oder Auto-Tour (Auto ab 1.8, Build 57). Am iPad und Mac geht der Knopf nicht. Im Auto gehört das iPhone in eine Halterung; bediene es nur im Stand. In CarPlay erscheint die Navigation nicht.

**Starten:** Öffne die Tour und tippe auf **Navigieren**. Damit beginnt eine Aufnahme wie mit **Fahrt starten**. Eine Rad-Tour startet mit deinem Rad, eine Motorrad-Tour mit dem zuletzt genutzten Motorrad, sonst mit **Motorrad** ohne eigenes Gerät. Eine Auto-Tour startet ebenso mit dem zuletzt genutzten Auto, sonst mit **Auto**. Beim Sichern kannst du das Gerät noch ändern.

**Die Karte:** Die geplante Linie liegt breit, blau und halb durchsichtig auf der Karte, deine Spur darüber. Die Fahrtrichtung ist immer oben und dein Punkt im unteren Drittel. Rechts unten sitzen zwei runde Knöpfe:

- **3D** und **2D** wechseln zwischen geneigter und flacher Karte (nur auf den Apple-Karten).
- Die **Sonne** hält den Bildschirm an. Sie ist zu Beginn eingeschaltet und wirkt nur, solange Wattspur vorn ist. Aus, wird das iPhone nach seiner gewohnten Zeit dunkel.

**Das Info-Fenster** zeigt oben den nächsten Hinweis: ein Pfeil im blauen Feld, der Abstand, die restliche Strecke und die restlichen Höhenmeter (ohne Höhen in der Tour nur die Strecke). Folgt der nächste Abzweig höchstens 100 m danach, steht darunter **dann** mit seinem Pfeil. Darunter stehen Tempo, Strecke und Zeit, beim Auto auch die Querbeschleunigung; ein Wisch zeigt das Profil deiner Fahrt. Quer gehalten steht alles in der Leiste links.

**Das Höhenprofil der Tour** (ab iPhone 1.8.3): Hat die Tour Höhen, zeigt **Höhe** im Profil nicht nur das Gefahrene in der Akzentfarbe, sondern dahinter in **Grau** die ganze Strecke, die noch kommt. Die km-Achse zählt das Gefahrene plus den Rest der Tour. Wattspur verschiebt das graue Profil in der Höhe so, dass es an deine gemessene Höhe anschließt; die Form kommt aus der Tour. Die Meterzahlen im grauen Teil können darum etwas von der Datei abweichen. Bist du noch nicht auf der Route, siehst du die ganze Tour in Grau, ohne den Weg dorthin. Abgekommen bleibt der Rest ab der Stelle stehen, an der du die Route verlassen hast. Am Ziel, nach **Navigation beenden**, bei Touren ohne Höhen und unter **Tempo** gibt es kein Grau.

**Die Live-Aktivität** (ab iPhone 1.9): Beim Navigieren zeigt der Sperrbildschirm den nächsten Hinweis statt der Werte: den Pfeil im blauen Feld, groß den Abstand und daneben einen runden Pause-Knopf. Zeit, Strecke und Tempo stehen klein darunter, oben rechts steht, was von der Tour noch bleibt. Die Dynamic Island zeigt den Pfeil und den Abstand, die kleine Kachel in CarPlay und auf der Apple Watch auch. Abgekommen wird das Feld orange mit dem Abstand zur Route und der Himmelsrichtung dorthin, am Ziel grün mit „Ziel erreicht“. Der Abstand wird bei 500, 200 und 50 m und am Abzweig sofort aktualisiert, sonst alle paar Sekunden. Es gibt weiter keinen Ton und keine Mitteilung. Ohne Navigation bleibt die Live-Aktivität wie bisher.

**Unterwegs:**

- **Noch nicht auf der Route:** Der Start der Tour ist grün markiert, neben deinem Punkt steht zum Beispiel „350 m zur Route“. Du kannst auch mitten in der Tour einsteigen; nach etwa 60 m in Fahrtrichtung weiß Wattspur, wo du bist.
- **Abgekommen** (ab etwa 40 m neben der Linie): Dein Punkt wird orange, daneben steht der Abstand. Eine gepunktete orange Linie führt in Luftlinie zum nächsten Punkt der Route, der noch vor dir liegt, und im Info-Fenster steht darunter, wie weit er ist und in welcher Richtung (ein Pfeil, der zu deiner Fahrtrichtung gedreht ist, dazu die Himmelsrichtung). Das ist Luftlinie, kein Weg: Ob dort eine Straße hinführt, weiß Wattspur dabei nicht. Hat Wattspur die Wege der Tour geladen, zeigt die gepunktete Linie stattdessen einen Weg (siehe [Weg zurück zur Route](#weg-zurück-zur-route)). Es gibt keinen Ton und keine Mitteilung. Zurück auf der Linie geht es weiter, auch nach einer Abkürzung. Die Tour selbst bleibt, wie sie ist: Eine neue Route zum Ziel berechnet Wattspur nicht.
- **Ziel erreicht:** Eine Fahne markiert das Ziel, das Fenster nennt die Länge der Tour. Die Aufnahme läuft weiter, bis du sie beendest.

**Beenden:** Das **×** im Hinweis beendet nach einer Rückfrage nur die Navigation, die Aufnahme läuft weiter. **Stopp** beendet die Fahrt wie gewohnt. Beim Sichern, auch beim automatischen Ende, merkt sich die Fahrt ihre Tour, auch wenn du die Navigation vorher beendet hast.

**Grenzen:** Die Hinweise kommen nur aus der Form der Linie, auch mit geladenen Wegen. Wattspur nennt keine Straßennamen. Manche Kurve bekommt darum einen unnötigen Pfeil, und eine flache Gabelung manchmal keinen; die blaue Linie auf der Karte zeigt immer den Weg. Es gibt keine Sprachansage und keine Vibration. Bei gesperrtem iPhone siehst du keine Hinweise; die Aufnahme läuft weiter. Beendet iOS Wattspur während der Fahrt, geht beim Weiterfahren auch die Navigation weiter. Schau beim Fahren auf die Straße.

## Weg zurück zur Route
Ab iPhone 1.11, nur bei **Rad-Touren**. Kommst du von der Tour ab, kann Wattspur auf der Karte einen Weg zurück zeigen. Dafür braucht es die Wege in der Umgebung der Tour, die du vorher lädst.

**Laden:** Öffne die Tour und tippe auf **Für unterwegs laden**; daneben steht, wie viel das ungefähr ist. Fehlen die Wege und gibt es Netz, fragt Wattspur auch bei **Navigieren**: **Wege laden** startet die Navigation sofort und lädt nebenher, **Ohne starten** lässt es. Geladen wird nur, wenn du das wählst, nie von selbst im Hintergrund.

**Unterwegs:** Abgekommen zeigt die gepunktete orange Linie den berechneten Weg zurück. Er führt zu der Stelle der restlichen Route, die sich am besten erreichen lässt; dafür kann er ein Stück der Tour auslassen. Entfernst du dich mehr als etwa 30 m von ihm, sucht Wattspur neu. Die Quellenangabe der Kartendaten steht dabei oben auf der Karte. Entfernung und Pfeil im Info-Fenster bleiben Luftlinie.

**Nur Pfeil und Entfernung** bleiben, wie bisher mit der geraden Linie, wenn keine Wege geladen sind (nie geladen, kein Netz, Server nicht erreichbar) oder Wattspur keinen Weg findet. Das Gleiche gilt, solange du noch nicht auf der Route warst.

**Speicher:** Die Wege liegen nur auf diesem iPhone, nicht in der iCloud und nicht in deiner Sicherung. **Wege entfernen** in der Tour löscht sie. Sie verschwinden auch, wenn die Tour in den Papierkorb kommt oder keine Rad-Tour mehr ist, und nach 30 Tagen ohne Nutzung. Sehr lange Touren kann Wattspur nicht laden; die Tour sagt das dann.

**Grenzen:** Der Weg kommt aus den Daten von OpenStreetMap (über OpenFreeMap) und kann falsch oder gesperrt sein. Beschilderung und was du vor dir siehst gehen vor. Die Daten lädt Wattspur von tiles.openfreemap.org; dabei sieht der Dienst, welches Gebiet du lädst, siehe [Datenschutz](../../PRIVACY.md).

## Kurvigkeit und Belag
Ab iPhone und iPad 1.11.1 und Mac 1.13.1.

**Kurvigkeit:** Im Detail jeder Tour steht, ob sie **Gerade**, **Kurvig** oder **Sehr kurvig** ist, mit den Kurven je Kilometer. Wattspur zählt dafür die engen und sanften Kurven entlang der geplanten Linie, ohne Netz. Unter 1 km steht nichts. Die Grenzen sind dieselben wie bei [Fahrten](05-metrics.md#kurvigkeit) (gerade unter 190, sehr kurvig ab 270). Sie stammen aus gefahrenen Fahrten; eine geplante Linie ist oft gröber und kann darum gerader wirken.

**Belag** (iPhone und iPad, nur Rad-Touren): Sind die Wege der Tour geladen, zeigt ein Abschnitt, wie viel **Befestigt**, **Unbefestigt** und **Keine Angabe** ist, in Kilometern und Prozent. Am iPhone sind das dieselben Daten wie für den [Weg zurück zur Route](#weg-zurück-zur-route) (**Für unterwegs laden**), am iPad heißt der Knopf **Wege laden**. Das ist eine Schätzung aus OpenStreetMap: Als befestigt zählt auch Kopfsteinpflaster, und wo ein Radweg dicht neben einer Straße läuft, kann Wattspur den falschen nehmen. Am Mac gibt es den Belag nicht.

## Steigung und Position
Ab Mac 1.11.1 und iPhone/iPad 1.7.1, wie auch der Wechsel zum Tab **Touren** nach einem Import und die Kartenstile am Mac.

**Farben nach Steigung:** Linie und Höhenprofil zeigen, wie steil es ist. Die Legende nennt die Stufen in Prozent:

| Farbe | Steigung |
|---|---|
| Blau | bergab, steiler als −3 % |
| Grün | flach, −3 bis 3 % |
| Gelb | 3 bis 6 % |
| Orange | 6 bis 10 % |
| Rot | 10 bis 15 % |
| Lila | ab 15 % |

Wattspur glättet die Höhen und rechnet die Steigung über 100 m Strecke. So macht eine ungenaue Höhe keine bunten Zacken. Der Knopf mit der Kurve oben links auf der Karte schaltet die Farben aus und wieder ein; ausgeschaltet ist die Linie blau. Ohne Höhen in der Datei gibt es keine Farben.

**Eine Stelle ansehen:** Profil und Karte zeigen dieselbe Stelle, mit Kilometer, Höhe und Steigung.

- **Am Mac:** mit der Maus über das Profil oder die Route fahren. Ein Klick hält die Stelle fest, ein zweiter Klick oder **Esc** löst sie.
- **Am iPhone und iPad:** den Finger über das Profil ziehen; beim Loslassen verschwindet die Stelle. Ein Tipp auf die Route zeigt die Stelle, bis du daneben tippst.

## Geplant gegen gefahren
Seit iPhone 1.9 und Mac 1.12 legt Wattspur eine Fahrt über die Tour, der sie gefolgt ist; seit iPhone 1.9.1 und Mac 1.12.1 liegt sie **auf der Karte der Fahrt**. Eine Fahrt gehört zu einer Tour, wenn du die Tour **navigiert** hast, oder wenn du sie selbst zuordnest.

- **Wo du es findest:** In der **Fahrt** (iPhone, iPad, Mac) die Karte **Geplant vs. gefahren** unter den Zahlen und Diagrammen; in der **Tour** die Liste der Fahrten darunter, ein Tipp öffnet die Fahrt.
- **Karte:** Der Schalter **Tour auf der Karte zeigen** legt die Tour breit in Blau unter deine Fahrt, die Stellen, an denen du abgewichen bist, sind darüber in Orange. Es gelten alle Kartenstile der Fahrt.
- **Fahrt ohne Tour:** Hast du die Tour nicht navigiert, schlägt Wattspur die Tour vor, die zur Fahrt passt (mindestens 80 % der Fahrt auf der Tour, mindestens die Hälfte der Tour gefahren): **Vergleichen** ordnet sie zu. **Andere Tour …** zeigt alle Touren. Mit **⋯ › Verknüpfung mit der Tour lösen** ordnest du die Fahrt wieder keiner Tour zu; **Andere Tour wählen …** tauscht die Tour.
- **Zahlen:** Strecke und Anstieg der Tour und der Fahrt nebeneinander, dazu der Unterschied und wie viel Prozent der Fahrt auf der Tour lagen.
- **Abweichungen:** Eine Zeile je Stelle. **Umweg** heißt: Du bist von der Tour abgekommen und später zurückgekehrt, und die Fahrt war länger als das Stück der Tour. **Abgekürzt** heißt: Die Fahrt war kürzer; die Zeile nennt, wie viel der Tour ausgelassen wurde. **Abseits der Tour** heißt: Du bist am Anfang oder Ende nicht auf der Tour gefahren oder nicht zurückgekehrt. Eine Stelle zählt ab 100 m.
- **Nicht gefahren:** Stücke der Tour, in deren Nähe keine Fahrt kam, zum Beispiel wenn du früher aufgehört hast oder das Track eine Lücke hat.

Als „auf der Tour“ gilt, was höchstens 30 m neben der Linie liegt. Wo eine Tour über sich selbst läuft, kann Wattspur das ausgelassene Stück falsch zuordnen.

## Werte
Strecke, Anstieg und Abstieg rechnet Wattspur selbst aus den Punkten der Datei, auf allen Geräten gleich. Die Höhen werden geglättet, und eine Änderung zählt ab 2 m. Darum können die Zahlen etwas von denen in komoot abweichen. Eine Datei ohne Höhen hat keinen Anstieg und kein Höhenprofil.

**GPX teilen** gibt die Originaldatei weiter, zum Beispiel an ein Navi.

## Papierkorb, iCloud und Sicherung
- Gelöschte Touren bleiben **30 Tage** im Papierkorb: am Mac im Papierkorb in der Seitenleiste, am iPhone unter **Mehr › Papierkorb** (Wisch nach rechts holt sie zurück).
- **Mit iCloud** sind die Touren auf Mac, iPhone und iPad dieselben. Ein Gerät mit einer älteren Version zeigt keine Touren; die Fahrten werden weiter abgeglichen. Ohne iCloud bleiben die Touren auf dem Gerät.
- Die **Sicherung** der Bibliothek nimmt die Touren mit. Eine ältere Sicherung ohne Touren lässt sich weiter zurückholen. Das Zurückholen ersetzt die ganze Bibliothek: Touren, die nach der Sicherung dazukamen, sind danach weg.

---
Weiter: [Inhalt](README.md)
