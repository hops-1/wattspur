# Testanleitung iPhone und iPad 1.7, Mac 1.11

Für Nils. Jeder Punkt bekommt ✓, oder ✗ mit einer kurzen Notiz oder einem Screenshot. Das Release bringt **Geplante Touren, Teil 1** (B-372, B-373, B-385, B-386): Eine in komoot geplante Tour kommt als GPX-Datei an, liegt unter **Touren** und ist auf allen Geräten zu sehen. Navigiert wird noch nicht. Die Punkte aus den Testanleitungen 1.6.9 bis 1.6.11 gelten weiter.

## 0. Vorher

1. Das neue CloudKit-Schema ist **in Production**. Ohne diesen Schritt synchronisieren die Touren in TestFlight und im DMG nicht. Zwei Schritte, in dieser Reihenfolge (Anleitung: `RELEASE.md`, Abschnitt 4):
   - Schema in Development vervollständigen: einen Debug-Build der Mac-App mit iCloud-Signatur einmal mit `-WattspurInitCloudKitSchema YES` starten. Die App legt alle Typen und Felder an und beendet sich. Ein normaler Start mit Sync reicht nicht: `CD_plannedRouteID` an der Fahrt setzt 1.7 noch nie, das Feld würde fehlen.
   - In der CloudKit-Konsole (Container von Wattspur) *Deploy Schema Changes …*. Neu sein müssen der Typ `CD_PlannedRoute` und bei `CD_Ride` das Feld `CD_plannedRouteID`.
2. Am Mac mit der **alten** Version eine Sicherung anlegen (*Ablage › Mediathek-Backup … › Sichern …*) und aufheben.
3. Am iPhone und iPad **1.7 (53)** aus TestFlight, am Mac **1.11**. *Mehr › Über Wattspur* und *Über Wattspur* zeigen die Nummern.
4. Auf allen Geräten ist der iCloud-Sync an.

## A. Eine komoot-Tour am iPhone

1. In komoot eine **geplante** Tour öffnen, **⋯** › **GPX-Datei herunterladen** und die Datei an **Wattspur** teilen. Öffnet sich Wattspur nicht von selbst, die App öffnen.
2. Es kommt das Blatt **Fahrt oder geplante Tour?** mit Karte, Name, Strecke und Höhenmetern. **Geplante Tour** ist vorgewählt. Importieren.
3. Der Tab **Touren** zeigt die Tour als Karte mit blauer Linie. Strecke und Höhenmeter passen ungefähr zu komoot (Wattspur rechnet die Höhenmeter selbst, ein kleiner Unterschied ist in Ordnung).
4. Die Tour antippen: Karte, Höhenprofil, Werte. **Navigieren** ist zu sehen, aber aus. **GPX teilen** bietet die Datei an. **Umbenennen …** ändert den Namen.
5. Dieselbe Datei noch einmal teilen: Die Tour gibt es weiter nur einmal.
6. In komoot die Tour **als Link** teilen (an Wattspur): Es kommt der Hinweis in drei Schritten zur GPX-Datei, keine Tour.
7. Unter **Touren** suchen und die Pillen **Rundtouren**, **Von A nach B** und **Strecke** antippen; ✕ setzt zurück.
8. Eine Tour **In den Papierkorb**, dann unter *Mehr › Papierkorb* mit einem Wisch nach rechts zurückholen.

## B. Eine Tour am Mac

1. In der Seitenleiste **Geplante Touren** (⌘7) öffnen und eine zweite komoot-Datei in die Liste ziehen. Das Blatt fragt, **Geplante Tour** ist vorgewählt. Importieren.
2. Die Tour steht in der Tabelle mit Routenform, Strecke, Anstieg und Quelle **komoot**. Karte (Linie blau) und Höhenprofil passen.
3. Umbenennen, **GPX teilen**, mit der Rückschritt-Taste in den Papierkorb, mit ⌘Z zurück.
4. Eine komoot-Datei in den **überwachten Ordner** legen: Sie kommt ohne Frage als Tour an.
5. Den Mac einmal im dunklen Erscheinungsbild ansehen.

## C. Sync zwischen den Geräten

1. Die Tour vom Mac (B) erscheint nach kurzer Zeit am iPhone und iPad, die Tour vom iPhone (A) am Mac.
2. Eine Tour am iPhone umbenennen: Der Name kommt am Mac an.
3. Eine Tour am Mac in den Papierkorb legen: Sie verschwindet am iPhone aus **Touren** und steht dort im Papierkorb.
4. Die Fahrten sind auf allen Geräten wie vorher.

## D. Fahrten wie bisher

1. Eine **gefahrene** Tour als GPX-Datei teilen oder hineinziehen: Sie wird ohne Frage eine Fahrt, wie vorher.
2. Eine FIT-Datei aus der Flow-App importieren: wie vorher.
3. Eine kurze Aufnahme am iPhone starten und beenden: wie vorher.

## E. iPad und kleines Fenster

1. iPad: In der Seitenleiste steht **Geplante Touren** nach **Fahrten**. Quer stehen Liste und Tour nebeneinander. Dort steht, dass am iPhone navigiert wird.
2. iPhone: Die Tab-Leiste hat fünf Tabs und passt im Hoch- und Querformat.

## F. Sicherung mit Touren

1. Am Mac **und** am iPhone eine neue Sicherung anlegen. Beide melden Erfolg.
2. **Optional, nur direkt danach:** Am Mac eine Tour in den Papierkorb legen, dann die eben erstellte Sicherung zurückholen. Die Tour ist wieder in der Liste. **Achtung:** Das Zurückholen ersetzt die Bibliothek, mit Sync auch in iCloud. Alles, was seit der Sicherung dazugekommen ist, ist danach weg. Die ersetzte Bibliothek bleibt im Ordner „Library Before Restore …“.

## Wenn etwas nicht klappt

Bitte notieren: Gerät, Version, was du getan hast, was zu sehen war, und die Uhrzeit. Die Datei, die nicht ankam, bleibt bei dir; für einen Test reicht eine Beschreibung. Keine echten Touren ins Repository oder in ein Issue.
