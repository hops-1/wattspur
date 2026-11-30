# Geplante Touren

Ab Mac 1.11 und iPhone/iPad 1.7. Eine **geplante Tour** ist eine Strecke, die du noch fahren willst, zum Beispiel aus komoot: die Linie mit Höhen, ohne Zeiten. Sie zählt nicht als Fahrt und taucht in keiner Summe auf. Navigieren kann Wattspur noch nicht, das kommt mit einer späteren Version.

![Geplante Touren am Mac mit Karte und Höhenprofil](../images/de/planned-tours.png)

## Eine Tour aus komoot holen
Wattspur verbindet sich nicht mit komoot. Du gibst der App eine GPX-Datei:

1. Öffne die Tour in komoot und tippe auf **⋯**.
2. Wähle **GPX-Datei herunterladen**.
3. Gib die Datei an Wattspur: am iPhone und iPad über **Teilen › Wattspur**, am Mac durch Hineinziehen.

Ein **geteilter Link** auf eine Tour reicht nicht. Teilst du ihn am iPhone oder iPad an Wattspur, zeigt die App diese drei Schritte. Dateien aus anderen Planern gehen genauso.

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
- **Detail:** die Karte mit der Linie, darüber unten das Höhenprofil, darunter Strecke, Anstieg, Abstieg, Höhe, Art, Verlauf, Quelle und wann du sie importiert hast. **Navigieren** ist schon zu sehen, geht aber erst mit einer späteren Version. **Geplant vs. gefahren** bleibt bis dahin leer.
- **GPX teilen**, **Umbenennen …**, **In den Papierkorb**, auch mit langem Druck auf eine Tour in der Liste.
- Quer gehalten stehen Liste und Tour nebeneinander, wie bei den Fahrten.

## Am iPad
In der Seitenleiste steht **Geplante Touren** nach **Fahrten**: links die Touren, rechts die gewählte Tour, wie am iPhone. In einem schmalen Fenster steht erst die Liste. Navigiert wird am iPhone, mit einer späteren Version.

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

## Werte
Strecke, Anstieg und Abstieg rechnet Wattspur selbst aus den Punkten der Datei, auf allen Geräten gleich. Die Höhen werden geglättet, und eine Änderung zählt ab 2 m. Darum können die Zahlen etwas von denen in komoot abweichen. Eine Datei ohne Höhen hat keinen Anstieg und kein Höhenprofil.

**GPX teilen** gibt die Originaldatei weiter, zum Beispiel an ein Navi.

## Papierkorb, iCloud und Sicherung
- Gelöschte Touren bleiben **30 Tage** im Papierkorb: am Mac im Papierkorb in der Seitenleiste, am iPhone unter **Mehr › Papierkorb** (Wisch nach rechts holt sie zurück).
- **Mit iCloud** sind die Touren auf Mac, iPhone und iPad dieselben. Ein Gerät mit einer älteren Version zeigt keine Touren; die Fahrten werden weiter abgeglichen. Ohne iCloud bleiben die Touren auf dem Gerät.
- Die **Sicherung** der Bibliothek nimmt die Touren mit. Eine ältere Sicherung ohne Touren lässt sich weiter zurückholen. Das Zurückholen ersetzt die ganze Bibliothek: Touren, die nach der Sicherung dazukamen, sind danach weg.

---
Weiter: [Inhalt](README.md)
