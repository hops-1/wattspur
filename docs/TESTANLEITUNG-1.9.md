# Testanleitung iPhone und iPad 1.9, Mac 1.12

Für Nils. Jeder Punkt bekommt ✓, oder ✗ mit einer kurzen Notiz oder einem Screenshot. Neu sind die **Live-Aktivität mit Hinweis** (B-376), die **Richtung zurück zur Route** (B-378) und **Geplant gegen gefahren** (B-409, auch am Mac). Dazu der Fix des Höhenprofils am Start der Navigation.

## 0. Vorher

1. Am iPhone **1.9 (61)** aus TestFlight, am Mac **1.12**. *Mehr › Über Wattspur* zeigt die Nummer.
2. Eine geplante Tour **mit Höhendaten** unter **Touren** bereithalten, und eine Fahrt, die dieser Tour gefolgt ist.

## A. Live-Aktivität mit Hinweis (B-376)

1. Navigation zur Tour starten, die Aufnahme beginnen, das iPhone sperren.
2. Der Sperrbildschirm zeigt in einem blauen Feld den nächsten Pfeil, groß den Abstand, daneben einen runden Pause-Knopf. Oben steht, was von der Tour noch bleibt; Zeit, Strecke und Tempo stehen klein darunter.
3. Der Pause-Knopf pausiert und setzt fort.
4. Dynamic Island: Pfeil und Abstand, kompakt und aufgeklappt.
5. In CarPlay (oder auf der Watch): die kleine Kachel mit Pfeil und Abstand.
6. Der Abstand springt bei etwa 500, 200 und 50 m und am Abzweig; es kommt kein Ton und keine Mitteilung.
7. Fehlt unterwegs bei gesperrtem iPhone ein Hinweis, oder kommt er zu spät? Das ist der wichtigste Punkt.
8. **Navigation beenden:** Die Live-Aktivität zeigt wieder die Werte wie bisher.

## B. Richtung zurück zur Route (B-378)

1. Die Route absichtlich verlassen (mehr als etwa 40 m): Dein Punkt wird orange, eine gepunktete orange Linie führt zur Route.
2. Im Info-Fenster steht ein Pfeil, der zu deiner Fahrtrichtung gedreht ist, mit Abstand und Himmelsrichtung. Zeigt der Pfeil dorthin, wo die Route wirklich liegt?
3. Auf dem Sperrbildschirm steht „Abgekommen“ mit Abstand und Himmelsrichtung.
4. Zurück auf der Route verschwinden Linie und Zeile.
5. Eine Abkürzung fahren, die weiter vorn wieder auf die Route führt: Die Linie zeigt nach vorn, nicht zurück.

## C. Geplant gegen gefahren (B-409)

1. Am iPhone, iPad und Mac eine Fahrt öffnen, die einer Tour gefolgt ist, und die Tour mit ihren Fahrten: Es gibt die Seite „Geplant gegen gefahren“ mit einer Karte für beide Linien (Tour blau, Fahrt magenta, Abweichungen orange).
2. Die Zahlen beider Linien stehen nebeneinander, je Umweg, Abkürzung und nicht gefahrenem Stück eine Zeile.
3. Stimmen die Abweichungen mit dem überein, was du gefahren bist?

## D. Höhenprofil am Start (Fix)

1. Navigation starten, auf **Tempo** stehen: Vor den ersten paar hundert Metern zeigt die Seite die geplante Höhe in Grau, mit einem Hinweis, statt nur „Das Profil erscheint …“.

## E. Wie bisher

1. Eine Aufnahme ohne Navigation sieht aus wie in 1.8.3, die Live-Aktivität zeigt die Werte.

## Nicht vorab geprüft

Sperrbildschirm, Dynamic Island, Karte und Info-Fenster im Simulator, die Höhe der Live-Aktivität (Grenze 160 pt) und eine echte Fahrt. Außerdem Auto- und Motorrad-Touren und VoiceOver.

## Wenn etwas nicht klappt

Bitte notieren: Gerät, Version, was du getan hast, was zu sehen war, und die Uhrzeit. Keine echten Touren, Orte, Links oder Bildschirmfotos mit Karte ins Repository oder in ein Issue.
