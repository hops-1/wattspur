# FAQ and troubleshooting

### macOS says Wattspur cannot be opened or could not be verified
Wattspur 1.8.3 and newer are notarized by Apple and should not show this. Older versions are not notarized, which is expected for a free app. Allow it once in **System Settings › Privacy & Security › Open Anyway**, step by step in [Install Wattspur](01-installation.md#open-it-the-first-time-versions-up-to-182).

### A ride from my iPhone does not show up
- Is Wattspur open? The folder is watched only while the app runs; otherwise the ride is imported at the next start.
- Did you save the **FIT** file (or a GPX) into **iCloud Drive › Wattspur Import**?
- Has iCloud finished uploading on the iPhone? In the Finder, a cloud symbol next to the file means it is not on the Mac yet. Wattspur requests the download and imports the file on the next pass, at the latest after five minutes.
- Check **Settings › Import**: is watching switched on, and is the right folder chosen?

### The import failed
Open the import window (⌥⌘L) and choose **Needs attention**. Every entry says what went wrong. A file from the watched folder is in its **Failed** subfolder.
- *The file could not be read:* the file is damaged or incomplete, often because a download or copy was interrupted. Export the ride again from the Flow app.
- *Extension “fit 2” – probably a Finder copy:* the Finder added a number to the name. Rename the file so it ends in `.fit` and add it again.
- *File type not supported:* only FIT and GPX files are imported, for example not TCX. Export the ride as FIT or GPX instead.
- *GPX: no times, only a route or waypoints, cut off:* the message in the import log says which. A route plan from komoot has no times and no recording; export the **recorded ride** instead. See [Importing GPX files](08-importing-gpx.md#what-wattspur-reads).

If a file keeps failing, create a diagnostics file (**Help › Create Diagnostics…**, include the file) and send it to the developer.

### The values differ from the Flow app
Ride time, distance, speeds, power, cadence and ascent come straight from the file Bosch wrote and should match exactly. If they do not, please send a diagnostics file.
Calories and CO₂ are estimates, see [Metrics](05-metrics.md). Small differences are possible there.

### Why does a GPX ride say “≈ Totals estimated”?
A GPX file has no totals. Wattspur calculates ride time, distance, speed and ascent from the track, so they can differ from the values of a Bosch ride. Import the same ride as a Bosch FIT and **Update** it to get the Bosch values, see [Importing GPX files](08-importing-gpx.md#the-same-ride-as-fit-and-as-gpx).

### Why are calories or power a dash for a GPX ride?
The file has no power. Without it there is no work and no calories. Wattspur shows a dash instead of 0, and does not count the ride in sums that need power. **CO₂ saved** comes from the distance and is always there.

### I imported a GPX file and a Bosch ride appeared twice, or not at all
Wattspur compares start (±60 s, or times that overlap by at least 80 %), distance (±10 %) and route, only on the same bike. If the same ride is on two bikes it counts as two rides; assign the right bike with **Right-click › Assign Vehicle**. A GPX for a Bosch ride is attached, so no second ride appears; look for the **+GPX** symbol.

### The date or time of a ride is wrong
Wattspur shows the start time in the time zone of the start location. It looks the time zone up once with Apple Maps; without internet it uses the time zone of your Mac until it can look it up.

### Why is there no route for the first and last few hundred metres?
Only for the **sample ride**: its start and finish are removed so that nobody can find the place where the original ride began. Your own rides are shown completely.

### Why does the route stop and start again somewhere else?
Where two positions in a row are more than 2 km apart, nobody rode between them: you took the train with the bike, say, and the recording paused or had no GPS. Wattspur draws no line across such a gap, on every map, in the PDF and in an exported GPX (a new segment). The gap adds nothing to the distance or the ride time. On the iPhone a recording that runs on in the train goes on in a new stretch once you are off it. Rides from before Mac 1.8.15 and iPhone 0.7.1 are drawn this way after the update, too.

### Why is this ride (not) similar?
Wattspur compares the routes: a ride is similar if at least as much of its route as the slider says (default 90 %) lies within 50 m of the other route, checked both ways. If a ride you expect is missing, try this:
- **Lower the slider**, for example to 85 %: a detour or an inaccurate GPS track quickly costs a few per cent.
- Switch on **Both directions** if the ride went the other way round (the way back).
- Check whether the ride **starts or ends elsewhere** (more than 200 m off): then it is a part of the route and does not count as the same route.
- The bike, source and period filters and the search of the list hide results; the chip says so (“12 of 15”).
- A ride without GPS has no route, and neither does one whose route Wattspur is still preparing (that happens in the background shortly after launch).
- The sample ride, rides in the trash and the parts of a merged ride do not count.

If the list shows a ride you do not expect, go the other way: raise the slider until it disappears.

### A saved route has too many or too few rides
A route keeps the similarity and the direction you set. Open it from the filter menu (**Saved Routes**) and move the **Similarity** slider or switch **Both directions**; the route keeps what you set (⌘Z undoes it). For the reasons a ride is missing, see “Why is this ride (not) similar?” above. **⋯ › Dissolve Route** removes the route; the rides stay.

### Why does Wattspur suggest a route?
Because at least three rides took the same route in the same direction and are in no saved route yet. Nothing is saved until you click **Save as Route…**. **Not Now** hides the suggestion for these rides; it returns only when a new ride would stand for the route. The suggestion uses the similarity from **Settings › General › Similar rides**.

### Where are my rides stored? Is anything uploaded?
Everything stays on your Mac, in `~/Library/Containers/io.github.hops-1.wattspur`. Wattspur has no account and sends no data about you or your rides. It only goes online to load map tiles, to look up time zones with Apple Maps, and to ask GitHub once a day whether a new version is out (see below). If you turn on **Sync with iCloud**, the rides are also in the private database of your own iCloud account. Only you have access to it, not even the developer of Wattspur.

### Rides from the Mac are missing on the iPhone
- Is **Settings › iCloud › Sync with iCloud** on on the Mac, and did you open Wattspur again after turning it on?
- Are the Mac and the iPhone signed in to iCloud with the same Apple Account?
- What does **Last synced** say, on the Mac in Settings and on the iPhone under **More**? A hint there tells you what is missing.
- The first upload of a large library takes a few minutes. More in [iPhone and iCloud](09-iphone-and-icloud.md).

### In CarPlay, tapping the Wattspur tile does nothing
The tile on the CarPlay Dashboard is the Live Activity of the recording. Apple only shows values there; tapping it opens nothing. Open Wattspur's panel with the Wattspur icon in the bar on the left. The widget **This Week** is quicker: add it on the iPhone under **Settings › General › CarPlay**, in your car's widgets. It then sits left of the Dashboard, and a tap on it opens Wattspur in CarPlay. A long press shows Apple's menu to remove the tile for this drive: it only hides the tile until the end of the drive; the recording goes on. See [CarPlay](09-iphone-and-icloud.md#carplay-iphone-164-and-later).

### How do I find out about a new version?
Wattspur asks GitHub once a day whether a newer version has been released. If so, a banner at the top of the window says so; **View on GitHub** opens the release page, where you download the DMG and replace the app in Applications. **Later** hides that version until a newer one comes out. **Wattspur › Check for Updates…** asks right away. Only the public release list is read, nothing about you is sent. To switch it off: **Settings › General › Check for new versions**. Wattspur does not install updates by itself.

### How do I switch the language?
Wattspur follows the language of macOS. For Wattspur only: **System Settings › General › Language & Region › Applications**, add Wattspur and choose English or German.

### A ride is on the wrong bike
Bosch exports carry no bike identifier, so new rides go to the **active bike** (the star in the profile). Move a ride with **Right-click › Assign Vehicle**, or from the bike next to its title in the ride detail; ⌘Z takes it back. See [Profile and bikes](07-profile-and-bikes.md).

### How do I back up my rides, or move them to a new Mac?
**File › Library Backup…** opens a window. **Back Up…** asks for a place and creates a folder there (“Wattspur Backup 2026-10-26 1230”) with your rides, planned tours, bikes, goals and notes, also while Wattspur is running. Keep it on another disk or in iCloud Drive. Your settings and the watched folder are not part of it.

**Restore…** asks for such a folder and tells you which backup it is. Then quit Wattspur and open it again: Wattspur replaces the library with the backup and says “Backup from … restored successfully”. The library it replaced stays in a folder “Library Before Restore …” next to it, so nothing is lost. On a new Mac, install Wattspur, open it once, then restore the folder there. A backup made by a newer version of Wattspur cannot be restored by an older one; update first. A backup also keeps cars, motorcycles and the kind of a ride without a device. A backup from before Mac 1.9 and iPhone 1.1 still restores: its rides count as bike rides, rides on a motorcycle stay motorcycle rides. This also works with **Sync with iCloud** on: Wattspur tells you first that the rides in iCloud and on all devices are replaced with the backup. After the start, iCloud brings your iPhone to the same state within a few minutes.

### Can I read my rides with other programs?
One ride: **Export as GPX…** in the ride detail writes a GPX file with route, altitude, time, power and cadence that komoot, Strava, Garmin and most map tools read. A ride in a car or on a motorcycle is marked `driving` in it, not as a bike ride (from Mac 1.9 and iPhone 1.1). All rides at once: a backup (see above) contains a SQLite database and the original files of your rides. How to read them, with SQL examples and a small Python script, is on the page [Data exchange](../../reference/data-exchange.md). The database is Wattspur's internal storage and may change with any version; a fixed exchange format for all rides is planned.

### Why is the curviness so high, or missing?
Every bend counts, also the turns at junctions and a path that wobbles, so ordinary rides score 200 per kilometre and more; the limits for “curvy” (190) and “very curvy” (270) are set against that. Rides under 10 km show no curviness, because a few junctions weigh too much on them. See [Curviness](05-metrics.md#curviness).

### How do I get the curvy roads on the map?
Download the “c_300” KMZ file of your state from roadcurvature.com and import it with **File › Import Curvy Roads…**, then switch on **Layers** in **Customize Map**. See [Curvy roads](04-views.md#curvy-roads).

### Wattspur says “The Library Could Not Be Opened”
The library file is damaged, or an update or a restore went wrong. Nothing is deleted. You have three ways out: **Show Backups** (on the Mac also **Restore Backup…**, which replaces the library at the next start), **Create Diagnostics** (a report without rides that you can send) or **Start with an Empty Library**. The old library then moves into a folder “Damaged Library …” beside it; with iCloud, your rides come back afterwards.

### How do I start from scratch?
Make a backup first if you might want your rides back (see above). Quit Wattspur and delete the folder `~/Library/Containers/io.github.hops-1.wattspur`. At the next start Wattspur is empty and the setup assistant appears again. Your files in the import folder stay; move them from **Imported** back into the import folder if you want to import them again.
