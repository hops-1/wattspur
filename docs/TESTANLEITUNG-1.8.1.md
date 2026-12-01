# Testanleitung iPhone und iPad 1.8.1

Für Nils. Jeder Punkt bekommt ✓, oder ✗ mit einer kurzen Notiz oder einem Screenshot. Das Release bringt **Google-Maps-Routen über eine GPX-Datei**: einen Hinweis beim Teilen (B-390), einen **Test-Schalter** mit dem Umwandler in der App (B-404) und einen Fix an den Abbiegepfeilen (B-405). Der Mac bleibt 1.11.3.

## 0. Vorher

1. Am iPhone **1.8.1 (58)** aus TestFlight. *Mehr › Über Wattspur* zeigt die Nummer.
2. In Google Maps eine Route bereitlegen, die du kennst (ein Verkehrsmittel gewählt, gern mit einem Zwischenziel).

## A. Abbiegepfeile (B-405)

1. Die umgewandelte Google-Route aus dem Test öffnen oder neu importieren und **Navigieren** tippen (oder abfahren): Wo früher **Kehre rechts** stand, steht jetzt ein Pfeil **links**.
2. Beim nächsten Fahren mit Navigation: Zeigt ein Pfeil zur falschen Seite? Dann nur Kilometer und was notieren, keine Orte.

## B. Hinweis beim Teilen, Schalter aus (B-390)

1. *Mehr › Test-Werkzeuge*: **Google-Routen über mapstogpx.com** ist **aus**.
2. In Google Maps die Route **teilen** und **Wattspur** wählen: Es kommt der Hinweis in drei Schritten. Wattspur öffnet sich nicht.
3. Aus der Route mit einem Umwandler eine GPX-Datei machen und an Wattspur teilen: Nach der Frage nach der Art liegt die Tour unter **Touren**.

## C. Test-Schalter an (B-404)

1. *Mehr › Test-Werkzeuge*: Schalter **an**.
2. In Google Maps die Route an **Wattspur** teilen. Das ist der **Kurzlink**, der noch nie geprüft wurde: Wattspur öffnet sich mit dem Blatt **Routen-Umwandler** und der Seite mapstogpx.com.
3. Den Link in das Feld **einfügen** und die Umwandlung starten. Lehnt die Seite den Kurzlink ab, den Text der Meldung notieren (ohne den Link).
4. Das Blatt schließt von selbst, Wattspur fragt nach der **Art**, die Tour liegt unter **Touren**. Stimmt sie mit dem Weg in Google überein?
5. Ist die Seite bedienbar (seitlich schieben)? Kommt eine Abfrage zu Cookies oder Werbung, und stört sie?
6. Ein Link auf der Seite, der woandershin führt, öffnet sich in **Safari** (nichts spenden oder anmelden, nur ansehen).
7. **Schließen** bricht ab, ohne etwas zu importieren.
8. Schalter wieder **aus**: Beim Teilen kommt wieder der Hinweis aus B.

## D. Während einer Aufnahme

1. Aufnahme starten, in Google Maps die Route an Wattspur teilen: Die Aufnahme bleibt vorn, kein Blatt.
2. Aufnahme beenden, kurz zu einer anderen App wechseln und Wattspur wieder öffnen: Jetzt kommt das Blatt (nur innerhalb einer Stunde nach dem Teilen).
3. Blatt offen und eine Aufnahme über CarPlay oder Siri starten: Das Blatt schließt, die Aufnahme ist zu sehen. (Nicht vorab geprüft.)

## E. iPad

1. Unter **Einstellungen › Test-Werkzeuge** steht derselbe Schalter; Teilen aus Google Maps verhält sich wie am iPhone. (Nicht vorab geprüft.)

## F. Wie bisher

1. Eine komoot-Tour als GPX teilen: kommt an wie in 1.8.
2. Ein geteilter komoot-Link zeigt weiter seine drei Schritte.

## Nicht vorab geprüft

Die echte Seite mit diesem Build (geprüft ist nur eine erfundene Seite auf dem Mac und vorher der Download mit einer Wegwerf-App), der Kurzlink aus der Google-Maps-App, Links nach außen am Gerät, eine Aufnahme bei offenem Blatt, das iPad, VoiceOver. Die neue Pfeil-Regel zeigt auf der Komoot-Tour aus V-26 dieselben 72 Pfeile wie vorher (am Rechner verglichen, nicht gefahren).

## Wenn etwas nicht klappt

Bitte notieren: Gerät, Version, was du getan hast, was zu sehen war, und die Uhrzeit. Keine echten Touren, Orte, Links oder Bildschirmfotos mit Karte ins Repository oder in ein Issue.
