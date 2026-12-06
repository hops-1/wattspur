# Testanleitung iPhone und iPad 1.9.1, Mac 1.12.1

Für Nils. Jeder Punkt bekommt ✓, oder ✗ mit einer kurzen Notiz oder einem Screenshot. Neu ist **Geplant gegen gefahren in der Karte der Fahrt** und das **Zuordnen einer Fahrt zu einer Tour** (B-411). Die Punkte aus `TESTANLEITUNG-1.9.md` gelten weiter.

## 0. Vorher

1. Am iPhone **1.9.1 (62)** aus TestFlight, am Mac **1.12.1**. *Mehr › Über Wattspur* zeigt die Nummer.
2. Eine Tour in den Touren und eine Fahrt, die ihr gefolgt ist: einmal mit Navigation in Wattspur gefahren, einmal ohne (zum Beispiel nur mit Komoot).

## A. Fahrt mit Tour: Vergleich in der Karte

1. Die Fahrt öffnen, die du in Wattspur navigiert hast. Unter den Zahlen steht die Karte **Geplant vs. gefahren** mit dem Namen der Tour.
2. Der Schalter **Tour auf der Karte zeigen** ist an: Die Tour liegt breit in Blau unter der Fahrt, die Abweichungen sind orange. Aus: nur die Fahrt.
3. Den Kartenstil wechseln (OpenStreetMap, CyclOSM, Satellit): Die blaue Tour und das Orange bleiben.
4. Die Zahlen von Tour und Fahrt, der Anteil auf der Tour und je Umweg oder Abkürzung eine Zeile stimmen mit dem überein, was du gefahren bist.
5. Mit dem Menü **⋯** auf der Karte: **Andere Tour wählen …** tauscht die Tour, **Verknüpfung mit der Tour lösen** nimmt sie weg.

## B. Fahrt ohne Tour

1. Die Fahrt öffnen, die du nur mit Komoot gefahren bist. Es erscheint **Mit einer Tour vergleichen?** mit dem Namen der Tour.
2. **Vergleichen** ordnet sie zu, die Karte erscheint wie in A. Stimmt der Vorschlag?
3. **Andere Tour …** listet alle Touren; eine Wahl ordnet sie zu.
4. Eine Fahrt, die zu keiner Tour passt: keine Karte, nur die Zeile **Mit einer Tour vergleichen**, wenn es Touren gibt.

## C. Die Tour

1. In der Tour steht die Liste ihrer Fahrten. Ein Tipp öffnet die Fahrt (am iPhone in einem Blatt mit **Fertig**, am Mac in der Liste der Fahrten mit **Zurück zu den Touren**).

## D. Nachbesserung (Build 63)

1. Tour violett gepunktet, Abweichungen gelb: Sind sie von „Neu“ und „Schon gefahren“ zu unterscheiden?
2. Ein Tipp auf eine Abweichung setzt den Punkt auf Karte und Diagramme (am iPhone scrollt die Karte ins Bild).
3. Die Karte „Geplant vs. gefahren“ lässt sich einklappen; auf breitem Mac-Fenster oder iPad liegt sie rechts neben den Diagrammen.
4. Eine Rundtour: Am Ziel steht keine „Abgekürzt … 38 km ausgelassen“ mehr.

## Nicht vorab geprüft

Die Bildschirme im Simulator und am Mac, und eine echte Fahrt. Außerdem: die Fahrt kann in mehreren Teilen vorliegen.

## Wenn etwas nicht klappt

Bitte notieren: Gerät, Version, was du getan hast, was zu sehen war, und die Uhrzeit. Keine echten Touren, Orte, Links oder Bildschirmfotos mit Karte ins Repository oder in ein Issue.
