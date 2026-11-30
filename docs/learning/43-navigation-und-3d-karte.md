# 43 – Navigation und 3D-Karte

Stories: V-26, B-374, B-375 und B-377 (iOS 1.8, 30.11.2026). Davor: [Lern-Notiz 42](42-geplante-touren.md). Handbuch: [Navigieren](../user-guide/de/10-planned-tours.md#navigieren).

## Was gebaut wurde
- **Spike (V-26):** Wegwerf-Code hat die Abbiegehinweise an einer echten Radtour gezeigt. Erst danach stand die Regel fest: Richtungswechsel über 45° auf 25 m.
- **Design (B-374):** Nils hat je Ansicht eine Variante gewählt, bevor Code entstand.
- **Position auf der Tour (B-375):** `RouteProgress` im Kern sagt, wie weit die Fahrt auf der Linie ist, wie weit daneben und ob sie abgekommen ist.
- **Hinweise (B-375):** `TurnInstructions` leitet die Abzweige aus der Form der Linie ab. `RouteGuidance` fasst beides zu dem zusammen, was der Bildschirm zeigt.
- **iPhone (B-375):** „Navigieren“ startet eine normale Aufnahme, die eine Tour mitnimmt. Die Aufnahme hat dabei einen neuen Aufbau bekommen.
- **3D-Karte (B-377):** `RecordingPerspective` und `RecordingMapZoom` im Kern legen Neigung, Platz des eigenen Punkts und Kameraabstand fest.

## Was die Stories gelernt haben
- **Messen, bevor man baut.** Mit der ersten Regel (35°) war ein großer Teil der Pfeile unnötig. Mit 45° blieben 72 statt 91 Hinweise, und die hilfreichen blieben gleich viele. Etwa jeder dritte ist weiter unnötig: Aus der Linie allein sieht man keine Kreuzung.
- **Nicht einfach den nächsten Punkt nehmen.** Bei Schleifen und Hin- und Rückwegen liegt die nächste Stelle der Linie oft ganz woanders. `RouteProgress` sucht darum nur vorwärts. Eine weit entfernte Stelle zählt erst nach 60 m in Fahrtrichtung.
- **Zwei Schwellen gegen Flackern.** Abgekommen ab 40 m, zurück erst ab 25 m.
- **Die Fahrt soll ohne Bibliothek navigieren.** Die Tour mit ihrer Linie steht im Aufnahme-Protokoll. So liest die Fahrt nichts neu (B-380), und nach einem Abbruch geht die Navigation weiter (B-383): Die gespeicherten Punkte werden noch einmal durchgerechnet.
- **Karten verhalten sich geneigt anders.** MapKit neigt nur aus der Nähe um 60°, eigene Linien wurden in der Ferne dick, und OpenStreetMap-Kacheln sind unscharf und deutlich mehr. Darum gibt es 3D nur mit den Apple-Karten.
- **Nichts an der Karte ändern, während SwiftUI zeichnet.** Die Kamera in `updateUIView` zu setzen ließ die App hängen. Sie wird jetzt einen Schritt später gesetzt (`DispatchQueue.main.async`).

## Swift-Konzepte
- **`struct` mit `mutating func`:** `RouteProgress` ist ein Wert mit Gedächtnis. Man gibt ihm eine Position nach der anderen. Im Test reicht eine Liste erfundener Punkte, ohne GPS und ohne Karte.
- **Aufzählung mit Wert:** `case offRoute(metresToRoute: Double?)` trägt die Zahl gleich mit. Der Bildschirm muss keinen Zustand erraten.
- **`Task.detached`:** Die Abzweige der ganzen Tour werden neben dem Haupt-Thread berechnet. Positionen, die inzwischen kommen, werden danach nachgeholt.
- **Berechnete Eigenschaft statt zweitem Zustand:** `tilted` ergibt sich aus Wunsch, „Fahrtrichtung oben“ und Kartenstil. So bleibt der Wunsch nach 3D erhalten, während eine OpenStreetMap-Karte flach ist.
- **Altes Format lesen:** Neue Felder im Aufnahme-Protokoll sind optional. Aufnahmen von früher lassen sich weiter lesen.

## Nachtrag: Auto-Touren (B-403)
Nach dem ersten Test wollte Nils auch im Auto navigieren. Die Rechnung wusste nie etwas vom Fahrzeug; gesperrt waren nur der Knopf und die Wahl des Geräts. `RecordingDevice.navigating` gibt jetzt immer ein Gerät zurück, darum ist der Rückgabewert nicht mehr optional und der Compiler zeigt jede Stelle, die noch mit „keins“ rechnete.

## Selbst nachprüfen
1. `swift test --no-parallel --filter 'RouteProgress|TurnInstructions|RouteGuidance|RecordingPerspective|RecordingMapZoom'` im Paket `WattspurKit`: alle Tests grün.
2. Die iPhone-App im Simulator mit erfundenen Touren (`-WattspurDemoTours 5`) starten, eine Rad-Tour öffnen und **Navigieren** tippen: Das Fenster zeigt den Abstand zur Route, der Start ist grün.
