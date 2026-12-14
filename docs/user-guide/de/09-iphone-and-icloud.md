# iPhone und iCloud

Ab Wattspur 1.8.4 gibt es Wattspur auch auf dem iPhone, zuerst für Tester über TestFlight. Mac und iPhone teilen sich über iCloud **eine Mediathek**: Was du am iPhone aufnimmst, ist kurz darauf am Mac, und was du am Mac importierst, siehst du am iPhone. Das iCloud ist dein eigenes. Es gibt keinen Wattspur-Server und kein Wattspur-Konto.

## Wattspur aufs iPhone bringen
1. Du bekommst eine Einladung zu **TestFlight** per E-Mail oder als Link.
2. Lade die App **TestFlight** aus dem App Store und öffne darin die Einladung.
3. Tippe bei Wattspur auf **Installieren**.

## Sync einschalten
**Am Mac:** **Wattspur › Einstellungen › iCloud › Mit iCloud synchronisieren**. Jedes Mal legt Wattspur vorher eine Sicherung deiner Mediathek daneben an. Der Sync beginnt beim nächsten Start von Wattspur. Das erste Hochladen dauert je nach Menge ein paar Minuten.

**Am iPhone:** **Mehr › iCloud & Bibliothek › Mit iCloud synchronisieren** ist bei einer neuen Installation schon an. Nach dem ersten Abgleich sind deine Fahrten vom Mac da.

Mac und iPhone müssen mit demselben Apple Account bei iCloud angemeldet sein.

**Was synchronisiert wird:** Fahrten mit Zeitreihen, Routen und Originaldateien, Bikes, Profil, Ziele, gespeicherte Strecken und der Papierkorb. Deine Einstellungen und der überwachte Ordner bleiben auf jedem Gerät für sich.

**Wie schnell:** Eine Änderung ist nach 30 Sekunden bis etwa einer Minute auf dem anderen Gerät. Ohne Netz nimmt das iPhone normal auf. Die Fahrt kommt an den Mac, sobald wieder Netz da ist.

## Der Bereich „Mehr“
Ab 0.6.2 ist **Mehr** eine Liste wie die Einstellungen von iOS. Jede Zeile öffnet eine eigene Seite:
- **Profil** (oben, mit Foto und Name), ab iPhone 1.1 in drei Teilen:
  - **Für die Kalorien:** Name, Foto, Gewicht, Größe, Geburtsjahr und Geschlecht. **Bearbeiten** oben rechts ändert sie am iPhone; mit iCloud gelten sie auch am Mac, und was du am Mac änderst, kommt aufs iPhone. Werte außerhalb von 20–300 kg und 80–250 cm werden nicht gespeichert.
  - **Summen je Sportart:** Strecke, Fahrten, Fahrzeit, längste Fahrt und Höchsttempo, für Rad, Fahrzeuge und Laufen getrennt. Eine Autofahrt zählt nie beim Rad.
  - **Geräte:** deine Bikes, Fahrzeuge und Schuhe mit ihren Kilometern; ein Tipp öffnet eines, **Bearbeiten** ändert Name, Art, Farbe, Foto, Hersteller, Modell und die Kilometer vor Wattspur, beim Rad auch den Schalter **E-Bike**. **Gerät hinzufügen** legt ein neues an, zum Beispiel dein Auto. Archivieren geht dort auch; das letzte Gerät bleibt. Ein archiviertes Gerät ohne Fahrten lässt sich dort ab iPhone 1.1.1 mit **Gerät löschen** löschen; hat es noch Fahrten, weise sie erst einem anderen Gerät zu. Mit iCloud kommt alles auf den Mac.
- **Karten:** der Kartenstil für alle Karten.
- **iCloud & Bibliothek:** Sync an oder aus, wann zuletzt synchronisiert wurde, Hinweise bei Problemen.
- **Papierkorb:** gelöschte Fahrten, 30 Tage lang.
- **Hilfe & Handbuch:** dieses Handbuch und die Neuigkeiten jeder Version.
- **Über Wattspur:** Version, Quellen der Karten und Datenschutz.
- **Test-Werkzeuge:** nur in Builds über TestFlight.

Im Querformat steht die Liste links und die gewählte Seite rechts.

## Doppelte Fahrer und Bikes
Ein neues iPhone legt zuerst seinen eigenen Fahrer und sein eigenes „Mein eBike“ an. Nach dem ersten Abgleich führt Wattspur sie mit denen vom Mac zusammen, auf beiden Geräten. Es bleibt immer der ältere Eintrag, also meist der vom Mac. Dasselbe gilt für Ziele und für eine Datei, die du an beiden Geräten importiert hast.

## Ist alles synchronisiert?
- **Am Mac:** **Einstellungen › iCloud** zeigt „An. Zuletzt synchronisiert vor …“.
- **Am iPhone:** **Mehr › iCloud & Bibliothek › Zuletzt synchronisiert**.

Kurze Verzögerungen sind normal und bekommen keine Meldung. Einen Hinweis siehst du, wenn:
- das Gerät nicht bei iCloud angemeldet ist oder iCloud für Wattspur aus ist,
- dein iCloud-Speicher voll ist,
- seit zwei Minuten keine Verbindung besteht.

Am iPhone steht zusätzlich eine Warnung, solange Änderungen noch auf den Upload warten.

## Vorsicht beim Ausschalten
Schaltest du am iPhone iCloud für Wattspur aus (**Einstellungen › dein Name › iCloud**) oder meldest dich von iCloud ab, löscht iOS die Kopie auf dem iPhone. Deine Fahrten bleiben in iCloud und am Mac und kommen nach dem Einschalten zurück. Eine Fahrt, die noch nicht hochgeladen war, kann dabei aber verloren gehen. Schalte deshalb erst aus, wenn bei **Zuletzt synchronisiert** keine Warnung steht.

## Ohne iCloud
Wenn du iCloud nicht nutzen willst, oder dein Speicher voll ist und du kein größeres Abo möchtest, schalte am iPhone **Mehr › iCloud & Bibliothek › Mit iCloud synchronisieren** aus. Das gilt ab dem nächsten Öffnen von Wattspur. Die Fahrten bleiben dann auf dem iPhone, neue Aufnahmen auch. Eine Fahrt schickst du mit **GPX teilen** an den Mac, z. B. per AirDrop, und importierst sie dort wie jede andere Datei.

**Der Ordner-Austausch ist beendet:** Bis zur iPhone-App 0.5 und Wattspur 1.8.9 konnte das iPhone auch die Fahrten zeigen, die der Mac in den Ordner „Wattspur Import“ schrieb. Mit der iPhone-App 0.6 und Wattspur 1.8.10 gibt es diesen Weg nicht mehr. Hast du ihn genutzt, sagt dir das iPhone das einmal. Schalte an beiden den Sync mit iCloud ein, dann kommen deine Fahrten vom Mac auf das iPhone. Einen Unterordner „iPhone“ im Import-Ordner braucht Wattspur nicht mehr; du kannst ihn löschen.

## Eine Fahrt ansehen
Tippe in der Liste auf eine Fahrt. Oben steht die Karte, direkt darunter die Diagramme.
- **Wischen:** Mit iCloud hat jede Messgröße eine eigene Seite: Tempo, Leistung, Trittfrequenz, Puls und Höhe. Es gibt nur Seiten für Werte, die die Fahrt hat. Die Punkte unten zeigen, wo du bist. Jede Seite nennt das Maximum und den Durchschnitt, bei der Höhe den Anstieg und den Abstieg.
- **Finger halten und ziehen:** Eine Linie markiert die Stelle. Oben steht dann die Strecke und der Wert an dieser Stelle, z. B. „0,4 km · 25,2 km/h“. Auf der Karte zeigt ein Punkt, wo das war. Lässt du los, verschwinden Linie und Punkt.

## Eine Fahrt bearbeiten
Mit dem Stift oben rechts in der Detailansicht änderst du den **Namen** und das **Bike** einer Fahrt. Mit iCloud kommt die Änderung auch am Mac an. Ohne iCloud bleibt sie auf dem iPhone.

## Fahrten aus der Flow-App
Die Bosch-Datei einer Fahrt hat mehr Werte als eine GPS-Aufnahme, z. B. Leistung und Trittfrequenz. So kommt sie auf das iPhone:
1. Öffne in der **Flow-App** die Fahrt und teile sie als **FIT**-Datei.
2. Wähle im Teilen-Menü **Wattspur**. Eine FIT- oder GPX-Datei in der **Dateien-App** kannst du ebenso mit Wattspur öffnen.

**Mit iCloud** wird daraus eine Fahrt auf dem iPhone, und sie kommt auch an den Mac. Wattspur stellt dieselben Fragen wie am Mac:
- **Welches Fahrzeug?** Eine GPX-Datei sagt nicht, zu welchem Bike oder Fahrzeug sie gehört. Bei zwei oder mehr fragt Wattspur.
- **Schon in der Bibliothek:** Hast du die Fahrt auch mit dem iPhone aufgenommen, kannst du **Bosch-Werte übernehmen**, **Beide behalten** oder **Überspringen**. Wattspur zeigt dazu Start, Strecke und Zeit von beiden.
- Eine GPX-Datei zu einer Bosch-Fahrt hängt Wattspur an die Fahrt an. Die Bosch-Werte bleiben.
- **Eine Tour in mehreren Bosch-Teilen:** Die Flow-App teilt eine Tour mit langen Pausen in mehrere Fahrten, das iPhone nimmt sie als eine auf. Liegen die Bosch-Fahrten ganz in der Zeit deiner Aufnahme und ergeben zusammen ihre Strecke, fügt Wattspur sie zu einer Fahrt zusammen. Sie bekommt Name und Bike der Aufnahme und deren Puls, Schräglage und Belag. Die Aufnahme selbst kommt in den Papierkorb, dort kannst du sie wiederherstellen. Es ist egal, welche Datei zuletzt kommt. Hast du die Teile schon früher importiert, lege eine ihrer FIT-Dateien noch einmal ab.
- **Eine Bosch-Fahrt über mehrere Aufnahmen:** Manchmal speichert die Flow-App den Hin- und den Rückweg eines Tages als eine Fahrt, das iPhone als zwei Aufnahmen. Liegen die Aufnahmen ganz in der Zeit der Bosch-Fahrt und ergeben zusammen ihre Strecke, teilt Wattspur die Bosch-Fahrt: Jede Aufnahme wird eine Fahrt mit den Bosch-Werten ihrer Zeit, mit Name, Bike, Puls, Schräglage und Belag der Aufnahme. Die Aufnahmen kommen in den Papierkorb. Ist die Bosch-Fahrt schon da, teile ihre FIT-Datei noch einmal an Wattspur.
- **Bosch deckt nur einen Teil deiner Aufnahme ab** (ab iPhone und iPad 1.8.2 und Mac 1.11.4): Hört die Flow-App früher auf als das iPhone oder fängt sie später an, wird daraus trotzdem eine Fahrt. Vorne gelten für die Zeit der Bosch-Datei die Bosch-Werte, der Rest kommt aus deiner Aufnahme (ab 200 m). Die Bosch-Fahrt muss dafür ganz in der Zeit der Aufnahme liegen, dort dieselbe Strecke zeigen (Länge innerhalb von 10 %), zu demselben Bike gehören und merklich kürzer sein (unter 90 % der Aufnahme; sonst fragt Wattspur wie oben). Die Fahrt bekommt Name und Bike der Aufnahme, die Aufnahme kommt in den Papierkorb. Eine zweite Bosch-Datei für den Rest ersetzt ihn später. Stehen beide schon als zwei Fahrten da, importiere die FIT-Datei noch einmal.

**Ohne iCloud** wird daraus nur eine Fahrt auf dem iPhone.

## Teilen an Wattspur aus anderen Apps
Ab 0.7.0 steht **Wattspur** in der Reihe der Apps im Teilen-Menü, auch bei Apps, die eine Fahrt als Daten statt als Datei teilen. So geht es:
1. Teile in der anderen App die Fahrt als **FIT**- oder **GPX**-Datei. Du kannst auch mehrere Dateien auf einmal teilen.
2. Tippe auf **Wattspur**. Wattspur öffnet sich und importiert die Dateien. Bei mehreren Dateien kommt am Ende eine Zusammenfassung.

Öffnet sich Wattspur nicht von selbst, öffne die App. Sie holt die geteilten Dateien dann ab.

- **Puls, Trittfrequenz und Leistung** liest Wattspur auch aus GPX-Dateien anderer Tracker, wenn die Datei sie hat (Garmin, Wahoo, Strava).
- **Eine geplante Tour aus komoot** wird ab iPhone 1.7 eine geplante Tour im Tab **Touren** (siehe [Geplante Touren](10-planned-tours.md)). Bis 1.6 sagte Wattspur: „Das ist eine geplante Route, keine Fahrt.“
- **Ein Link** (zum Beispiel komoot.com/tour/…) ist keine Fahrt. Wattspur lädt keine Links, sagt dir aber, wie du in dieser App die GPX-Datei exportierst. Bei einem Link aus Google Maps erklärt es ab 1.8.1 den Weg über eine [Datei](10-planned-tours.md#eine-route-aus-google-maps).

Diese Apps sind getestet:

| App | Was du teilst | Ergebnis |
|---|---|---|
| Bosch eBike Flow | Fahrt als FIT-Datei | geht (geprüft mit 0.7.0); Wattspur öffnet sich und importiert |
| komoot | gefahrene Tour als GPX-Datei | geht (geprüft mit 0.7.0); eine geplante Tour kommt ab 1.7 unter **Touren**, ein Link gibt den Hinweis |
| Strava | Aktivität als GPX-Datei | noch nicht geprüft |
| Garmin Connect | Aktivität als GPX- oder FIT-Datei | noch nicht geprüft |
| Google Maps | nur ein Link | ab 1.8.1 ein Hinweis; die Route kommt als [GPX-Datei](10-planned-tours.md#eine-route-aus-google-maps) |

## FIT und GPX aus der Dateien-App
Ab 0.6.2 holt Wattspur auch Dateien, die schon in der Dateien-App liegen, ganz ohne Mac:
- **Dateien auswählen:** in **Fahrten** der Knopf **+** neben der Suche, oder **Mehr › iCloud & Bibliothek › Dateien importieren …**. Du kannst mehrere FIT- und GPX-Dateien auf einmal wählen, auch aus iCloud Drive und von anderen Anbietern.
- **Ordner „Import“:** Lege Dateien in der Dateien-App unter **Auf meinem iPhone › Wattspur › Import** ab. Wattspur liest sie beim nächsten Öffnen. Danach liegen sie in **Importiert**, oder in **Fehler**, wenn sich eine Datei nicht lesen lässt.

Es gelten dieselben Fragen wie oben: welches Bike, was mit einer Fahrt geschieht, die schon da ist, und eine Bosch-Datei ergänzt deine Aufnahme um Leistung, Trittfrequenz und Puls. Bei vielen Dateien zeigt Wattspur oben, wie weit es ist, und am Ende eine Zusammenfassung, zum Beispiel „12 neu, 3 ergänzt, 1 doppelt“.

## Die Bibliothek sichern
Ab 0.7.0 sichert auch das iPhone die ganze Bibliothek, im selben Format wie der Mac (**Ablage › Mediathek-Backup …**). Du findest es unter **Mehr › iCloud & Bibliothek › Sicherung**.
- **Bibliothek sichern …:** Wähle einen Ordner, zum Beispiel in iCloud Drive, unter **Auf meinem iPhone** oder auf einem USB-Stick. Wattspur legt dort einen Ordner „Wattspur Backup …“ an und meldet „Gesichert“ mit dem Ort.
- **Sicherung zurückholen …:** Wähle einen Sicherungsordner. Wattspur zeigt Datum, Version und Zahl der Fahrten und fragt nach. Schließe danach Wattspur im App-Umschalter und öffne es wieder: Dann ersetzt die Sicherung die Bibliothek. Die alte Bibliothek bleibt in einem Ordner „Library Before Restore …“. Ist **Mit iCloud synchronisieren** an, ersetzt die Sicherung auch die Fahrten in iCloud und auf dem Mac; Wattspur sagt das vorher. Der Mac zeigt nach ein paar Minuten denselben Stand. Klappt das Zurückholen nicht, bleibt deine Bibliothek, wie sie war, und Wattspur sagt dir, was du tun kannst. Während einer Aufnahme geht das Zurückholen nicht.
- **Automatisch sichern:** Ist der Schalter an, sichert Wattspur beim Öffnen, wenn die letzte Sicherung älter als eine Woche ist und gerade nichts aufgenommen wird. Die Sicherung kommt in den Ordner, den du zuletzt gewählt hast; sichere also einmal von Hand. Wattspur behält dort die drei neuesten automatischen Sicherungen und löscht nur eigene. Gibt es den Ordner nicht mehr, steht ein Hinweis unter dem Schalter.

Eine Sicherung vom iPhone lässt sich am Mac zurückholen und umgekehrt. Was in einer Sicherung steckt, steht auf der Seite [Data exchange](../../reference/data-exchange.md) (englisch).

## Höhe beim Aufnehmen
Wattspur misst die Höhe beim Aufnehmen mit dem **Barometer** des iPhones, also über den Luftdruck. Das ist viel ruhiger als die GPS-Höhe allein, deshalb liegt der Anstieg näher an dem von Bosch. Die Höhe über dem Meer kommt weiter vom GPS: Wattspur gleicht beide laufend ab. So stört auch eine Wetteränderung während der Fahrt nicht.

Beim ersten Aufnehmen fragt das iPhone einmal nach **Bewegung & Fitness**. Erlaubst du das nicht, nimmt Wattspur die GPS-Höhe wie bisher. Ändern kannst du das unter **Einstellungen › Datenschutz & Sicherheit › Bewegung & Fitness**.

## Schräglage, Beschleunigung und Belag
Ab 0.5.1 liest das iPhone beim Aufnehmen auch seine Bewegungssensoren, mit derselben Freigabe **Bewegung & Fitness** wie das Barometer. Im Tour-Detail stehen dann Kacheln für die größte Schräglage links und rechts, die stärkste Beschleunigung und Bremsung, die beste Zeit aus dem Stand und den Anteil unebenen Belags. Im Karussell gibt es die Seite **Schräglage**, bei einer Fahrt mit dem Auto **Querbeschleunigung** in g (ab iPhone 1.1). Die Karte färbt die Spur nach Schräglage; mit dem Umschalter oben auf der Karte wechselst du zu **Belag**. Wie die Werte entstehen, steht unter [Kennzahlen](05-metrics.md). Am Mac siehst du dieselben Werte im Tour-Detail.

Für Tests gibt es unter **Mehr › Test-Werkzeuge** den Schalter **Rohdaten der Bewegung mitschreiben**. Ist er an, legt jede Aufnahme zusätzlich eine Datei in der Dateien-App ab (**Auf meinem iPhone › Wattspur › Bewegung**), etwa 20 MB pro Stunde. Normalerweise bleibt er aus. Die Test-Werkzeuge gibt es nur in Builds über TestFlight.

## Unterwegs: Fahrtrichtung, Höhe und Profil
Ab iPhone 1.8 liegt unten auf der Karte ein kleines Info-Fenster: **Tempo** groß, daneben **Strecke**, **Zeit** und **Höhe**, beim Auto darunter die Querbeschleunigung, dann **Pause** und **Stopp**. Rechts darüber sitzen die runden Knöpfe. Führt Wattspur dich entlang einer geplanten Tour, sieht das Fenster etwas anders aus, siehe [Navigieren](10-planned-tours.md#navigieren).

- **Karte in Fahrtrichtung:** Der Knopf mit dem Pfeil unten rechts auf der Karte der Aufnahme wechselt zwischen **Norden oben** und **Fahrtrichtung oben**, wie in einer Navi-App. Die Richtung kommt aus der GPS-Bewegung, nicht vom Kompass, der in der Tasche falsch zeigt. Im Stand und unter etwa 7 km/h dreht sich die Karte nicht. Ab iPhone 1.8 steht dein Punkt dabei im unteren Drittel, so siehst du mehr von dem, was vor dir liegt.
- **3D-Karte** (ab iPhone 1.8): Auf den Apple-Karten (**Standard**, **Satellit** und **Hybrid**) neigt der Knopf **3D** die Karte; sie zeigt dann auch Gebäude und Gelände. **Fahrtrichtung oben** schaltet sich dabei mit ein, und dein Punkt bleibt an seinem Platz. In 3D heißt der Knopf **2D** und stellt die flache Karte wieder her; **Norden oben** ist immer flach. Zoomen kannst du wie gewohnt, in 3D aber nur bis zu einer mittleren Entfernung, damit die Karte geneigt bleibt. Auf den OpenStreetMap-Stilen gibt es kein 3D: Der Knopf fehlt und die Karte bleibt flach, auch mit **Fahrtrichtung oben**. Deine Wahl gilt wieder, sobald du eine Apple-Karte nimmst.
- **Spur nach Höhe:** Der Knopf mit dem Berg färbt die bisher gefahrene Spur von Blau (tief) bis Rot (hoch); die Skala wächst mit den Höhen, die du schon gefahren bist. Im Tour-Detail wählt der rosa Knopf oben links auf der Karte zwischen **Schräglage**, **Belag**, **Höhe**, **Steigung**, **Neue Wege** (ab 1.11.1) und **Einfarbig**, je nachdem, was die Fahrt hat. Die Legende steht klein unten links; ein Tipp klappt sie auf die Farben zusammen, ein zweiter zeigt wieder die Werte.
- **Neue Wege** (ab iPhone und iPad 1.11.1): Die Stücke, die vorher noch keine deiner Fahrten genommen hatte, sind blau, und die Legende nennt ihren Anteil. Gerechnet wird wie am Mac ([Kennzahlen](05-metrics.md#karte)), aber nur für die gezeigte Fahrt, erst wenn du die Farbe wählst.
- **Spur nach Steigung** (ab iPhone 1.7.1): Mit **Steigung** im selben Menü zeigen Spur und Höhenprofil, wie steil es ist, in den [Farben der geplanten Touren](10-planned-tours.md#steigung-und-position). Hältst du den Finger auf das Höhenprofil, steht dort auch die Steigung in Prozent.
- **Profil während der Fahrt:** Wische die Werte unter der Karte zur Seite (im Querformat die Werte in der Leiste links). Dort wächst das Profil der bisherigen Fahrt mit; oben wählst du **Höhe** oder **Tempo**. Beim [Navigieren](10-planned-tours.md#navigieren) einer Tour mit Höhen zeigt **Höhe** dahinter in Grau auch die kommende Strecke.

Wattspur merkt sich diese Einstellungen.

## Kartenstile
Ab 0.6 hat das iPhone die Kartenstile des Mac: von Apple **Standard**, **Satellit** und **Hybrid**, dazu **OpenStreetMap**, **CyclOSM** (für Radfahrer, mit Radwegen in Blau) und **OpenTopoMap** (Höhenlinien und Schattierung). Den Stil wählst du mit dem Knopf mit den Ebenen oben rechts auf der Karte einer Fahrt und der Aufnahme oder unter **Mehr › Karten › Kartenstil**. Er gilt für jede Karte, auch für die Aufnahme, und Wattspur merkt ihn sich.

Die OpenStreetMap-Stile kommen von Servern, die Freiwillige betreiben. Wattspur lädt nur die Kacheln, die du siehst, und behält sie eine Weile. So erscheinen Gegenden, die du schon gesehen hast, auch ohne Netz. In einer Gegend, die du noch nicht gesehen hast, steht die Route auf einem leeren Grund. Die **Quellenangabe** der Karte bleibt unten rechts; auf der Karte einer Fahrt öffnet ein Tipp darauf die Lizenz.

## Karte aller Fahrten
Der Tab **Karte** zeigt alle deine Fahrten auf einer Karte.
- **Linien** oder **Wärmekarte** (im Knopf mit den Ebenen, über den Kartenstilen): Die Wärmekarte färbt jede Fläche danach, wie viele Fahrten dort entlangführen, von Blau (eine Fahrt) bis Rot (20 und mehr).
- **Zeitraum** (Knopf mit dem Kalender) und **Bike** (erst ab zwei Bikes) wählen, welche Fahrten erscheinen. Oben rechts wählt der Knopf mit den Ebenen den Kartenstil.
- Unter den Knöpfen steht, wie viele Fahrten es sind und wie weit, zum Beispiel „84 Fahrten · 1.520 km“.
- **Tippe auf eine Strecke:** Eine Liste zeigt die Fahrten dort, und sie heben sich auf der Karte ab. Ein Tipp auf eine öffnet sie.

Wattspur merkt sich die Auswahl. Die Karte zeigt, wo du fährst, und damit auch, wo du wohnst. Überlege, bevor du ein Bildschirmfoto davon teilst.

## Eine Fahrt als GPX teilen
In der Detailansicht einer Fahrt oben rechts, oder in der Liste mit langem Druck auf die Fahrt: **GPX teilen**. Die Datei enthält die ganze Spur mit Zeit und Höhe, dazu das Bike. Du kannst sie per AirDrop an den Mac schicken, in die Dateien-App legen oder in komoot öffnen. Fahrten ohne GPS lassen sich nicht teilen.

## In der Halterung am Lenker (quer)
Die meisten Halterungen am Lenker halten das iPhone quer. Wattspur läuft auch quer:
- **Beim Aufnehmen** füllt die Karte den Bildschirm. Links zeigt eine Leiste das Tempo groß, darunter Strecke, Zeit, Höhe und Anstieg, unten Pause und Stopp. Ab iPhone 1.8 sitzt die Leiste unten links und ist nur so hoch wie nötig; davor stand auch der Ø darin. Beim [Navigieren](10-planned-tours.md#navigieren) ist sie so hoch wie der Bildschirm. Ab iPhone 1.6 ist das Tempo das Mittel der letzten 2 Sekunden: Es kommt weiter jede Sekunde neu, springt aber bei schlechtem GPS (etwa im Wald) weniger.
- **Uhrzeit und Akku:** Quer blendet iOS die Statusleiste aus. Ab iPhone 1.6.11 zeigt die Aufnahme darum oben rechts eine kleine Kapsel mit der Uhrzeit und dem Akku des iPhones, beim Laden mit einem grünen Blitz. Unter 20 % wird das Akku-Symbol orange. Der Knopf für den Kartenstil sitzt darunter. Ab iPhone 1.8.2 stehen links neben ihm der Pfeil, der zu deinem Standort zurückführt, und der Kompass; hochkant stehen sie darunter. Die Knöpfe halten quer Abstand zur Seite mit der Kamera. Hochkant zeigt iOS Uhrzeit und Akku selbst.
- **Die Tab-Leiste** sitzt links unten, in allen Bereichen.
- **Übersicht:** links die letzte Fahrt, rechts Woche, Monat, Jahr und alle Fahrten.
- **Fahrten:** links die Liste, rechts die gewählte Fahrt.

Soll sich der Bildschirm nicht drehen, schalte im Kontrollzentrum die Ausrichtungssperre ein.

## Fahrten finden
Über der Liste der Fahrten:
- **Suchen** nach einem Namen, zum Beispiel „Michelstadt“. Groß und klein ist egal.
- **Zeitraum:** diese Woche, dieser Monat, dieses Jahr, die letzten 30 oder 365 Tage oder alle Fahrten.
- **Länge** und **Anstieg:** je ein Regler **von** und **bis** (ab iPhone und iPad 1.7.2; vorher feste Stufen für die Strecke). Die Regler reichen bis zur längsten Fahrt und zum größten Anstieg der gewählten Sportart; ein Punkt am Ende setzt keine Grenze. Gesetzt zeigt die Pille die beiden Werte.
- **Bike:** erst ab zwei Bikes.
- **Quelle:** **Bosch-FIT** oder **GPX**. GPX zeigt auch deine Aufnahmen vom iPhone, denn Wattspur speichert sie als GPX. Das Menü erscheint erst, wenn es eine GPX-Fahrt gibt.

Darunter steht, wie viele Fahrten passen, zum Beispiel „2 von 40 Fahrten“. ✕ setzt alles zurück. Ein Tipp auf **Diese Woche**, **Dieser Monat** oder **Dieses Jahr** in der Übersicht öffnet die Fahrten dieses Zeitraums. Der Mac nutzt dieselben Regeln, beide finden also dieselben Fahrten.

## Die Aufnahme auf dem Sperrbildschirm
Während du aufnimmst, zeigt der **Sperrbildschirm** Zeit, Strecke und Tempo. Mit dem Knopf dort hältst du die Fahrt an und setzt sie fort. Auf iPhones mit **Dynamic Island** steht die Strecke neben der Kamera; halte den Finger darauf für mehr. Zum Beenden öffne Wattspur: Dort gibst du der Fahrt einen Namen und speicherst sie. Ab iPhone 1.6.4 schlägt Wattspur die Orte von Start und Ziel mit der Startzeit vor, zum Beispiel „Darmstadt – Frankfurt am Main – 14:32“, bei einer Runde „Reinheim Rundfahrt – 14:32“. Ohne Netz bleibt es bei „Fahrt am …“. Ab iPhone 1.2 zeigt der Sperrbildschirm im **Auto** dazu die Querbeschleunigung als Balken (0,5 g links bis 0,5 g rechts) und auf dem **Motorrad** die Schräglage, mit einem Pfeil für die Seite. Der Wert kommt wie Strecke und Tempo höchstens alle paar Sekunden neu.

## Widget „Diese Woche“
1. Halte den Finger auf eine freie Stelle des Home-Bildschirms.
2. Tippe auf **Bearbeiten › Widget hinzufügen** und wähle **Wattspur**.
3. Wähle die kleine oder die mittlere Größe.

Das Widget zeigt die Kilometer und Fahrten dieser Woche, mit einem Balken je Tag. Die mittlere Größe zeigt dazu deine letzte Fahrt. Die Zahlen sind dieselben wie in der Übersicht. Am Montag beginnt das Widget von selbst bei null.

Ab iPhone 1.2 kannst du die Sportart wählen: Halte den Finger auf das Widget und tippe auf **Widget bearbeiten**, dann bei **Sportart** auf **Rad** oder **Fahrzeuge**. Ohne Wahl zeigt es das Rad. Die letzte Fahrt ist dann die letzte Fahrt dieser Sportart.

## Kurzbefehle und Siri
Sag zum Beispiel:
- „Starte eine Fahrt mit Wattspur“, oder mit einem Gerät: „Starte eine Fahrt mit Nugget in Wattspur“ (ab iPhone 1.1)
- „Fahrt beenden mit Wattspur“: Wattspur öffnet **Fahrt speichern**, wie bei Stopp.
- „Wie viele Kilometer diese Woche in Wattspur“
- „Öffne meine letzte Fahrt in Wattspur“

Du findest die vier auch als Aktionen in der App **Kurzbefehle**, zum Beispiel für eine Automation, wenn sich das iPhone mit der Halterung verbindet.

## Aufnahme automatisch starten
Mit einer Automation in der App **Kurzbefehle** startet die Aufnahme von selbst, sobald sich das iPhone mit dem Auto (CarPlay) oder einem Bluetooth-Gerät verbindet, zum Beispiel der Freisprechanlage oder dem Headset am Motorradhelm. Das geht ab iOS 17.

1. Öffne **Kurzbefehle**, tippe unten auf **Automation** und dann auf **+**.
2. Wähle **CarPlay** oder **Bluetooth**, dann **Verbindet**. Bei Bluetooth wählst du dein Gerät aus.
3. Sorge dafür, dass die Automation ohne Rückfrage läuft:
   - **Ab iOS 27:** Tippe auf den Pfeil neben dem Auslöser („Wenn CarPlay verbunden wird“). **Automation** ist an, **Vor dem Ausführen bestätigen** ist aus. **Benachrichtigen** kannst du wählen, wie du magst.
   - **Bis iOS 26:** Wähle **Sofort ausführen** und tippe auf **Weiter**.
4. Füge die Aktion **Wattspur › Fahrt starten** hinzu. Tippe in der Aktion auf **Gerät** und wähle dein Auto oder Motorrad. Mit Auto-Start (siehe unten) lässt du das Feld leer, dort steht dann **Auswählen**.

Für das Ende legst du eine zweite Automation mit **Trennt** und **Fahrt beenden** an. Wattspur öffnet dann **Fahrt speichern**. Ist das iPhone gesperrt, wartet das Blatt, bis du Wattspur öffnest (ab iPhone 1.6.5).

Gut zu wissen:
- Die Aufnahme beginnt schon beim Verbinden, oft beim Motorstart. Die Zeit im Stand zählt nicht zur Fahrzeit.
- Ist das iPhone gesperrt, fragt iOS beim Start manchmal erst nach dem Entsperren. Kurzbefehle kann dann „Zeitlimit für Kurzbefehl überschritten“ melden, auch wenn die Aufnahme läuft.
- Läuft schon eine Aufnahme, startet keine zweite.
- Wattspur nimmt das Gerät aus der Aktion. Ohne Gerät nimmt es das der letzten Aufnahme, mit Auto-Start ein Auto oder Motorrad (siehe unten).

### Auto-Start: warten, bis du losfährst (ab iPhone 1.6)
Schalte unter **Mehr › Aufnahme** den **Auto-Start** ein. Lass in der Automation dann bei **Fahrt starten** das Feld **Gerät** leer. So geht es weiter:

- Beim Verbinden öffnet sich die Aufnahme als **Bereit**. Die Fahrt beginnt erst, wenn du losfährst, ab 10 km/h. Die Zeit zählt ab dann.
- Welches Gerät es ist, legst du unter **Startet mit** fest: CarPlay oder ein Bluetooth-Gerät, je Auto oder Motorrad. Für ein Bluetooth-Gerät verbinde das iPhone zuerst damit, dann erscheint sein Name. CarPlay gibt es nur bei Auto und Motorrad. Passt keine Verbindung, nimmt Wattspur das zuletzt genutzte Auto oder Motorrad, nie ein Rad (ab iPhone 1.6.5). Ein Rad startet nur mit seinem eigenen Bluetooth-Gerät. Das gilt auch, wenn du bei eingeschaltetem Auto-Start „Starte eine Fahrt mit Wattspur“ sagst: Nenne für eine Radtour das Rad.
- **Abbrechen** beendet „Bereit“ ohne Frage, auch auf dem Sperrbildschirm. Fährst du nicht los, endet „Bereit“ nach der Zeit für den Stillstand.
- Unter **Ende** wählst du, wann die Fahrt von selbst endet: **Bei Trennung** (mit der zweiten Automation **Trennt › Fahrt beenden**) und **Nach Stillstand** nach 5, 10 oder 20 Minuten (Standard 10).
- Eine Fahrt, die von selbst endet, sichert Wattspur ohne Frage: mit dem Gerät und den Orten von Start und Ziel als Namen, zum Beispiel „Darmstadt – Frankfurt am Main – 14:32“ (die Startzeit ab iPhone 1.6.4). Das geht auch bei gesperrtem iPhone (ab 1.6.5). Eine Mitteilung sagt Bescheid; ein Tipp darauf öffnet die Fahrt. Fahrten unter 500 m behält Wattspur nicht.

## CarPlay (ab iPhone 1.6.4)
Ist das iPhone mit dem Auto verbunden, steht Wattspur in CarPlay. Es ist dieselbe Aufnahme wie am iPhone: Was du an einer Stelle startest oder beendest, gilt auch an der anderen.

- **Ohne Aufnahme** steht dort das Fahrzeug. **Fahrt starten** nimmt es. **Fahrzeug wechseln** zeigt deine Autos und Motorräder, danach Auto und Motorrad ohne eigenes Gerät.
- **Während der Fahrt** stehen Tempo, Zeit und Strecke, im Auto die Querbeschleunigung und auf dem Motorrad die Schräglage. Die Werte kommen höchstens alle 5 Sekunden neu, damit sie beim Fahren nicht ablenken.
- **Pause** hält die Fahrt an, **Weiter** setzt sie fort.
- **Ende** fragt noch einmal nach. **Sichern** sichert die Fahrt ohne das Blatt „Fahrt sichern“, mit Orten und Startzeit als Namen. Das gilt auch für Fahrten unter 500 m.
- **Bereit** vom Auto-Start lässt sich dort mit **Abbrechen** beenden.
- **Die Kachel im Dashboard:** Während einer Aufnahme zeigt das CarPlay-Dashboard eine Kachel „Wattspur“ mit dem Symbol des Fahrzeugs, der Fahrzeit, der Strecke und dem Tempo (ab iPhone 1.6.10; davor nur Symbol und Strecke). Bei einer Pause steht dort **Pausiert**, beim Auto-Start **Bereit**. Dieselbe Kachel zeigt die Apple Watch, wenn die Live-Aktivität dort erscheint. Sie zeigt nur Werte, ein Tipp darauf öffnet nichts: So macht Apple Live-Aktivitäten in CarPlay. Wattspur öffnest du mit seinem Symbol in der Leiste links. Schneller geht es mit dem Widget **Diese Woche**: Füge es am iPhone unter **Einstellungen › Allgemein › CarPlay** bei deinem Auto unter den Widgets hinzu. Es steht dann links vom Dashboard, und ein Tipp darauf öffnet Wattspur in CarPlay. Langes Drücken zeigt Apples Menü **Für diese Fahrt löschen**. Es blendet die Kachel nur bis zum Ende der Autofahrt aus, die Aufnahme läuft weiter.
- **Nach einem Abbruch** (ab iPhone 1.6.9): Beendet iOS Wattspur während der Fahrt, zum Beispiel weil der Speicher knapp wird, läuft die Aufnahme beim nächsten Start von selbst weiter. War sie länger als 15 Minuten unterbrochen, fragt das iPhone, ob du sie fortsetzen willst, und CarPlay bietet nur **Aufnahme fortsetzen**.
- Eine Karte oder die Fahrtenliste gibt es in CarPlay nicht. Die Fahrt siehst du danach am iPhone.

## Geplante Touren (ab iPhone 1.7)
Eine Tour, die du in komoot oder einem anderen Planer geplant hast, liegt im Tab **Touren**, am iPad unter **Geplante Touren** in der Seitenleiste. Wie sie dorthin kommt und was du damit machen kannst, steht im Kapitel [Geplante Touren](10-planned-tours.md).


## Womit du fährst: Rad, Motorrad, Auto
Ab iPhone 1.1 wählst du das Gerät beim Start. Ein Tipp auf **Fahrt starten** nimmt das Gerät der letzten Aufnahme. Darunter steht klein „mit Nugget ▾“: Ein Tipp darauf öffnet **Womit fährst du?** mit deinen Bikes, Fahrzeugen und Schuhen. Darunter steht **Fahrzeugart** mit **Fahrrad**, **Auto** und **Motorrad** ohne eigenes Gerät, zum Beispiel für ein geliehenes Rad oder einen Mietwagen (Fahrrad ab iPhone 1.1.1). Ein Tipp auf eine Zeile startet die Fahrt damit. Beim Sichern ist das Gerät schon gewählt, du kannst es dort noch ändern. Die Live-Aktivität zeigt sein Symbol.

Das Gerät bestimmt auch, welche Punkte Wattspur weglässt, weil sie eine unmögliche Geschwindigkeit ergeben würden (GPS-Sprünge): Beim Rad liegt die Grenze bei 100 km/h, beim Motorrad und Auto bei 300 km/h. Im Auto zeigt die Aufnahme unter dem Tempo die Querbeschleunigung als Balken von 0,5 g links bis 0,5 g rechts. Ab iPhone 1.1.1 ist das beim Auto das Mittel jeder Sekunde, nicht mehr die stärkste Spitze: Bei hohem Tempo schwingt die Halterung, und die Spitze zeigte zwei- bis dreimal so viel wie aus dem GPS-Kurs.

Fahrten mit Motorrad und Auto, auch ohne Gerät, zählen nicht zu den Summen deiner Fahrräder (siehe [Profil und Bikes](07-profile-and-bikes.md)). Eine Fahrt mit **Fahrrad** ohne Gerät zählt in die Rad-Summen, aber zu keinem deiner Bikes. Siri und die Aktion **Fahrt starten** in Kurzbefehle bieten dieselben drei Arten an. Die frühere Einstellung **Mehr › Aufnahme › Fahrzeug** gibt es nicht mehr; was dort stand, gilt bis zur ersten Wahl weiter.

## Rad und Fahrzeuge getrennt ansehen
Ab iPhone 1.2: Hast du neben Bikes auch ein Auto oder Motorrad, oder Fahrten damit, steht in **Übersicht**, **Fahrten** und **Karte** eine Kapsel **Rad ▾**. Ein Tipp darauf wählt **Rad** oder **Fahrzeuge**; die Wahl gilt für alle drei Tabs und bleibt beim nächsten Start. Kacheln, letzte Fahrt, Liste und Karte zeigen dann nur diese Sportart, und der Filter nach Gerät bietet nur ihre Geräte (**Alle Bikes** oder **Alle Fahrzeuge**). Auf der Karte steht nur das Symbol. Jedes iPhone merkt sich seine Wahl selbst; am Mac gibt es dafür den Umschalter oben in der Seitenleiste (siehe [Ansichten](04-views.md)).

## Highlights am iPhone
Ab Version 1.5: In der **Übersicht** steht die Kachel **Highlights**. Sie zeigt dein nächstes Ziel, ohne Ziel deine Rekorde. Ein Tipp öffnet drei Teile: **Jahr** mit Kacheln, dem Kalender deiner Fahrtage, den Kilometern je Monat und den Rekorden des Jahres; **Rekorde**; **Ziele**. Mit **+** legst du ein Ziel an, der Stift ändert es. Die Zahlen sind dieselben wie am Mac und am iPad. Das Teilen-Symbol oben rechts gibt den gewählten Teil als PDF aus.

## Zusammengefügte Fahrt trennen
Ab Version 1.5 geht das auch am iPhone und iPad: In der Fahrt oder in der Liste mit langem Druck **In Originalfahrten trennen**. Nach einer Rückfrage stehen die Originalfahrten wieder einzeln in der Liste.

## Auf dem iPad
Ab Version 1.3 läuft Wattspur auch auf dem iPad. Im Vollbild oder in einem breiten Fenster steht links eine Seitenleiste wie am Mac: oben der Umschalter **Rad · Fahrzeuge**, darunter **Übersicht**, **Fahrten** und **Karte**, darunter Papierkorb, dann **Profil** und **Einstellungen**. Einstellungen öffnet rechts die Liste mit Ansicht, Karten, iCloud & Bibliothek, Hilfe und Info. Unter **Ansicht** wählst du, wie die Diagramme einer Fahrt stehen: **Gestapelt** zum Wischen wie am iPhone oder **Untereinander** wie am Mac. Der Knopf oben in der Seitenleiste klappt sie auf die Symbole zusammen, wie am Mac, und wieder auf. Unter **Fahrten** stehen Liste und Fahrt nebeneinander, Die Karte bleibt oben stehen; darunter scrollen die Diagramme und die Werte. Legst du den Finger auf ein Diagramm, zeigt die Karte die Stelle. In einem schmalen Fenster (Split View) sieht Wattspur aus wie auf dem iPhone. Fahrten aufnehmen kann das iPad noch nicht: Nimm sie mit dem iPhone auf, über iCloud kommen sie aufs iPad.

### Auswertung, Highlights und Vergleich am iPad
Ab Version 1.4 kann das iPad, was der Mac kann. In der Seitenleiste stehen nach der Karte **Auswertung** und **Highlights**. Die Auswertung zeigt einen Zeitraum mit den Summen, dem Vergleich zum Zeitraum davor, den Durchschnitten, den Balken und den Trends. Die Highlights zeigen dein Jahr, deine Rekorde und deine Ziele; Ziele legst du mit **Ziel hinzufügen …** an und änderst sie mit dem Stift, über iCloud auch am Mac. Beides gilt für die Sportart oben in der Seitenleiste.

Unter **Fahrten** tippst du neben dem Monat über der Liste auf **Auswählen** und dann auf zwei bis vier Fahrten: Rechts erscheint der Vergleich mit Karte, Diagramm und Tabelle. **Zusammenfügen …** macht aus den gewählten Fahrten eine; die Originale bleiben darin, am Mac kannst du sie wieder trennen. FIT- und GPX-Dateien ziehst du aus der Dateien-App (Split View) auf die Liste. Der Teilen-Knopf einer Fahrt bietet **GPX teilen** und **PDF teilen**; das PDF ist eine Seite mit Karte, Kennzahlen, Tempo und Höhe.

Ab Version 1.7 steht nach **Fahrten** der Eintrag **Geplante Touren**: links die Touren, rechts die gewählte Tour mit Karte, Höhenprofil und Werten, wie am iPhone (siehe [Geplante Touren](10-planned-tours.md)). Navigiert wird am iPhone (ab 1.8).

Ab Version 1.5 zeigt der Vergleich mit dem Schalter **Abweichung vom Schnitt** über der Tabelle unter jedem Wert, wie weit er von deinem Durchschnitt abweicht, wie am Mac. Das Teilen-Symbol neben **Zusammenfügen …** gibt den Vergleich als PDF aus (Karte, dann Tabelle). **Abbrechen** neben dem Monat über der Liste beendet das Auswählen.

---
Weiter: [Fragen](06-faq.md) · [Inhalt](README.md)
