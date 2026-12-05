# Testanleitung iPhone und iPad 1.8.2

Für Nils. Jeder Punkt bekommt ✓, oder ✗ mit einer kurzen Notiz oder einem Screenshot. Das Release bringt Fehlerbehebungen aus der ersten Testfahrt: **eine Fahrt statt zwei**, wenn Bosch nur einen Teil deiner Aufnahme hat (B-406), und die **Knöpfe im Querformat** (B-407). Neu ist auch der Schritt bei Google im Test-Umwandler (B-404). Der Mac bleibt 1.11.3.

## 0. Vorher

1. Am iPhone **1.8.2 (59)** aus TestFlight. *Mehr › Über Wattspur* zeigt die Nummer.
2. Die Bosch-Datei (FIT) der Fahrt, die doppelt zählt, bereithalten.

## A. Eine Fahrt statt zwei (B-406)

1. Unter **Fahrten** die zwei Einträge der Testfahrt ansehen und Strecke und Zeit merken.
2. Dieselbe FIT-Datei noch einmal an Wattspur teilen: Danach steht dort **eine** Fahrt. Wattspur meldet sie als ergänzt.
3. Die Fahrt öffnen: Name und Bike wie bei deiner Aufnahme, Leistung und Trittfrequenz für den Bosch-Teil, die Strecke etwa Bosch plus Rest, die Spur ohne Lücke am Übergang.
4. Im **Papierkorb** liegt die alte Aufnahme. Dort nichts wiederherstellen, sonst zählt sie wieder doppelt.
5. In der Übersicht zählt die Fahrt nur einmal.
6. Gibt es in Bosch Flow eine **zweite Fahrt** für den Rest? Teile sie: Sie ersetzt den Rest, es bleibt eine Fahrt.
7. Bei der nächsten Fahrt wie gewohnt: aufnehmen, FIT teilen. Endet Bosch fast gleichzeitig, fragt Wattspur wie bisher **Bosch-Werte übernehmen**.

## B. Knöpfe im Querformat (B-407)

Am besten in der Halterung, so wie beim letzten Mal.

1. Aufnahme starten, iPhone quer: Die runden Knöpfe haben Abstand zum rechten Rand. Oben rechts stehen Uhrzeit und Akku, darunter der Kartenstil, **links daneben** der blaue Pfeil, bei gedrehter Karte noch weiter links der Kompass.
2. **Kartenstapel** tippen: Das Menü öffnet sich.
3. **Nord-Knopf** tippen: Er wechselt die Farbe, in Fahrt dreht sich die Karte.
4. **Berg**, **3D** (nur Apple-Karten) und der blaue Pfeil reagieren.
5. Beide Querlagen probieren (Kamera links und rechts), auch mit Navigation.
6. **Stopp** quer: Das Fenster „Fahrt beenden“ erscheint, daneben schauen keine Knöpfe hervor.
7. Reagiert etwas nicht: notieren, welcher Knopf, welche Seite die Kamera hatte, ob Halterung und Handschuhe im Spiel waren.

## C. Google-Link im Test-Umwandler (B-404)

1. *Mehr › Test-Werkzeuge*: Schalter **an**.
2. In Google Maps eine Route an **Wattspur** teilen: Das Blatt öffnet den Link zuerst bei **Google Maps**. Eine Cookie-Frage beantwortest du selbst.
3. Danach erscheint der Umwandler. Link einfügen, umwandeln: Die Tour liegt unter **Touren**.
4. Springt das iPhone beim Cookie-Knopf in die Google-Maps-App? Stimmt die Tour mit der Route in Google überein?

## D. Mac 1.11.4 (B-406)

**Abgenommen (Nils, 5.12.2026).**

1. Am Mac **1.11.4** aus dem DMG installieren; *Wattspur › Über Wattspur* zeigt die Nummer.
2. Eine Bosch-FIT, die kürzer ist als die Aufnahme am iPhone (wie die Testfahrt), in das Importfenster ziehen oder in den Ordner legen: Es entsteht **eine** Fahrt, die Aufnahme liegt im Papierkorb.
3. Die Fahrt zeigt Bosch-Werte für den Bosch-Teil und die Aufnahme für den Rest, Strecke etwa Bosch plus Rest.

## E. Wie bisher

1. Hochkant sehen die Aufnahme und ihre Knöpfe aus wie in 1.8.1.
2. Eine Aufnahme ohne Bosch-Datei und eine Bosch-Datei ohne Aufnahme kommen an wie bisher.

## Nicht vorab geprüft

Das echte iPhone und die Halterung: Dass die Knöpfe dort jetzt reagieren, ist **nicht belegt**, der Fehler ließ sich im Simulator nicht nachstellen. Außerdem die Höhen-Legende im Querformat (der Simulator liefert keine Höhen), die Mac-App mit einer so zusammengefügten Fahrt, VoiceOver, und beim Google-Schritt dein echter Link.

## Wenn etwas nicht klappt

Bitte notieren: Gerät, Version, was du getan hast, was zu sehen war, und die Uhrzeit. Keine echten Touren, Orte, Links oder Bildschirmfotos mit Karte ins Repository oder in ein Issue.
