# Fragen und Fehlerbehebung

### macOS sagt, Wattspur könne nicht geöffnet oder überprüft werden
Wattspur 1.8.3 und neuer sind von Apple notarisiert und sollten das nicht zeigen. Ältere Versionen sind nicht notarisiert, das ist bei einer kostenlosen App normal. Erlaube sie einmal unter **Systemeinstellungen › Datenschutz & Sicherheit › Dennoch öffnen**, Schritt für Schritt unter [Wattspur installieren](01-installation.md#das-erste-öffnen-versionen-bis-182).

### Eine Fahrt vom iPhone taucht nicht auf
- Ist Wattspur geöffnet? Der Ordner wird nur beobachtet, solange die App läuft. Sonst kommt die Fahrt beim nächsten Start.
- Hast du die **FIT**-Datei (oder eine GPX) in **iCloud Drive › Wattspur Import** gesichert?
- Ist der Upload am iPhone fertig? Ein Wolkensymbol neben der Datei im Finder heißt: Sie ist noch nicht auf dem Mac. Wattspur fordert sie an und importiert sie beim nächsten Durchlauf, spätestens nach fünf Minuten.
- Prüfe **Einstellungen › Import**: Ist die Überwachung eingeschaltet und der richtige Ordner gewählt?

### Der Import ist fehlgeschlagen
Öffne das Import-Fenster (⌥⌘L) und wähle **Zu prüfen**. Jeder Eintrag sagt, was schiefging. Eine Datei aus dem überwachten Ordner liegt in dessen Unterordner **Fehlerhaft**.
- *Die Datei konnte nicht gelesen werden:* Die Datei ist beschädigt oder unvollständig, oft weil ein Download oder Kopiervorgang abgebrochen ist. Exportiere die Fahrt noch einmal aus der Flow-App.
- *Endung „fit 2“ – vermutlich eine Finder-Kopie:* Der Finder hat eine Zahl an den Namen gehängt. Benenne die Datei so um, dass sie auf `.fit` endet, und füge sie erneut hinzu.
- *Dateityp wird nicht unterstützt:* Nur FIT- und GPX-Dateien werden importiert, zum Beispiel keine TCX. Exportiere die Fahrt stattdessen als FIT oder GPX.
- *GPX: keine Zeiten, nur Route oder Wegpunkte, abgeschnitten:* Die Meldung im Import-Protokoll sagt, was es ist. Ein Routenplan von komoot hat keine Zeiten und keine Aufzeichnung; exportiere stattdessen die **gefahrene Tour**. Siehe [GPX-Dateien importieren](08-importing-gpx.md#was-wattspur-liest).

Scheitert eine Datei immer wieder, erstelle eine Diagnose (**Hilfe › Diagnose erstellen …**, Datei beilegen) und schicke sie dem Entwickler.

### Die Werte weichen von der Flow-App ab
Fahrzeit, Strecke, Geschwindigkeiten, Leistung, Trittfrequenz und Anstieg stammen direkt aus der Datei, die Bosch geschrieben hat, und sollten genau übereinstimmen. Wenn nicht, schicke bitte eine Diagnose.
Kalorien und CO₂ sind Schätzungen, siehe [Kennzahlen](05-metrics.md). Dort sind kleine Abweichungen möglich.

### Warum steht bei einer GPX-Fahrt „≈ Summen geschätzt“?
Eine GPX-Datei hat keine Summen. Wattspur berechnet Fahrzeit, Strecke, Geschwindigkeit und Anstieg aus dem Track, deshalb können sie von den Werten einer Bosch-Fahrt abweichen. Importiere dieselbe Fahrt als Bosch-FIT und wähle **Aktualisieren**, um die Bosch-Werte zu bekommen, siehe [GPX-Dateien importieren](08-importing-gpx.md#dieselbe-fahrt-als-fit-und-als-gpx).

### Warum sind Kalorien oder Leistung bei einer GPX-Fahrt ein Strich?
Die Datei hat keine Leistung. Ohne sie gibt es keine Arbeit und keine Kalorien. Wattspur zeigt einen Strich statt 0 und zählt die Fahrt nicht in Summen, die Leistung brauchen. Die **CO₂-Einsparung** kommt aus der Strecke und ist immer da.

### Ich habe eine GPX-Datei importiert, und eine Bosch-Fahrt erschien doppelt oder gar nicht
Wattspur vergleicht Start (±60 s, oder die Zeiten überschneiden sich zu mindestens 80 %), Strecke (±10 %) und Route, nur auf demselben Bike. Liegt dieselbe Fahrt auf zwei Bikes, zählt sie als zwei Fahrten; weise das richtige Bike mit **Rechtsklick › Fahrzeug zuweisen** zu. Eine GPX für eine Bosch-Fahrt wird angehängt, es entsteht also keine zweite Fahrt; achte auf das Symbol **+GPX**.

### Datum oder Uhrzeit einer Fahrt stimmen nicht
Wattspur zeigt die Startzeit in der Zeitzone des Startorts. Die Zeitzone wird einmal über Apple Karten nachgeschlagen. Ohne Internet gilt die Zeitzone deines Macs, bis die Abfrage klappt.

### Warum fehlt die Route auf den ersten und letzten paar hundert Metern?
Nur bei der **Beispielfahrt**: Start und Ziel sind entfernt, damit niemand den Ort findet, an dem die echte Fahrt begann. Deine eigenen Fahrten werden vollständig gezeigt.

### Warum hört die Route auf und beginnt woanders neu?
Liegen zwei Positionen nacheinander mehr als 2 km auseinander, ist dazwischen niemand gefahren: Du bist zum Beispiel mit dem Rad Zug gefahren, und die Aufnahme war pausiert oder hatte kein GPS. Wattspur zieht über so eine Lücke keine Linie, auf allen Karten, im PDF und in einer exportierten GPX-Datei (ein neuer Abschnitt). Die Lücke zählt nicht zur Strecke und nicht zur Fahrzeit. Läuft am iPhone die Aufnahme im Zug weiter, geht sie nach dem Aussteigen in einem neuen Abschnitt weiter. Fahrten von vor Mac 1.8.15 und iPhone 0.7.1 erscheinen nach dem Update ebenso.

### Warum ist diese Fahrt (nicht) ähnlich?
Wattspur vergleicht die Routen: Eine Fahrt ist ähnlich, wenn mindestens so viel ihrer Strecke wie am Regler eingestellt (Standard 90 %) höchstens 50 m neben der anderen Strecke liegt, in beide Richtungen geprüft. Fehlt eine erwartete Fahrt, probiere Folgendes:
- **Regler senken**, etwa auf 85 %: Ein Umweg oder ein ungenauer GPS-Track kostet schnell ein paar Prozent.
- **Beide Richtungen** einschalten, wenn die Fahrt andersherum gefahren wurde (Rückweg).
- Prüfen, ob die Fahrt **an einem anderen Ort beginnt oder endet** (mehr als 200 m daneben): Dann ist sie eine Teilstrecke und zählt nicht als gleiche Strecke.
- Bike-, Quellen- und Zeitraumfilter und die Suche in der Liste blenden Treffer aus; der Chip nennt es („12 von 15“).
- Eine Fahrt ohne GPS hat keine Route, ebenso eine, deren Route Wattspur noch vorbereitet (das geschieht kurz nach dem Start im Hintergrund).
- Die Beispielfahrt, Fahrten im Papierkorb und die Teile einer zusammengefügten Fahrt zählen nicht.

Zeigt die Liste eine Fahrt, die du nicht erwartest, hilft der umgekehrte Weg: Regler erhöhen, bis sie verschwindet.

### Eine gespeicherte Strecke hat zu viele oder zu wenige Fahrten
Eine Strecke behält die Ähnlichkeit und die Richtung, die du eingestellt hast. Öffne sie im Filter-Menü (**Gespeicherte Strecken**) und bewege den Regler **Ähnlichkeit** oder schalte **Beide Richtungen** um; die Strecke behält, was du einstellst (⌘Z macht es rückgängig). Warum eine Fahrt fehlt, steht oben unter „Warum ist diese Fahrt (nicht) ähnlich?“. **⋯ › Strecke auflösen** entfernt die Strecke; die Fahrten bleiben.

### Warum schlägt Wattspur eine Strecke vor?
Weil mindestens drei Fahrten dieselbe Strecke in derselben Richtung genommen haben und in keiner gespeicherten Strecke liegen. Gespeichert wird nichts, bis du **Als Strecke speichern …** klickst. **Nicht jetzt** blendet den Vorschlag für diese Fahrten aus; er kommt erst wieder, wenn eine neue Fahrt für die Strecke stünde. Der Vorschlag nutzt die Ähnlichkeit aus **Einstellungen › Allgemein › Ähnliche Fahrten**.

### Wo liegen meine Fahrten? Wird etwas hochgeladen?
Alles bleibt auf deinem Mac, in `~/Library/Containers/io.github.hops-1.wattspur`. Wattspur hat kein Konto und sendet keine Daten über dich oder deine Fahrten. Ins Internet geht die App nur für Kartenkacheln, das Nachschlagen der Zeitzone über Apple Karten und die tägliche Frage bei GitHub, ob es eine neue Version gibt (siehe unten). Schaltest du **Mit iCloud synchronisieren** ein, liegen die Fahrten zusätzlich in der privaten Datenbank deines eigenen iCloud-Kontos. Nur du hast darauf Zugriff, auch der Entwickler von Wattspur nicht.

### Am iPhone fehlen Fahrten vom Mac
- Ist am Mac **Einstellungen › iCloud › Mit iCloud synchronisieren** an, und hast du Wattspur danach einmal neu gestartet?
- Sind Mac und iPhone mit demselben Apple Account bei iCloud angemeldet?
- Was steht unter **Zuletzt synchronisiert**, am Mac in den Einstellungen und am iPhone unter **Mehr**? Ein Hinweis dort sagt, was fehlt.
- Das erste Hochladen einer großen Mediathek dauert ein paar Minuten. Mehr in [iPhone und iCloud](09-iphone-and-icloud.md).

### In CarPlay öffnet ein Tipp auf die Kachel „Wattspur“ nichts
Die Kachel im CarPlay-Dashboard ist die Live-Aktivität der Aufnahme. Apple zeigt dort nur Werte, ein Tipp darauf öffnet nichts. Die Tafel von Wattspur öffnest du mit dem Wattspur-Symbol in der Leiste links. Schneller geht es mit dem Widget **Diese Woche**: Füge es am iPhone unter **Einstellungen › Allgemein › CarPlay** bei deinem Auto unter den Widgets hinzu. Es steht dann links vom Dashboard, und ein Tipp darauf öffnet Wattspur in CarPlay. Langes Drücken zeigt Apples Menü **Für diese Fahrt löschen**: Es blendet nur die Kachel bis zum Ende der Autofahrt aus, die Aufnahme läuft weiter. Siehe [CarPlay](09-iphone-and-icloud.md#carplay-ab-iphone-164).

### Woher weiß ich, dass es eine neue Version gibt?
Wattspur fragt einmal am Tag bei GitHub nach, ob eine neuere Version erschienen ist. Wenn ja, steht oben im Fenster ein Hinweis; **Auf GitHub ansehen** öffnet die Release-Seite, dort lädst du das DMG und ersetzt die App im Ordner „Programme“. **Später** blendet diese Version aus, bis eine neuere erscheint. **Wattspur › Nach Updates suchen …** fragt sofort nach. Gelesen wird nur die öffentliche Liste der Releases, über dich wird nichts gesendet. Abschalten: **Einstellungen › Allgemein › Nach neuen Versionen suchen**. Wattspur installiert Updates nicht selbst.

### Wie stelle ich die Sprache um?
Wattspur folgt der Sprache von macOS. Nur für Wattspur: **Systemeinstellungen › Allgemein › Sprache & Region › Apps**, Wattspur hinzufügen und Deutsch oder Englisch wählen.

### Eine Fahrt liegt auf dem falschen Bike
Bosch-Exporte enthalten keine Bike-Kennung, neue Fahrten gehen deshalb an das **aktive Bike** (der Stern im Profil). Eine Fahrt verschiebst du mit **Rechtsklick › Fahrzeug zuweisen** oder über das Bike neben dem Titel im Tour-Detail; ⌘Z nimmt es zurück. Siehe [Profil und Bikes](07-profile-and-bikes.md).

### Wie sichere ich meine Fahrten oder ziehe auf einen neuen Mac um?
**Ablage › Mediathek-Backup …** öffnet ein Fenster. **Sichern …** fragt nach einem Ort und legt dort einen Ordner („Wattspur Backup 2026-10-26 1230“) mit deinen Fahrten, geplanten Touren, Bikes, Zielen und Notizen an, auch während Wattspur läuft. Bewahre ihn auf einer anderen Platte oder in iCloud Drive auf. Deine Einstellungen und der überwachte Ordner gehören nicht dazu.

**Wiederherstellen …** fragt nach einem solchen Ordner und sagt dir, welches Backup es ist. Danach beende Wattspur und öffne es wieder: Wattspur ersetzt die Mediathek durch das Backup und sagt „Backup vom … erfolgreich wiederhergestellt“. Die ersetzte Mediathek bleibt in einem Ordner „Library Before Restore …“ daneben erhalten, es geht also nichts verloren. Auf einem neuen Mac installierst du Wattspur, öffnest es einmal und stellst dort den Ordner wieder her. Ein Backup einer neueren Version von Wattspur kann eine ältere nicht wiederherstellen; aktualisiere vorher. Ein Backup nimmt auch Autos, Motorräder und die Art einer Fahrt ohne Gerät mit. Ein Backup von vor Mac 1.9 und iPhone 1.1 lässt sich weiter wiederherstellen: Seine Fahrten gelten als Rad, Fahrten mit einem Motorrad bleiben Motorradfahrten. Ist **Mit iCloud synchronisieren** an, geht das auch: Wattspur sagt vorher, dass die Fahrten in iCloud und auf allen Geräten durch das Backup ersetzt werden. Nach dem Start bringt iCloud dein iPhone in ein paar Minuten auf denselben Stand.

### Kann ich meine Fahrten mit anderen Programmen lesen?
Eine einzelne Fahrt: **Als GPX exportieren …** im Tour-Detail schreibt eine GPX-Datei mit Route, Höhe, Zeit, Leistung und Trittfrequenz, die komoot, Strava, Garmin und die meisten Kartenprogramme lesen. Eine Fahrt mit dem Auto oder Motorrad steht darin als `driving`, nicht als Radfahrt (ab Mac 1.9 und iPhone 1.1). Alle Fahrten auf einmal: Ein Backup (siehe oben) enthält eine SQLite-Datenbank und die Originaldateien deiner Fahrten. Wie man sie liest, mit Beispielen in SQL und einem kleinen Python-Skript, steht auf der Seite [Data exchange](../../reference/data-exchange.md) (englisch). Die Datenbank ist Wattspurs interner Speicher und kann sich mit jeder Version ändern; ein festes Austauschformat für alle Fahrten ist geplant.

### Warum ist die Kurvigkeit so hoch, oder fehlt?
Jede Biegung zählt, auch das Abbiegen an Kreuzungen und ein Weg, der sich schlängelt; gewöhnliche Fahrten kommen deshalb auf 200 je Kilometer und mehr, und die Grenzen für „kurvig“ (190) und „sehr kurvig“ (270) sind darauf eingestellt. Fahrten unter 10 km zeigen keine Kurvigkeit, weil wenige Kreuzungen dort zu viel Gewicht haben. Siehe [Kurvigkeit](05-metrics.md#kurvigkeit).

### Wie bekomme ich die kurvigen Straßen auf die Karte?
Lade die KMZ-Datei „c_300“ deines Bundeslands von roadcurvature.com herunter und importiere sie mit **Ablage › Kurvige Straßen importieren …**, dann schalte unter **Karte anpassen** die **Ebenen** ein. Siehe [Kurvige Straßen](04-views.md#kurvige-straßen).

### Wattspur zeigt „Die Mediathek ließ sich nicht öffnen“
Die Datei der Mediathek ist beschädigt, oder ein Update oder eine Wiederherstellung ging schief. Gelöscht ist nichts. Du hast drei Wege: **Backups zeigen** (am Mac auch **Backup wiederherstellen …**, es ersetzt die Mediathek beim nächsten Start), **Diagnose erstellen** (ein Bericht ohne Fahrten, den du mir schicken kannst) oder **Mit leerer Mediathek starten**. Dann wandert die alte Mediathek in einen Ordner „Damaged Library …“ daneben; mit iCloud kommen deine Fahrten danach wieder.

### Wie fange ich von vorn an?
Mach vorher ein Backup, falls du deine Fahrten vielleicht zurückhaben willst (siehe oben). Wattspur beenden und den Ordner `~/Library/Containers/io.github.hops-1.wattspur` löschen. Beim nächsten Start ist Wattspur leer, und der Einrichtungsassistent erscheint wieder. Deine Dateien im Import-Ordner bleiben. Verschiebe sie aus **Importiert** zurück in den Import-Ordner, wenn du sie neu importieren willst.
