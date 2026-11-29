# Testanleitung iPhone und iPad 1.7.1, Mac 1.11.1

Für Nils. Jeder Punkt bekommt ✓, oder ✗ mit einer kurzen Notiz oder einem Screenshot. Das Release bringt **Steigungsfarben** für geplante Touren und für Fahrten (B-394, B-396), die **gekoppelte Stelle** in Karte und Profil (B-392), am Mac **alle Kartenstile** für Touren (B-393) und den Wechsel zum Tab **Touren** nach dem Import (B-395). Die Punkte aus `TESTANLEITUNG-1.7.md` gelten weiter.

## 0. Vorher

1. Am iPhone und iPad **1.7.1 (54)** aus TestFlight. *Mehr › Über Wattspur* zeigt die Nummer.
2. Am Mac das DMG **1.11.1** installieren und Wattspur aus **Programme** öffnen. *Über Wattspur* zeigt die Nummer.
3. An Datenbank und iCloud-Schema ändert sich nichts. In der CloudKit-Konsole ist nichts zu tun.

## A. Geplante Tour am Mac (B-392 bis B-394)

1. Unter **Geplante Touren** eine Tour mit Höhen wählen: Linie und Höhenprofil sind nach Steigung gefärbt, unten links auf der Karte steht die Legende.
2. Mit der Maus über das Profil fahren: Über dem Profil stehen Kilometer, Höhe und Steigung, auf der Karte läuft ein Punkt mit.
3. Mit der Maus über die Route fahren: Der Strich im Profil läuft mit.
4. Klicken: Die Stelle bleibt stehen (Stecknadel). **Esc** oder ein zweiter Klick löst sie.
5. Der Knopf mit der Kurve oben links schaltet die Farben aus (Linie blau) und wieder ein.
6. Knopf oben rechts: die Kartenstile der Reihe nach wählen. Die Linie ist auf jedem gut zu sehen. Die Wahl gilt auch bei den Fahrten.
7. Einmal im dunklen Erscheinungsbild ansehen.

## B. Geplante Tour am iPhone und iPad (B-392, B-394)

1. Eine Tour öffnen: Karte und Profil sind nach Steigung gefärbt.
2. Den Finger über das Profil ziehen: Statt der Legende stehen die Werte da, auf der Karte läuft ein Punkt mit.
3. Auf die Route tippen: Die Stelle erscheint im Profil. Ein Tipp daneben nimmt sie weg.
4. Den Farbknopf antippen: aus und wieder ein.
5. iPad und iPhone quer: Karte, Profil und Legende passen.

## C. Import am iPhone (B-395)

1. Eine komoot-Tour als GPX-Datei an **Wattspur** teilen und als **Geplante Tour** importieren: Die App zeigt danach den Tab **Touren**.
2. Dieselbe Datei noch einmal: Auch dann zeigt sie **Touren**.
3. Eine gefahrene Tour importieren: Die App verhält sich wie bisher.

## D. Fahrten am Mac (B-396)

1. Eine Fahrt mit Höhen öffnen und oben links auf der Karte den Knopf mit der Kurve drücken: Karte und Höhenprofil sind nach Steigung gefärbt.
2. Mit der Maus über das Profil fahren: Strecke, Höhe und Steigung stehen neben der Überschrift, der Punkt läuft auf der Karte mit.
3. Unter dem Diagramm-Umschalter **Zeit** wählen: Die Farben bleiben, Pausen sind Lücken.
4. **PDF exportieren:** Karte und Höhenprofil sind gefärbt, die Spur hat keine weißen Lücken.
5. Die Färbung nach **Höhe** wählen und noch ein PDF erzeugen: auch dort keine Lücken.
6. Den Knopf wieder ausschalten: Alles sieht aus wie bisher.

## E. Fahrten am iPhone und iPad (B-396)

1. Eine Fahrt öffnen und im Menü oben links auf der Karte **Steigung** wählen: Spur gefärbt, kleine Legende unten links; ein Tipp klappt sie zusammen.
2. Im Diagramm zur Seite **Höhe** wischen (iPad: das Höhendiagramm): Es hat dieselben Farben.
3. Den Finger im Höhendiagramm halten und ziehen: Kilometer, Höhe und Steigung in Prozent, der Punkt läuft auf der Karte mit.
4. **Einfarbig** und **Höhe** wählen: Karte und Diagramm wie bisher.
5. Quer und im dunklen Erscheinungsbild ansehen.
6. Stimmen die Farben zu dem, was du auf der Strecke kennst? Bitte notieren, wenn ein flaches Stück bunt flackert oder ein Anstieg fehlt.

## Bekannt

Am iPhone liegt die Legende auf der Karte über dem Apple-Karten-Logo unten links.

## Wenn etwas nicht klappt

Bitte notieren: Gerät, Version, was du getan hast, was zu sehen war, und die Uhrzeit. Keine echten Touren ins Repository oder in ein Issue.
