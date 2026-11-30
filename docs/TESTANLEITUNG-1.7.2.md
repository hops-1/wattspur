# Testanleitung iPhone und iPad 1.7.2, Mac 1.11.3

Für Nils. Jeder Punkt bekommt ✓, oder ✗ mit einer kurzen Notiz oder einem Screenshot. Das Release bringt die **Art** für geplante Touren (Rad, Auto, Motorrad; B-398), neue **Filter** für Touren (B-399) und die **Regler** für Länge und Anstieg auch bei den Fahrten (B-401).

**Ergebnis 30.11.2026 (Nils):** alle Tests erfolgreich.

## 0. Vorher

1. Am iPhone und iPad **1.7.2 (55)** aus TestFlight. *Mehr › Über Wattspur* zeigt die Nummer.
2. Am Mac das DMG **1.11.3** installieren und Wattspur aus **Programme** öffnen. *Über Wattspur* zeigt die Nummer.
3. Das CloudKit-Schema ist seit dem 30.11.2026 in Production. In der Konsole ist nichts mehr zu tun.
4. Beide Geräte auf den neuen Stand bringen, bevor du Arten änderst. Ältere Versionen zeigen alle Touren zusammen.

## A. Art am Mac (B-398)

1. Unter **Geplante Touren** stehen alle bisherigen Touren unter **Rad**.
2. Rechtsklick auf eine Tour › **Art ändern** › **Motorrad**: Der Umschalter geht auf **Fahrzeuge**, die Tour bleibt gewählt.
3. **⌘Z**: Die Tour ist wieder eine Rad-Tour.
4. Dasselbe mit dem Knopf mit dem Fahrzeug neben dem Namen.
5. Eine komoot-Tour hineinziehen: Im Blatt **Fahrt oder geplante Tour?** steht die Wahl **Fahrrad / Auto / Motorrad**. Die Tour erscheint in der passenden Rubrik.
6. Eine GPX ohne Zeiten hineinziehen: Das Blatt **Welche Art von Tour?** kommt. **Abbrechen** importiert nichts.

## B. Art am iPhone und iPad (B-398)

1. Im Tab **Touren** steht die Kapsel **Rad ▾** (iPad: der Umschalter der Seitenleiste). Unter **Fahrzeuge** stehen die Auto- und Motorrad-Touren.
2. Lange auf eine Tour drücken › **Art ändern**: Die Kapsel geht mit.
3. Eine Tour öffnen und unten **Art ändern** wählen: Die Tour bleibt offen.
4. Eine komoot-Tour an **Wattspur** teilen: Die Wahl steht im Blatt, danach zeigt die App die Tour in der passenden Rubrik.

## C. Sync (B-398)

1. Am iPhone eine Art ändern: Nach etwa einer Minute stimmt sie am Mac und am iPad.
2. Umgekehrt vom Mac zum iPhone.

## D. Filter für Touren (B-399)

1. Am Mac nach einem Namen suchen. Hinter dem Filter-Knopf die Regler **Länge** und **Anstieg** ziehen: Die Liste folgt, oben steht **x von y Touren**.
2. Einen Regler mit den Pfeiltasten bewegen, wenn er angewählt ist.
3. Unter **Fahrzeuge** nach **Auto** und **Motorrad** filtern.
4. **Zurücksetzen** zeigt wieder alle.
5. Am iPhone und iPad dasselbe mit den Pillen **Länge**, **Anstieg** und **Art**.

## E. Regler bei den Fahrten (B-401)

1. Am Mac neben dem Suchfeld den Knopf mit den Reglern drücken und beide Regler ziehen.
2. Die Grenzen stehen als Chip unter dem Suchfeld; ✕ nimmt sie zurück. Nach einem Neustart der App sind sie noch da.
3. Am iPhone und iPad die Pillen **Länge** und **Anstieg** in der Fahrtenliste, auch quer.
4. Unter **Fahrzeuge** reichen die Regler bis zur längsten Fahrt dieser Rubrik.

## F. Noch offen aus 1.11.2 (B-397)

1. Am Mac die Karte neben die Diagramme legen und mit der Maus über Diagramm und Route fahren: Der Punkt läuft auf beiden mit.

## Nicht vorab geprüft

Das Ziehen der Regler am Mac, **Art ändern** und die Import-Blätter am Mac, der Sync zwischen zwei Geräten, die Fahrtenliste am iPad mit den Reglern und VoiceOver. Bitte darauf besonders achten.

## Wenn etwas nicht klappt

Bitte notieren: Gerät, Version, was du getan hast, was zu sehen war, und die Uhrzeit. Keine echten Touren ins Repository oder in ein Issue.
