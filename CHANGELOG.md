# Changelog

All notable changes to Wattspur are listed here, newest first.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and versions follow [Semantic Versioning](https://semver.org/).
Every DMG handed out to testers corresponds to one entry below.

## [Unreleased]

## [iOS 1.11.1, Mac 1.13.1] – 2026-12-14

iPhone and iPad 1.11.1 (67), Mac 1.13.1. The library and the iCloud schema are unchanged.

### Added
- iPhone, iPad and Mac: a planned tour shows how curvy it is (straight, curvy, very curvy) with the curves per kilometre, worked out from its line without a network (B-419).
- iPhone and iPad: with the ways around it loaded, a bicycle tour shows how much of it is paved, unpaved or not specified. The data is OpenStreetMap through OpenFreeMap, so it is an estimate; the iPad gets a "Load Ways" button for this (B-420, B-421).
- iPhone and iPad: "New Roads" in the track colour menu of a ride draws the stretches no earlier ride had passed in blue and shows their share, as on the Mac (B-422).

### Changed
- Tidying up without a visible change: the search for rides on the same route moved into the shared package, with tests (B-185).

## [iOS 1.11] – 2026-12-13

iPhone and iPad 1.11 (66); the Mac stays at 1.13. The library and the iCloud schema are unchanged.

### Added
- iPhone: off a bicycle tour, Wattspur can show a way back to the route on the map (B-414 to B-417). The ways around the tour are loaded from OpenFreeMap on request, on the page of the tour or when navigation starts, stay on the iPhone and are removed after 30 days without use. Without them, only the arrow and the distance show, as before.

## [iOS 1.10, Mac 1.13] – 2026-12-10

iPhone and iPad 1.10 (65), Mac 1.13. The library and the iCloud schema are unchanged.

### Changed
- iPhone and iPad: the charts of a ride use the same colours as on the Mac; height is green and heart rate red (B-412).
- Tidying up without a visible change: the colours of the bikes and the charts are defined once for all apps (B-187, B-412), more logic moved from the Mac app into the shared package, with tests (B-185), and the comparison with a tour has tests for a ride in several parts (B-411).

## [iOS 1.9.2] – 2026-12-06

iPhone and iPad 1.9.2 (64). The library and the iCloud schema are unchanged.

### Changed
- iPhone and iPad: new stretches are blue instead of orange, and the deviations from the tour are turquoise instead of amber, as on the Mac (B-412). A deviation is as wide as the track and has the same white edge. The Mac has this since 1.12.3.

## [Mac 1.12.3] – 2026-12-06

Mac only; the iPhone and iPad stay at 1.9.1 (63). The library is unchanged.

### Changed
- iPhone, iPad and Mac: new stretches are blue instead of orange, and the deviations from the tour are turquoise instead of amber, so that new, ridden before and deviations are easy to tell apart (B-412). A deviation is now as wide as the track and has the same white edge.

## [Mac 1.12.2] – 2026-12-06

Mac only; the iPhone and iPad stay at 1.9.1 (63). The library is unchanged.

### Changed
- Mac: the colour of the app and of a ride's track is the magenta of the iPhone instead of the system accent colour (B-412). Buttons, switches and selections, the plain track and “Ridden before” on the map are magenta.
- Mac: the map of a ride has one button for the track colour, as on the iPhone (B-413): curves, lean angle, surface, height, slope, “New Roads” (new against ridden before) or “Plain”, one colour. The choice is remembered. Before, the colourings were separate switches, and a plain track was possible only by chance.

## [iOS 1.9.1 · Mac 1.12.1] – 2026-12-06

“Planned vs. Ridden” moves into the map of the ride. iPhone and iPad 1.9.1 (63), Mac 1.12.1. The library and the iCloud schema are unchanged.

### Changed
- iPhone, iPad and Mac: the comparison of a ride with its planned tour lies on the map of the ride instead of a sheet with its own map (B-411). The switch “Show the tour on the map” draws the tour under the ride and the deviations in amber, in every map style of the rides; the figures and the rows of detours, shortcuts and parts not ridden stand on a card below the figures. The tour page lists its rides; a tap opens the ride.

- iPhone, iPad and Mac: the tour is violet and dotted and the deviations are amber, so they no longer look like the “Never ridden” and “Already ridden” roads of the map. A tap on the row of a deviation holds the place on the map and in the charts; on the iPhone the map scrolls into view. The card folds to its heading (remembered), and on a wide Mac window or iPad it lies beside the charts.

### Fixed
- Planned vs. Ridden: on a loop tour, a short detour at the finish was counted as a shortcut over the whole tour (“38 km skipped”). On a loop the shorter way round counts now.

### Added
- iPhone, iPad and Mac: a ride without a tour offers “Compare with a tour?” (B-411). Wattspur suggests the tour that fits (at least 80 % of the ride on the tour and at least half of the tour ridden), “Another Tour…” lists all tours, and “Unlink the Tour” takes the link away again. The link is the one the navigation sets already, so the iCloud schema does not change.

## [iOS 1.9 · Mac 1.12] – 2026-12-06

Navigation finished: the hint on the Lock Screen, the way back to the route and “Planned vs. Ridden”. iPhone and iPad 1.9 (61), Mac 1.12; the Mac gets “Planned vs. Ridden” only. The library and the iCloud schema are unchanged.

### Changed
- iPhone: while navigating a planned tour with heights, the speed page of the recording no longer shows only “The profile appears after the first few hundred metres.” before any speed was recorded: it shows the planned altitude profile in grey, with a note that the speed profile follows. The altitude page showed the tour from the start already.

### Added
- iPhone: the way back to the route (B-378). Off the route a dotted orange line leads as the crow flies to the nearest point of the route still ahead, and the info window and the Live Activity name the distance and the direction (an arrow turned to the course, and the compass direction). It is no new route and no road; the library and the iCloud schema are unchanged.
- iPhone: the Live Activity shows the navigation hint (B-376). On the Lock Screen the next turn replaces the figures (arrow, distance, what is left of the tour, a round Pause button); the Dynamic Island and the small tile in CarPlay and on the Watch show the arrow and the distance. Off the route it turns orange, at the destination green. The distance updates at 500, 200 and 50 m and at the turn; no sound and no notification. The library and the iCloud schema are unchanged.
- iPhone, iPad and Mac: “Planned vs. Ridden” (B-409). A ride that followed a planned tour opens a page with one map for both lines (tour in blue, ride in magenta, deviations in orange), the figures of both side by side and one row for each detour, shortcut or part not ridden. It opens from the ride and from the tour, which lists its rides. The library and the iCloud schema are unchanged.

## [iOS 1.8.3] – 2026-12-05

The route ahead in the altitude profile. iPhone and iPad 1.8.3 (60); the Mac stays at 1.11.4. The library and the iCloud schema are unchanged.

### Added
- iPhone: while navigating a planned tour with heights, the altitude profile of the ride shows in grey the profile of all that is still to ride, behind the ridden part. It joins the measured altitude, stays as it was when you leave the route, and is the whole tour while you are not on it yet (B-408).

### Removed
- iPhone and iPad: the test for Google routes is gone again (B-404): the switch under “More › Test Tools”, the step at Google Maps and the web converter inside the app. The Google Maps app's link does not get through the sign-in windows reliably. Only GPX files and exports are imported. A shared Google Maps link still explains the way through a file (B-390).

## [1.11.4] – 2026-12-02

A short Bosch ride and the recording become one ride. Mac 1.11.4; the iPhone and iPad stay at 1.8.2 (59), which has the same fix. The library and the iCloud schema are unchanged.

### Fixed
- A Bosch ride that covers only a part of a recording, because the Flow app stopped earlier than the iPhone or started later, no longer counts as a second ride: both become one ride with the Bosch values for its time and the recording for the rest, and the recording goes to the trash. Importing the FIT file again joins two rides already in the library (B-406).

## [iOS 1.8.2] – 2026-12-01

Fixes from the first test ride. iPhone and iPad 1.8.2 (59); the Mac gets B-406 with 1.11.4. The library and the iCloud schema are unchanged.

### Fixed
- A Bosch ride that covers only a part of a recording, because the Flow app stopped earlier than the iPhone or started later, no longer counts as a second ride: both become one ride with the Bosch values for its time and the recording for the rest, and the recording goes to the trash. Importing the FIT file again joins two rides already in the library (B-406).
- iPhone, recording in landscape: the map buttons keep clear of the camera side, and the button for your position and the compass stand beside the map style button instead of half under it (B-407).

### Changed
- iPhone and iPad, in the test for Google routes: a link without route details, as the Google Maps app shares it, is first opened at Google Maps inside the app; once Google shows the route, the converter follows with a link it can read (B-404). Google receives the link; see the privacy page.

## [iOS 1.8.1] – 2026-12-01

Google Maps routes through a GPX file. iPhone and iPad 1.8.1 (58); the Mac stays at 1.11.3. The library and the iCloud schema are unchanged.

### Added
- iPhone and iPad: sharing a Google Maps link to Wattspur explains how the route comes in as a GPX file (B-390).
- iPhone and iPad, a test in TestFlight builds, off unless switched on under “More › Test Tools”: a shared Google Maps link opens the web converter mapstogpx.com inside the app; you operate the page, and the GPX file it offers becomes a planned tour. The page belongs to someone else; see the privacy page (B-404).

### Fixed
- Navigation: a tiny step back in a tour’s line no longer shows a U-turn to the wrong side where the route simply turns (B-405).

## [iOS 1.8 (57)] – 2026-11-30

iPhone and iPad 1.8 (57); the Mac stays at 1.11.3. The library and the iCloud schema are unchanged.

### Changed
- iPhone: navigation works for car tours too. “Navigate” starts the recording with the car you used last, else with “Car” without a device; the info window keeps the lateral acceleration (B-403).

## [iOS 1.8] – 2026-11-30

Navigation along a planned tour and a tilted 3D map. iPhone and iPad 1.8 (56); the Mac stays at 1.11.3. The library and the iCloud schema are unchanged.

### Added
- iPhone: navigation along a planned bicycle or motorcycle tour. “Navigate” in the tour starts a recording that shows the tour’s line, turn hints from the shape of the line (no street names, no sound), what is left of the tour and its ascent, “then” for a turn that follows closely, the distance when you are not on the route or left it, and “Destination reached”. A switch keeps the screen on. The saved ride remembers its tour. Car tours cannot be navigated; the iPad says that you navigate on the iPhone (B-375).
- iPhone: a tilted 3D map while recording on Apple’s maps (Standard, Satellite, Hybrid), switched with the round “2D/3D” button. The choice is remembered; the OpenStreetMap styles stay flat (B-377).

### Changed
- iPhone: the recording has a new layout, with a smaller info window over the bottom of the map: speed, distance, time and altitude. In landscape the bar sits at the bottom left, only as high as it needs, and no longer shows the average speed (B-375).
- iPhone: with the direction of travel up, your position sits in the lower third of the recording map (B-377).

## [iOS 1.7.2] – 2026-11-30

A type for planned tours and better filters. iPhone and iPad 1.7.2 (55), together with the Mac 1.11.3. The iCloud schema gains the optional field `PlannedRoute.kindRawValue`.

### Added
- Planned tours have a type: bicycle, car or motorcycle. The sport capsule (iPad: the switch in the sidebar) now filters the tours too; the type can be changed with a long press or in the tour, and an import asks for it when there are vehicles (B-398).
- Planned tours filter by length and ascent with “from … to” sliders, and among the vehicles by car or motorcycle (B-399).
- The ride list filters by length and ascent with the same sliders (B-401).

### Changed
- The length slider replaces the fixed distance steps of the ride list and the “Distance” menu of the tour list. A tour's detail shows “Type” and “Shape”.

## [1.11.3] – 2026-11-30

A type for planned tours and better filters, together with iPhone and iPad 1.7.2. The iCloud schema gains the optional field `PlannedRoute.kindRawValue`.

### Added
- Planned tours have a type: bicycle, car or motorcycle. The switch “Cycling | Vehicles” now filters the tours too; the type can be changed by right-clicking or beside the tour's name, and an import asks for it when there are vehicles (B-398).
- Planned tours can be searched by name and filtered by length and ascent with “from … to” sliders, and among the vehicles by car or motorcycle (B-399).
- The ride list filters by length and ascent with the same sliders, behind a button beside the search field (B-401).

### Changed
- The sliders replace the fixed distance steps of the ride list; a step chosen before is reset.

## [1.11.2] – 2026-11-30

The map beside the ride on wide windows. Mac only; the library and the iCloud schema are unchanged.

### Added
- Mac: on a wide window a button on the ride's map puts the map beside the ride, over the full height; title, figures and charts scroll in a column whose width can be dragged (B-397).

### Fixed
- Mac: the colouring buttons on the map of a ride or planned tour no longer cover the scale bar.

## [iOS 1.7.1] – 2026-11-29

Slope colours for planned tours and rides, after the first test of the planned tours. iPhone and iPad 1.7.1 (54), together with the Mac 1.11.1. The library and the iCloud schema are unchanged.

### Added
- Rides can be coloured by slope: “Slope” in the track colour menu colours the route and the elevation chart; the touched spot of the chart shows the slope in percent (B-396).
- Planned tours: map and elevation profile are coloured by slope in six steps, with a legend; a button switches the colours off (B-394).
- Planned tours: dragging a finger over the profile shows the spot on the map with distance, altitude and slope, and a tap on the route shows it too (B-392).

### Changed
- After an import of planned tours the app shows the tab “Tours” (B-395).

## [1.11.1] – 2026-11-29

Slope colours for planned tours and rides, together with iPhone and iPad 1.7.1. The library and the iCloud schema are unchanged.

### Added
- Rides can be coloured by slope: a button on the ride's map colours the route and the elevation chart, also in the PDF (B-396).
- Planned tours: map and elevation profile are coloured by slope in six steps, with a legend; a button switches the colours off (B-394).
- Planned tours: the pointer on the profile or the route shows the spot on both with distance, altitude and slope; a click holds it, Esc lets go (B-392).
- Planned tours: all map styles of the rides (B-393).

### Fixed
- PDF of a ride: the route coloured by height no longer has small white gaps between its pieces, and start and finish lie on top of it.

## [iOS 1.7] – 2026-11-29

Planned tours, part 1: a tour planned in komoot or another planner arrives as GPX and sits in its own tab. iPhone and iPad 1.7 (53), together with the Mac 1.11.

### Added
- iPhone and iPad: planned tours from GPX files, shared to Wattspur, opened with it or imported in the app. A track without times or a route becomes a tour; for a file with estimated times, as komoot's, Wattspur asks “Ride or Planned Tour?”, with the tour preselected for komoot (B-372).
- iPhone: new tab “Tours” with search, import, filters and cards with the route in blue. A tour shows its map, elevation profile and figures; you can rename it, share the original GPX file or move it to the trash. “Navigate” is visible and comes with a later version (B-373).
- iPad: “Planned Tours” in the sidebar, the list beside the chosen tour (B-373).
- With iCloud the tours are the same on iPhone, iPad and Mac. The same file imported on two devices becomes one tour (B-372).
- A library backup keeps the planned tours; a backup from before 1.7 still restores (B-386).

### Changed
- iPhone: five tabs, also in landscape: Overview, Rides, Tours, Map, More (B-373).
- The trash holds deleted tours below the rides, for 30 days (B-373).
- Sharing a komoot link now shows three steps to the GPX file. Wattspur loads nothing from komoot (B-372).

## [1.11] – 2026-11-29

Planned tours, part 1, together with iPhone and iPad 1.7.

### Added
- “Planned Tours” in the sidebar (⌘7): a table with route shape, name, distance, ascent and source, and for each tour a map with the line in blue, the elevation profile, rename, “Share GPX” and the trash with undo (B-385).
- Import of a planned tour by dragging a GPX file in or with “Import GPX…”. For a file with estimated times Wattspur asks “Ride or Planned Tour?”. The watched folder does not ask: a komoot file and a file without times become tours, everything else a ride (B-372, B-385).
- With iCloud the tours are the same on Mac, iPhone and iPad. A Mac or iPhone with an older version shows no tours; rides keep syncing (B-372).
- A library backup keeps the planned tours; a backup from before 1.11 still restores (B-386).

### Changed
- A planned tour is no longer rejected as “not a ride”. The trash holds deleted tours too (B-372, B-385).

## [iOS 1.6.11] – 2026-11-26

Clock and battery in landscape, and a fix for a crash at launch. iPhone and iPad 1.6.11 (52); the Mac stays 1.10.5.

### Added
- Recording in landscape: iOS hides the status bar there, so a small capsule at the top right shows the time and the iPhone's battery, with a green bolt while charging and an orange symbol below 20 %. The map style button sits below it. Portrait is unchanged (B-388).

### Fixed
- iOS 27: Wattspur could stop right after launch, for example when "Start Ride" opened it while the iPhone turned. SwiftUI rebuilt the app's window off the main thread, and Swift stopped the app there. The window now reads no state itself (B-389).

## [iOS 1.6.10] – 2026-11-26

A larger tile in CarPlay. iPhone and iPad 1.6.10 (51); the Mac stays 1.10.5.

### Changed
- CarPlay: during a recording the Wattspur tile on the Dashboard shows the ride time, the distance and the speed, with “Paused” during a pause and “Ready” with auto-start. Before it showed only the symbol and the distance. A tap on it still opens nothing; Apple keeps Live Activities in CarPlay non-interactive (B-387).
- Apple Watch: when the Live Activity appears in the Smart Stack, it shows the same tile (B-387).

## [iOS 1.6.9] – 2026-11-24

On after an abort: when iOS ends Wattspur during a ride, the recording goes on by itself. iPhone and iPad 1.6.9 (50); the Mac stays 1.10.5.

### Changed
- iPhone: after iOS ends Wattspur during a ride (for example when memory runs low with CarPlay, navigation and the camera), a ride from the last 15 minutes goes on by itself at the next start, also in the background. The Live Activity stays, no pause is added, and positions iOS kept meanwhile join the ride (B-383).
- iPhone: an auto-started ride that went on after an abort still ends by itself when the vehicle stands (B-383).
- CarPlay: for a ride the app could not finish, CarPlay offers only “Continue Recording”. Before, “Start Ride” there would have thrown it away (B-383).
- The health log in the folder “Diagnose” notes when a ride went on after an abort, with the gap in seconds and no place (B-383).

### Removed
- iPhone: the link on the Live Activity from 1.6.6. A tap on the Wattspur tile in CarPlay opens nothing, because Apple keeps Live Activities in CarPlay non-interactive. The widget “This Week” left of the Dashboard opens Wattspur in CarPlay; the handbook and FAQ now say so (B-379, B-384).

## [iOS 1.6.8] – 2026-11-24

Lighter in the background: the library is read off the main thread, and the maps give memory back during a recording. iPhone and iPad 1.6.8 (49); the Mac stays 1.10.5.

### Changed
- iPhone and iPad: what iCloud, the sync with the Mac or the return of the app make Wattspur read again is read off the main thread; the screen no longer waits for it, also with a full memory (B-381). After your own change (save, merge, goals) the screen still shows it at once.
- iPhone: while a ride is recorded and Wattspur is in the background, the recording map gives its memory back and comes back with your zoom (B-382). In the simulator Wattspur then needs about half the memory, so iOS is less likely to end it when the camera needs memory.
- iPhone: under the recording screen the tabs are not built (B-382). When the ride ends you are back on the same tab, without the pages that were open.

## [iOS 1.6.7] – 2026-11-24

A photo during a recording no longer ends Wattspur. iPhone and iPad 1.6.7 (48); the Mac stays 1.10.5.

### Fixed
- iPhone: while a ride is recorded, Wattspur no longer reads its whole library again after a change from iCloud or when the app comes back (B-380). With the camera open such a reading took more than 10 seconds, and iOS ended the app; the recording went on after the restart. The library is read once when the recording ends.

## [iOS 1.6.6] – 2026-11-24

Sturdier: the rest of the review of 1.6.2, and the CarPlay tile opens the app. iPhone and iPad 1.6.6 (47); with the Mac 1.10.5.

### Fixed
- iPhone: a tap on the Wattspur tile of the Live Activity in the CarPlay dashboard opens Wattspur in CarPlay with its panel (B-379). Before, nothing happened. On the iPhone a tap opens the app as before.
- iPhone: sharing several large GPX files at once to Wattspur no longer runs the share extension out of memory: the files are copied, not loaded, and only their first 2 KB are read to tell FIT from GPX (B-361).
- iPhone and iPad: when the library cannot be read, an import stops with a message instead of adding the ride a second time; failed reads go to the log and the diagnostics report (B-354).
- iPhone and iPad: without network, a map tile that the server had answered with an error page is no longer shown as a tile (B-360).

### Changed
- iPhone and iPad: the calendar of the year's heatmap, the month names above it and the "New" mark of records come from the Kit, shared with the Mac (B-356). They look as before.
- Internal: a test keeps the iCloud schema from changing by accident (B-353), tests for failed saves (B-359) and for the map module (B-360), and the large iPhone files are split (B-357).

## [1.10.5] – 2026-11-24

Sturdier, with iPhone and iPad 1.6.6. No visible change on the Mac.

### Fixed
- When the library cannot be read, an import stops with a message instead of adding the ride a second time; the diagnostics report lists failed reads since launch (B-354).
- Without network, a map tile that the server had answered with an error page is no longer shown as a tile (B-360).

### Changed
- The calendar of the year's heatmap and the "New" mark of records come from the Kit, shared with the iPad (B-356). The Mac looks as before.
- Internal: tests for the iCloud schema (B-353), failed saves (B-359) and the map module (B-360).

## [iOS 1.6.5] – 2026-11-22

Recording without overload, and Auto-Start picks the car. iPhone 1.6.5 (46), TestFlight only until the test on the iPhone has passed; the Mac stays 1.10.4.

### Fixed
- iPhone: a recording no longer overloads the phone (B-369). Since iOS 1.5 the hidden Highlights tile read every ride again with each GPS point; after a quarter of an hour Wattspur could take a whole CPU core and up to 1 GB, other apps froze and the battery drained. The screen of a recording now also rests while nobody sees it.
- iPhone: the track keeps its height when positions are handled late or the barometer falls silent (B-369): readings are matched by the time they were measured, and the smoothed GPS height stands in.
- iPhone: Auto-Start takes the connected or last used car or motorcycle, never the bike used last (B-370). Car rides recorded as a bike had no lateral acceleration and lost every position faster than 100 km/h. CarPlay can be chosen only for cars and motorcycles.
- iPhone: "End Ride" from a Shortcuts automation works with the iPhone locked: an auto-started ride is saved without opening the app (B-370). The Live Activity also stays when the ride begins after "Ready". Starting still opens the app, so Shortcuts can still report a timeout on a locked iPhone.

### Added
- iPhone: a small diagnostics file for each recording, one line a minute without places (Files › On My iPhone › Wattspur › Diagnose); the last ten are kept (B-369).

## [iOS 1.6.4] – 2026-11-22

CarPlay: start, pause and end a recording in the car and see its values. iPhone 1.6.4 (45), TestFlight only; the Mac stays 1.10.4.

### Added
- iPhone: Wattspur in **CarPlay** (B-340, B-327). Without a recording it shows the vehicle with **Start Ride** and **Change Vehicle** (your cars and motorcycles, then car and motorcycle without a device). While recording one panel shows speed, time, distance and the lateral acceleration (car) or lean angle (motorcycle), updated at most every 5 seconds; below it **Pause** or **Resume** and **End**. **End** asks once more and saves the ride without the sheet, also under 500 m. "Ready" from auto-start can be cancelled there. No map, no ride list. It is the same recording as on the iPhone.

### Changed
- iPhone: every recording suggests the places at start and end with the start time as its name, e.g. "Darmstadt – Frankfurt am Main – 14:32", for a round trip "Reinheim Round Trip – 14:32" (B-368). In the sheet **Save Ride** it is a suggestion you can change; the automatic end and CarPlay use it directly. Without a network it stays "Ride on …". The start and end point of every recording now go to Apple's map service for this (privacy policy updated).

## [iOS 1.6.3] – 2026-11-22

Shared texts: the iPad and the iPhone show the analysis, the comparison, the highlights and the PDFs in the same words and formats as the Mac. No new functions. iPhone and iPad 1.6.3 (44); with the Mac 1.10.4. CarPlay (1.6.1) still waits for Apple.

### Changed
- iPad: the comparison shows times with seconds, as on the Mac, e.g. "00:48:36" instead of "0:48" (B-355). The values stay on one line in a narrow column. Lists and the recording keep the short "0:49".
- iPhone and iPad: the last line of every PDF (ride, comparison, highlights) is the Mac's, with the time and "Calories and CO₂ are estimates." (B-355).
- iPhone and iPad: the texts and formats of the analysis, the comparison, the highlights, the message when the library cannot be saved and the import report come from one place shared with the Mac, so they can no longer drift apart (B-355).

## [1.10.4] – 2026-11-22

Shared texts with iPhone and iPad 1.6.3. No visible change on the Mac.

### Changed
- The texts and formats of the analysis, the comparison, the highlights, the message when the library cannot be saved, the import report and the last line of the PDFs are shared with the iPhone and iPad app (B-355). The Mac looks as before.

## [iOS 1.6.2] – 2026-11-21

Review of architecture and security: small, safe fixes and no new functions, with the fix for a crash after saving a ride in 1.6. iPhone and iPad 1.6.2 (43); with the Mac 1.10.3. CarPlay (1.6.1) follows once Apple approves it.

### Added
- iPhone and iPad: **More › About** links to **Wattspur on GitHub**, where a **Sponsor** button leads to GitHub Sponsors and Buy Me a Coffee (B-362).

### Fixed
- iPhone: iOS no longer ends the app right after a ride is saved (B-366). The library is shared with the widget; when the app went to the background while it was still writing, iOS ended it (`0xdead10cc`, nothing was lost). Saving, renaming, merging, splitting and the trash now ask iOS for a few seconds to finish.
- iPhone and iPad: the PDF of a ride and of the comparison no longer draws a line across a gap in the track, e.g. a train ride without recording, as on the Mac (S-15).
- iPhone and iPad: distances are always shown in km, as on the Mac and everywhere else in the app (S-16).
- A Bosch ride that is split onto several recordings goes to the **trash** instead of being deleted for good; a name changed by hand stays (S-37). When two Bosch parts overlap (the same tour exported twice), nothing is joined any more (S-34).
- iPhone: a file that crashes the app while it is read is not read again at every start; it goes to **Fehler** in the Files app's Wattspur folder (S-39). FIT files over 50 MB and GPX files over 100 MB or 1 million points are refused as unreadable instead of using up the memory (S-38, S-40); long names in a GPX are shortened to 200 characters (S-41).
- iPhone and iPad: the diagnostics report says "iOS" instead of "macOS" (S-53).

### Changed
- The privacy policy names the place search at Apple: the Mac sends a ride's start for its time zone, the iPhone the start and end of an auto-ended ride for its name (S-47). The line about fetching from the Bosch portal is gone; that function does not exist (S-48).

## [1.10.3] – 2026-11-21

Review of architecture and security: small, safe fixes and no new functions. With iPhone and iPad 1.6.2.

### Added
- **Sponsor** in **About Wattspur** opens Buy Me a Coffee, to help with the costs of developing Wattspur (B-362). The GitHub page shows a **Sponsor** button for GitHub Sponsors and Buy Me a Coffee. iPhone and iPad: **More › About** links to **Wattspur on GitHub**. The GitHub page shows a **Sponsor** button for GitHub Sponsors and Buy Me a Coffee.

### Fixed
- A Bosch ride that is split onto several recordings from the iPhone goes to the **trash** instead of being deleted for good; a name changed by hand stays (S-37). When two Bosch parts overlap, nothing is joined any more (S-34).
- FIT files over 50 MB and GPX files over 100 MB or 1 million points are refused as unreadable instead of using up the memory (S-38, S-40); long names in a GPX are shortened to 200 characters (S-41).

### Changed
- **Help › Create Diagnostics…** says that the import log contains file names, which can contain places or tour names (S-52).
- The privacy policy names the place search at Apple for a ride's time zone (S-47).

## [iOS 1.6]

In the car: auto-start and auto-end with a Shortcuts automation, a calmer speed and the device symbols of the Mac. Handed out on TestFlight only, as 1.6 (39) to (42); without CarPlay, which waits for Apple. The Mac stayed at 1.10.2.

### Added
- iPhone: **Auto-start** (B-311). Under **More › Recording** auto-start can be switched on, and each device can start with CarPlay or a Bluetooth device (the car's hands-free, a motorcycle headset). A Shortcuts automation "When CarPlay connects → Start Ride" then opens the recording as **Ready** with the device of that connection; the ride begins when you drive off, above 10 km/h. **Cancel** ends "Ready" without a question, also from the Live Activity.
- iPhone: an auto-started ride **ends and saves by itself** (B-339): when the connection ends (a second automation runs **End Ride**) and/or after standing still for 5, 10 or 20 minutes, chosen under **More › Recording › End**. It is saved with its device and the places at start and end as its name, e.g. "Darmstadt – Frankfurt am Main", and a notification **Ride Saved** opens it. Rides under 500 m are not kept; "Ready" without driving off ends after the time standing still.

### Changed
- iPhone and iPad: devices show the same drawn symbols as on the Mac (B-342), a rider on a bicycle, mountain, road, gravel or cargo bike, an e-scooter, a motorcycle or a car, in lists, menus, the kind picker and the Live Activity. The distance tile in the profile shows the distance symbol instead of the road surface's.
- iPhone: the speed while recording is calmer (B-341). It still updates every second, but shows the mean of the GPS speed over the last 2 seconds, so poor GPS, e.g. in a forest, makes it jump less, closer to a wheel sensor such as Bosch's. Distance, top speed and the saved ride are unchanged.
- iPhone: the highlights share their PDF from the share symbol at the top right instead of a "Share PDF" button that took a lot of room (wish from Nils' test of 1.5 (37)).
- iPad: the comparison's buttons no longer wrap letter by letter in a narrow column. Share is a symbol beside **Merge…** next to the title (or below it when there is no room), the switch **Difference from Average** sits above the table it changes, and **Done** is gone (**Cancel** above the list ends the selection) (B-334, from Nils' test of 1.5 (37)).
- iPad: **Select** and **Cancel** sit beside the first month above the ride list instead of in a row of their own (wish from Nils' test of 1.5 (37)).

### Fixed
- iPhone: after the app was restarted during a recording, the map zooms back to 1.5 km around the position instead of showing the whole world (B-363, 1.6 (42)).
- iPhone: long recordings draw the map in pieces of about 5 km and less often in the background or when the iPhone is hot, so iOS ends the app less often under heat and low memory (B-365, 1.6 (42)).

## [iOS 1.5]

Rounding off iPhone and iPad; the first version after 1.0 for the App Store. iPhone and iPad 1.5 (37); the Mac stays at 1.10.2 (nothing changes there).

### Added
- iPhone: Highlights (B-228). A tile in the overview shows the next goal (or your records) and opens the year in review, records and goals, the same numbers as on the Mac and the iPad. Goals can be added and changed on the iPhone.
- iPad: the comparison can show each value's difference from your average, as on the Mac (switch "Difference from Average", B-334).
- iPhone and iPad: a merged ride can be split into its original rides again, in the ride and in the list's context menu (B-335).
- iPad (and iPhone for the highlights): "Share PDF" for the highlights (year, records or goals) and for the comparison (map and table), A4 like the PDF of a ride (B-336).
- iPhone and iPad: the ride list can be filtered by source, Bosch FIT or GPX (recorded rides count as GPX), as on the Mac; the menu shows once there is a GPX ride (B-337).

## [iOS 1.4] – 2026-11-19

iPad 2: the functions of the Mac on the iPad. iPhone and iPad 1.4 (36); with the Mac 1.10.2.

### Added

- **iPad: Analysis** (B-295). A sidebar row **Analysis** after the map, as on the Mac: a period (week, month, year, custom, all) with the arrows back and forth, a device filter from two devices on, the totals with the change to the period before, the averages weighted by ride time, the bars of distance, ride time or ascent per day, week, month or year, and the trends of speed, power and cadence. Per sport; vehicles show no work, calories, CO₂, power or cadence.
- **iPad: Highlights** (B-295). A sidebar row **Highlights** with the year in review (tiles, riding days as a calendar, kilometres per month, records of the year), the records and the goals. Goals can be added, changed and deleted on the iPad and reach the Mac over iCloud; as on the Mac they count cycling. A tap on a day or a record opens the ride.
- **iPad: compare and merge rides** (B-296). **Select** above the ride list marks rides; from two on, the routes on one map, a chart over the distance (speed, elevation, power, cadence) and the table of all figures with ★ for the best value and your average. **Merge…** makes one ride of them, as on the Mac; the originals stay inside it.
- **E-scooter** (B-330). A new device type with its own symbol; it counts as cycling.
- **Black, silver and white** (B-333) for every device, besides the six colours.
- **iPad: drag and drop and PDF** (B-297). FIT and GPX files dropped on the ride list are imported like files from the file picker. The share button of a ride offers **Share GPX** and **Share PDF**: one A4 page with the map, the key figures, speed and elevation.

### Fixed

- **A Bosch FIT shared to Wattspur finds its bike and its recording** (B-329). It went to the active device, even a car, and stayed a ride of its own beside the recording of another bike. Now it takes the bike of the last ride with the same drive unit, else a bicycle, never a car or motorcycle; and it finds the recording on any bicycle, which keeps its bike.
- **A new device no longer disappears after the sync** (B-332). Added without its own name, it looked like the default bike each device makes on its first start and was removed; it now gets a number, e.g. “My eBike 2”.

### Changed

- **iPad: texts name the iPad** (B-328). About 20 texts said “this iPhone” on the iPad too, e.g. “iCloud & Library: This iPhone” or “On My iPhone › Wattspur › Import”; on the iPad they now say iPad. The iPhone is unchanged.

## [1.10.2] – 2026-11-19

The analysis, highlights and comparison of the Mac take their numbers from the shared package, so the iPad shows the same (B-294). With fixes and wishes from testing 1.4.

### Added

- **E-scooter** (B-330): a new vehicle type with its own symbol; it counts as cycling.
- **Black, silver and white** (B-333) for every vehicle.
- **File › Add Vehicle…** (B-331): a second way to the editor for a new vehicle. Each step of adding a vehicle is noted in the system log, without names or values.

### Fixed

- **A Bosch FIT finds its bike and its recording** (B-329), as on the iPhone: not the active car, and the recording on another bicycle is found.
- **A new vehicle no longer disappears after the sync** (B-332): left with the default name, it gets a number.
- **Add Vehicle works again in the profile** (B-331). A tall photo on a vehicle tile took the clicks above the tile, where the button is; photos now take clicks only inside their tile.

## [iOS 1.3] – 2026-11-18

iPad 1: the iPhone app in an iPad layout. iPhone and iPad 1.3 (33) on TestFlight (before: 31, 32); the Mac stays 1.10.1.

### Added

- **iPad** (B-291, B-292). Wattspur runs on the iPad. In the full width a sidebar like on the Mac: the switch Cycling · Vehicles, Overview, Rides, Map and Trash, then Profile and Settings; it folds to the symbols. Rides show the list and the ride side by side, with the map fixed at the top and the data scrolling below; under Settings › View the charts stand stacked as on the iPhone or one below the other as on the Mac. In the narrow ride list the filter chips wrap onto a second row. In a narrow window the iPhone's tabs. The overview shows the last ride with a large map, the tiles beside it in landscape and below it in portrait. The iPad does not record rides yet (B-293).

## [1.10.1] – 2026-11-18

Fixes from the tests of 18.11.2026. Together with the iPhone app 1.2 (30) on TestFlight.

### Fixed

- **iPhone: the device at the start follows the sport menu** (B-324). With **Cycling** shown, “Start Ride” offers a bike (the one chosen last, else the one of the last bike ride), with **Vehicles** a vehicle; each sport keeps its own last choice.
- **iPhone: turning the iPhone in a car is no curve** (B-325). Turning it between upright and across showed a lateral acceleration of up to 0.36 g on a straight road for a second or two; those seconds now count as a turned iPhone. Bicycles and motorcycles are unchanged.
- **iPhone: the elevation legend in landscape** sits beside the bar with the figures, no longer half under it (B-325).
- **Mac: the map follows the sport switch** (B-326). Switching between **Cycling** and **Vehicles** in the sidebar kept the map and the list beside it on the old sport; the map's cache did not look at the sport (nor at the source filter).

## [1.10] – 2026-11-18

Sports, part 2: one sport at a time. Together with the iPhone app 1.2 (29).

### Added

- **Mac: the sport switch** (B-288). From the second sport on, a switch **Cycling · Vehicles** sits at the top of the sidebar (in the narrow sidebar as symbols one below the other). Rides, Analysis, Highlights and the map show only the chosen sport; the device filter offers only its devices (“All bikes”, “All vehicles”). Each sport keeps its own totals and records: a car has no power, cadence, calories, CO₂ or streak, but a top speed. The choice is a setting of each Mac, not synced.
- **iPhone: the sport menu** (B-289). A capsule **Cycling ▾** in Overview, Rides and Map switches between the sports; tiles, last ride, list, map and device filter show only that sport.
- **iPhone: lateral acceleration and lean angle on the Lock Screen** (B-289). The Live Activity of a car shows the lateral acceleration, a motorcycle's the lean angle.
- **iPhone: a widget per sport** (B-289). When editing the widget you choose the sport; it shows that sport's week and its last ride.

### Fixed

- **iPhone: the page dots while recording** cover no tile on a bike either, only in a car before (B-320).

## [1.9.1] – 2026-11-17

Sports, part 1: cars and motorcycles as devices, and the iPhone chooses the device at the start. Together with the iPhone app 1.1.1 (28). Mac 1.9 (773) and iPhone 1.1 (27) were test builds of the same features.

### Added

- **Vehicle type with a bicycle too** (B-321). “What Are You Riding?” on the iPhone offers Bicycle, Car and Motorcycle without a device of your own, e.g. a hired bike or a rental car; a hired bicycle counts in the cycling totals but towards none of your bikes. Siri and Shortcuts offer the same.
- **Delete a vehicle** (B-322). An archived bike or vehicle without rides in the list can be deleted, on the Mac under Archived vehicles and on the iPhone in its editor; rides in the trash keep its kind.
- **iPhone app 1.0 (26), the first build for the App Store.** Same features as 0.7.1, plus the privacy manifests Apple asks for (app, widgets, share extension) and a support page (B-313, B-314).
- **Sports as the base, with cars as devices** (B-284; Mac 1.9 with iPhone 1.1). Besides bikes and motorcycles, the profile on the Mac now takes cars, as many as you like, with name, photo, starting mileage, manufacturer and model; the switch "E-bike", the drive unit and the battery belong to bicycles only. Rides in a car or on a motorcycle stay out of the cycling totals, records, goals, the iPhone tiles, the widget and the CO₂ saved, also when they have no device (new optional field on the ride). Older versions read a car as a bicycle, so all devices need the new versions.
- **iPhone: choose the device at the start** (B-286). One tap on Start Ride takes the device of the last recording; “with … ▾” opens “What Are You Riding?” with the bikes, vehicles and shoes, and a car or motorcycle without a device. The choice is set when saving, sets the GPS jump limit and the symbol of the Live Activity, and Siri and Shortcuts take it too (“Start a ride with Nugget”). A car or motorcycle without a device is saved as such (`wattspur:kind` in the GPX) and stays out of the cycling totals. The setting More › Recording › Vehicle is gone.
- **iPhone: add and edit devices** (B-290). In the profile, **Add Device** adds a bike, a motorcycle or a car, and **Edit** changes name, kind, colour, photo, manufacturer, model and the kilometres before Wattspur, or archives a device; with the same rules as the Mac's editor, and over iCloud on the Mac too.
- **iPhone: the profile** (B-299). More › Profile edits name, photo, weight, height, year of birth and sex on the iPhone, the same profile as on the Mac over iCloud. Below it the totals and records of each sport (distance, rides, ride time, longest ride, top speed) and the devices by sport, each with its kilometres.
- **A car shows lateral acceleration instead of lean angle** (B-287). The ride detail, the charts, the carousel on the iPhone and the map show a car's lateral acceleration in g, left and right, worked out from the same readings, so older car rides show it too; the map colours it in steps of 0.1 g. The iPhone records with the new vehicle **Car** (300 km/h limit for GPS jumps) and shows the lateral acceleration as a bar while recording. A car sprints 0–100 km/h. Turning the iPhone in the mount no longer reads as a curve: where the sensors turn other than the GPS course, that moment does not count (for every sport).
- **The sport in backups and exports** (B-310). A backup keeps cars, motorcycles and the kind of a ride without a device, and a backup from before Mac 1.9 and iPhone 1.1 still restores, with its rides as bike rides. An exported GPX names a car or motorcycle ride `driving` instead of `cycling`, so komoot or Strava do not take it for a bike ride. The example script for backups lists each ride's kind and sport.

### Changed

- **“Vehicle” instead of “bike”** where cars and motorcycles are listed too (B-321): Add Vehicle, All vehicles, Assign Vehicle, Vehicle type, Manage Vehicles…, Which vehicle?, on the Mac and the iPhone.

### Fixed

- **A car's lateral acceleration at speed** (B-319): a car takes the mean of each second instead of the strongest value, which a swaying holder made 2–3 times too high at 85 km/h; the check for a turned iPhone no longer leaves out points of real curves at speed.
- **The lateral acceleration tile while recording** (B-320): fully visible in portrait with its scale, the page dots clear of it, the scale in the device's language (“0,5 g”).
- **Siri knows the devices** (B-323): “Start a ride with Nugget in Wattspur” took the device of the last ride, as the app never told Siri the names.

## [1.8.15] – 2026-11-11

Gaps in the track: no line across a train ride without recording, from a tester's issue. Together with the iPhone app 0.7.1 (25).

### Fixed

- **No line across a gap in the track.** By bike to the station, by train without recording, by bike home: the maps drew a straight line from one station to the other. Now where two positions in a row are more than 2 km apart, the line stops and starts again, on every map, in the PDF and in an exported GPX (a new segment). Older rides are drawn again once after the update (B-309, issue #164).
- **iPhone: a recording that runs on in the train no longer counts the train.** Off the train, more than 2 km further after more than 30 s without a position, the recording goes on in a new stretch: the distance does not jump, and the positions after it are no longer dropped as GPS jumps (B-309).

## [1.8.14] – 2026-11-11

Together with the iPhone app 0.7.0 (24).

### Fixed

- **Backups and restores copy only the ride data the library needs.** SwiftData leaves the data files of old values behind; a backup held 346 of them where the library needed 259, and restoring it from iCloud Drive waited until the 87 others had come down too. Now a backup and a restore take only the files the library refers to (B-306).
- **iPhone: the backup saved an old library.** Since the widget (5.11.2026) the iPhone keeps its library in the App Group's container, but Back Up Library and Restore Backup still used the old place, where a library from before the widget was left. A backup therefore held the state of 5.11., and restoring it, on the Mac too, took every ride since away and brought back rides deleted since. Now both use the library the app really opens (B-308, iPhone 0.7.0 (23)). Backups made with iPhone 0.7.0 (19) to (22) hold the old state: do not restore them.

## [1.8.13] – 2026-11-11

Fixes from testing 1.8.12 and iPhone 0.7.0. Together with the iPhone app 0.7.0 (22).

### Fixed

- **Restoring a backup never leaves rides without their data.** Restoring a backup from iCloud Drive whose files were not all downloaded yet waited for ever on the Mac, and when it went on, the rides whose data files were missing lost their time series and track, on every device through iCloud. Now Wattspur checks every data file the backup's library refers to before it restores: files still in iCloud are downloaded and the restore says so (“N files are still in iCloud Drive … Nothing was changed”); a backup with missing files is refused; and a staged restore is checked again at the start and dropped if anything is missing (B-306).
- **iPhone: Back Up Library and Restore Backup did nothing after choosing the folder.** The app forgot what the folder was for before it read the choice; now both work (B-302, iPhone 0.7.0 (21)).
- **One Bosch ride over several iPhone recordings is split** (in the iPhone app from 0.7.0 (20)). When the Flow app saved the way to work and the way home as one ride and the iPhone recorded them as two, the three stayed apart. Now the Bosch ride is split along the recordings: each becomes one ride with the Bosch values of its time and the recording's name, bike, heart rate and lean angle; the recordings go to the trash. Sharing the FIT file once more fixes rides imported before (B-305).

## [1.8.12] – 2026-11-11

Back up and share: a backup on the iPhone, restoring a backup also with iCloud sync on, and “Share to Wattspur” from other apps. Together with the iPhone app 0.7.0 (19).

### Added

- **iPhone: back up the library.** More › iCloud & Library › Backup saves the library into a folder you choose (iCloud Drive, On My iPhone, a USB stick), in the same format as File › Back Up Library… on the Mac; a backup made on one restores on the other. Optionally the iPhone backs up by itself once a week when the app opens and keeps its newest three automatic backups (B-302).
- **iPhone: Share to Wattspur.** Wattspur is in the app row of the share sheet for FIT and GPX files, also when an app shares the ride as data instead of a file, and several files go at once with one summary. A shared link (komoot, Strava, Garmin Connect) is not loaded; Wattspur says how to export the file in that app (B-301).

### Changed

- **Restore a backup also with iCloud sync on, on the Mac and the iPhone.** The backup is no longer put in place as a file but written into the library as ordinary changes at the next start, so iCloud passes the backup's state on to every device. Before, the restore was blocked with sync on (R-29). A copy of the library as it was goes to “Library Before Restore …” first; if writing fails, that copy is put back and the app says so (B-265).
- **A planned route is not “unreadable”.** A GPX file with only a route or waypoints, or a track without times, as komoot exports a tour before it is ridden, now says “this is a planned route, not a ride” in the import summary and the import log, with the hint to export the tour again after riding it (B-301).

## [1.8.11] – 2026-11-11

Tidying up: “More” on the iPhone as a list like the iOS Settings, FIT and GPX from the Files app on the iPhone without a Mac, and two small fixes from the review. Together with the iPhone app 0.6.2 (18).

### Added

- **iPhone: FIT and GPX from the Files app.** The “+” beside the search in Rides, or More › iCloud & Library › Import Files …, opens the file picker: several FIT and GPX files at once, also from iCloud Drive. Files put into “On My iPhone › Wattspur › Import” are imported when Wattspur opens and then move to “Importiert”, or to “Fehler” if they cannot be read. The questions are the same as for a shared file (bike, ride already there, Bosch values for a recording); many files show a progress and one summary at the end, for example “12 new, 3 completed, 1 duplicate” (B-300).

### Changed

- **iPhone app 0.6.2: “More” as a list.** A profile head with photo, name, rides and distance, then Recording, Maps, iCloud & Library, Trash, Help & Handbook, About Wattspur, and Test Tools in TestFlight builds only. Each opens a page of its own; in landscape the list is on the left and the page on the right. All settings stay as they were (B-298).
- **iPhone app 0.6.1: map controls, from the first tests of 0.6.0.** The recording map now has the map style button too, at the top right as on every map, with the buttons for the position and the compass below it. On the ride's map, the colouring (lean angle, surface, elevation, plain) is one pink button with a menu instead of four white segments, which were hard to read and covered the style button on smaller iPhones. The legend is one small line at the bottom left, above the credit; a tap folds it to its colours (remembered). On the map of all rides, lines or heat map is chosen in the layers button. The credit of an OpenStreetMap style is at the bottom right on every map, also while recording. The Mac is unchanged: there the colourings are four small buttons with icons.

### Fixed

- **A damaged time series no longer passes for an empty one.** If the stored points of a ride cannot be read, the diagnostic report (Help › Create Diagnostics…) now counts it, and the background work no longer replaces the ride's stored route for the map of all rides, best minute and steepest climb with empty values (B-268).
- **GPX: a wrong first point no longer costs the start of the ride.** When the first point of a track was a GPS outlier, the next 30 seconds were dropped as jumps; now only that point goes. GPX rides are read again once after the update (B-269).

## [1.8.10] – 2026-11-09

Maps on the iPhone: the map styles of the Mac, also while recording, and a map of all rides with a heat map. The folder exchange with the iPhone has ended; Mac and iPhone share the library over iCloud. Plus the fix for Bosch parts of one recording. Together with the iPhone app 0.6.0 (14).

### Added

- **iPhone: map styles.** Besides Apple's Standard, Satellite and Hybrid, the iPhone now offers OpenStreetMap, CyclOSM and OpenTopoMap, as the Mac does. Choose the style with the layers button on the ride's map or under More › Map Style; it counts for every map and is remembered. Each OpenStreetMap style shows its credit; tap it in the ride's map to read the licence. Tiles are kept for a while, so areas you have seen also show without a network; an unseen area shows the route on a plain ground (B-226).
- **iPhone: the recording map in your map style,** with the route coloured as before. The buttons for your position and the compass sit at the top right; north up and direction of travel up work as before (B-226).
- **iPhone: map of all rides,** a new tab “Map”. It shows your rides as lines or as a heat map (how many rides pass an area, from blue to red), filtered by period and, with two bikes or more, by bike; the choices are remembered. Tap a route to see the rides there and open one (B-227).

### Changed

- **The maps of Mac and iPhone share one code base.** Nothing changes on the Mac; the route, its colours and the map styles are now drawn the same way on both (B-186).

### Removed

- **Providing rides for the iPhone in the import folder** (Settings › Import › iPhone), as announced in 1.8.8: the iPhone app 0.6 has its own library and syncs it with the Mac over iCloud. The import folder itself works as before, also for a GPX shared from the iPhone. A subfolder “iPhone” left in the import folder is no longer written; you can delete it (B-263).
- **iPhone app 0.6: the folder exchange.** The iPhone no longer shows rides from a folder and no longer puts recordings there. Without iCloud, rides stay on the iPhone; “Share GPX” takes one to the Mac. Who still used the folder sees a notice once, with the way to iCloud (B-263).

### Fixed

- **Bosch parts of one iPhone recording:** the parts of 7 Nov 2026 were not joined. A Bosch file can give a start long before its first point (there 11:00 for a ride that began at 12:14), so the part seemed to start before the recording; now the first and last point count. And Bosch rides merged before (by hand) were left out; now they count as parts too. Importing one of the Bosch files again joins them (B-274).

## [1.8.9] – 2026-11-09

A small fix for the route by elevation. Together with the iPhone app 0.5.4 (13).

### Changed

- **The folder exchange with the iPhone now ends with iPhone 0.6 and Mac 1.8.10** (1.8.8 said 1.8.9, which is this small update).

### Fixed

- **Route by elevation with GPX files from other devices:** the route showed white holes where the file has a point only every few seconds. The colouring broke the line at every gap over 5 seconds, as for lean angle and surface; now only at gaps over 5 minutes, e.g. between the parts of a merged ride (B-063, B-283).

## [1.8.8] – 2026-11-09

Out on the bike: the route by elevation on the Mac and the iPhone, the recording map in the direction of travel, a profile while riding, and Bosch parts of one recording joined into one ride. Plus a way out when the library does not open, a much quicker ride list, and the notice that the folder exchange with the iPhone ends with 0.6. Together with the iPhone app 0.5.3 (12).

### Added

- **iPhone: profile while riding.** Swipe the figures of the recording aside to see the height or speed profile of the ride so far, growing as you ride; in landscape it sits in the bar on the left. The choice between height and speed is remembered. However long the ride, the profile is drawn from at most 150 points, so the recording does not slow down (B-277).
- **iPhone: route by elevation,** in the ride detail and while recording, with the same colours as on the Mac. In the detail, the switch above the map now also offers „Höhe“ (for every ride with heights) and „Einfarbig“; on the recording map a mountain button turns it on, and the scale follows the heights ridden so far. Both choices are remembered (B-283).
- **Route by elevation on the Mac:** a fourth switch at the top left of the ride's map, next to curves, lean angle and surface, colours the route from blue at the lowest point of the ride to red at the highest. The legend shows both heights; stretches without a height are grey. Like the other colourings, only one is on at a time, the choice is remembered, and it also shows in the PDF of the ride (B-063).
- **iPhone: map in the direction of travel.** A button at the bottom right of the recording map switches between north up and the direction of travel up, like a navigation app. The direction comes from the GPS movement, not from the compass, which is wrong with the iPhone in a pocket. Standing still or below about 7 km/h the map does not turn. The choice is remembered (B-280).

### Changed

- **The folder exchange with the iPhone ends with iPhone 0.6 and Mac 1.8.9.** Who still uses the folder hears it once on the iPhone, with a way to turn on Sync with iCloud; More on the iPhone and the iPhone settings on the Mac say it too. “Share GPX” stays (B-263).
- **Bosch parts of one iPhone recording:** Bosch Flow saves a tour with long pauses as several rides, the iPhone as one recording. When the Bosch rides that lie inside a recording add up to its distance, Wattspur now merges them into one ride with the recording's name and bike, keeps its heart rate, lean angle and road surface, and moves the recording to the trash (it can be restored there). It works whichever file comes last; for parts imported before, drop one of their FIT files again (B-274).
- **Ride list on the Mac:** much quicker with many rides. Filtering, sorting and the record stars are only worked out again when the rides, the search or a filter change, not on every click (B-270, R-61). Measured with demo rides: about 10 ms instead of 180 ms per update with 300 rides.

### Fixed

- **A library that does not open** no longer makes Wattspur stop at every start, on the Mac and on the iPhone. Instead a window explains what happened and offers a way out: show the backups (and restore one on the Mac), create a diagnostics report, or start with an empty library. Nothing is deleted: the old library moves into a folder “Damaged Library” beside it; with iCloud, the synced rides come back (B-264, R-41).

## [1.8.7] – 2026-11-09

A release that checks and tidies the code before the next big steps: no new features, but 51 fixes from a review of the whole app, most of them for Mac and iPhone working on the same library over iCloud. Nothing changes in how Wattspur looks or works, except that these errors are gone.

### Changed

- **Road surface:** new limits from three test rides on an e-bike, checked against OpenStreetMap and against what was ridden: smooth below 0.4 g, uneven up to 0.6 g, rough above (before 0.1 g and 0.25 g, so normal asphalt counted as uneven). The roughness is now averaged over 10 seconds before it gets a colour, so a manhole cover or a kerb no longer makes a rough spot. Asphalt and even paving stones are smooth, forest tracks rough. This works for all rides at once; nothing is calculated again. In German the bands are now „eben“, „uneben“ and „rau“ (B-248, B-261, V-16).
- **Road surface colours:** uneven is now yellow-orange and rough a clear red, instead of the earthy amber and brown (B-276).

### Fixed

- **Empty map tiles (Mac):** with CyclOSM and OpenTopoMap, parts of the map could stay empty after zooming until another layer was switched. These servers take up to a few seconds for new tiles; the map now draws them as soon as they arrive, and a tile that failed is tried once more (B-282).
- **Curves and new paths (Mac):** with “Curves” on, the map drew the new paths in red on top, so tight curves and new paths looked alike. Now curves hide the new paths, as lean angle and surface do (B-278).
- **Smoother:** moving the pointer over the charts on the Mac no longer builds a list of the whole ride each time, and the ascent shown while recording on the iPhone counts only the current stretch again.
- **The open ride changes (Mac):** after “Update” with the Bosch file, an attached GPX or a change from the iPhone, the ride detail showed the old map, charts and lean angle until another ride was chosen. Now it updates, and long rides open without a pause.
- **Two imports in a row:** a second file opened while Wattspur still asked about the first (the bike, or what to do with a ride already there) replaced that question, and the first file was left undecided. Now the second waits for the answer.
- **Importing a ride that is in the trash:** the file was taken as “already there”, and the ride stayed in the trash until it was deleted for good. Now it comes back, and the import log says so.
- **Files still being written (Mac, watched folder):** a large file or one on a slow network could be read half and moved to “Failed”. Now the folder waits until the file has not changed for a few seconds.
- **Files that cannot be read:** the import log now says that the file could not be read, instead of blaming a broken FIT file.
- **When saving fails:** if the library could not be saved, for example with a full disk, the change was gone after the next start without a word. Now Mac and iPhone say so.
- **Restoring a backup with sync on (Mac):** the dialog now says that iCloud brings back what changed since the backup, and that sync should be turned off first to get the backup as it is.
- **Sync status:** when iOS stopped the app in the middle of a sync, “Syncing …” could stay for the rest of the session, and doubles were merged only at the next launch. Both now give up after a few minutes.
- **Backup before sync (Mac):** a fresh backup is now made each time sync is turned on, not only the first time.
- **Rides over several days:** with two parts on a later day, the second one lay a whole day too far back in the charts, and the total time was too long. This was so for merged rides and for GPX files with several parts. GPX rides are read again once in the background after the update.
- **Start after an update:** when a new version reads the ride files better, the rides are now read again in the background, a few at a time, instead of all at once while the app waits.
- **⌘Z after a sync (Mac):** undoing a step for a ride, a bike or a saved route that was deleted in the meantime on the iPhone could make the app quit. Now the step does nothing.
- **Mac and iPhone with different versions:** stored values (overview map, best minute, curviness and steepest climb) from a newer app were calculated back by an older one and sent back over iCloud. Now an older app leaves them as they are.
- **The same file on Mac and iPhone:** when iCloud merged the two copies, the changes made to the newer one were lost: its name, its bike, that it was taken out of the trash, an attached GPX. Now they stay; where both copies were changed, the older one wins.
- **Two bikes with the same name:** iCloud no longer merges them into one. Only the default bike each device makes for itself, or two bikes with the same serial number, become one.
- **iPhone recording twice:** a recording saved on the iPhone and its GPX imported on the Mac before iCloud had brought it showed up twice. The clean-up after a sync now finds such doubles too and keeps the one imported first.
- **Lean angle kept with the Bosch file:** when the Bosch FIT of a ride recorded with the iPhone came in, Wattspur took the Bosch values and dropped the lean angle, acceleration and road surface of the recording; only heart rate and temperature stayed. Now they stay too, also when a GPX is attached to a Bosch ride. Rides updated before keep missing them.

### iPhone app 0.5.2 (TestFlight, build 11)

The same fixes for what Mac and iPhone share (sync, import, saving, rides over several days, versions), and these for the iPhone:

- **Crash during sync:** with a ride changed on the Mac, the iPhone could quit while iCloud brought the change (TestFlight build 9). It no longer reads the time series of every ride to see what changed (B-276).
- **Screen stays on while recording:** with Wattspur in front, the screen no longer dims and locks during a ride (B-276).
- **Saving a ride after a crash:** if “End and Save” of an unfinished ride failed, the ride was deleted without a word. Now the app says why and keeps the recording.
- **Full storage while recording:** the app no longer quits in the middle of a ride; it goes on and shows that the ride is not backed up any more.
- **A recording of a ride already there:** it was dropped without a word when the same tour was already there as GPX. Now it updates that ride, which keeps its name and gets the lean angle and road surface.
- **Height while recording:** in town or in a forest, where the GPS height is never better than about 15 m, a recording had no height at all. Now the best of the rougher GPS heights set the level after 20 seconds. When the barometer drops out for a few seconds, the height no longer jumps to the GPS value and back, which counted as ascent.
- **Turning sync off on the iPhone:** the iPhone then showed the old folder of iOS 0.2 instead of its own rides; without a folder it showed none, and recordings did not become rides. Now the rides stay on the iPhone; only users of the folder way keep the folder. The change takes effect the next time Wattspur opens, so the sync really stops.
- **Live Activity:** a ride started with Siri while the app was closed could lose its Live Activity right away, with no Pause button on the Lock Screen. And where distances are in miles, the speed now shows in mph too.
- **Map of the last ride:** after a new ride, the map in “Last Ride” kept showing the place of the ride before, with the new track at the edge. The same happened when the Mac brought the Bosch file for a recording. Now it shows the whole ride in both cases (B-275, B-279).
- **A ride the Mac changed:** map and charts stayed old until the app was restarted. Now they show the new ride.
- **Faster on the iPhone:** the tour detail reads a ride once instead of four times, and the list is no longer rebuilt after each of the iPhone's own uploads to iCloud.
- **Opening a file on the iPhone:** if Wattspur could not keep its copy, the file was gone without a word. Now it stays and the app says why.

## [1.8.6] – 2026-11-06

Rides recorded with the iPhone app 0.5.1 bring lean angle, acceleration and how rough the road was. The Mac shows them in the ride detail, next to the iPhone. The values are a first version: the limits are checked against real test rides on a motorcycle and an e-bike and may still change.

### Added

- **Lean, acceleration and braking:** for a ride recorded with the iPhone app 0.5.1, the key figures get a third row: **Max. Lean Left**, **Max. Lean Right**, **Max. Acceleration** and **Max. Braking** in g. Below it the best time from a standstill to 100 km/h on a motorcycle, to 25 km/h on any other bike (B-247).
- **Lean angle chart:** under the other charts, around 0: lean to the left goes up, to the right down. Hover over it and it says, for example, “1.4 km · 27° right”, and the map shows the spot. Each slice of the chart keeps its strongest lean, so a left and a right curve do not cancel out (B-247).
- **Map by lean angle:** the route is coloured from green (upright) through yellow, orange and red to purple (40° and more), with a legend. A button at the top left of the map turns it on and off; it is on by default. While it is on, the new stretches step back so they do not hide the colours (B-247).
- **Road surface:** the figure **Uneven Surface** says how much of the distance was uneven or rough. A third button on the map colours the route by surface: grey smooth, yellow uneven, brown rough. Only one colouring at a time: curves, lean angle or surface (B-248).

Rides without these values look as before.

### iPhone app 0.5.1 (TestFlight, 2026-11-06)

- **Motion sensors while recording:** with each GPS point the iPhone now stores the lean angle, the acceleration along the way and how much the road shook. The lean angle comes from the speed and how fast the bike turns, so it does not matter how the iPhone sits in the mount or the pocket. It counts from 10 km/h. Uses the permission Motion & Fitness, which the barometer already asks for. The values go into the GPX of the recording (`wattspur:lean`, `wattspur:accel`, `wattspur:rough`); other programs ignore them (B-245, B-248).
- **In the ride detail:** tiles for the strongest lean to the left and right, the strongest acceleration and braking, the best time from a standstill (0–100 km/h on a motorcycle, 0–25 km/h on any other bike) and the share of uneven surface. A carousel page **Lean Angle**. The map colours the track by lean angle or, with the switch at the top, by surface; Wattspur remembers the choice (B-246, B-248).
- **For testing:** **More › Test › Record Raw Motion** also writes the raw motion data and every GPS point into a file in the Files app (“On My iPhone › Wattspur › Bewegung”), about 20 MB per hour. Off by default (V-16).
- **Build 7:** the app no longer crashes when a recording starts with the raw motion data turned on.

## [1.8.5] – 2026-11-05

The ride list on the Mac gets a distance filter that works the same as on the iPhone. Together with it comes the iPhone app 0.5.0 for riding: landscape for the handlebar mount, search and filters, the recording on the Lock Screen, a widget and Siri.

### Added

- **Distance filter:** the filter menu of the ride list has **Distance** with the same steps as the iPhone: under 10 km, 10–25 km, 25–50 km and over 50 km. The chip above the list names it, for example “10–25 km”, and ✕ resets it with the other filters. Search, bike, period and distance now follow the same rule on the Mac and the iPhone, so both find the same rides (B-244, B-222).

### Changed

- **Import shared with the iPhone:** the steps of a manual import (the question about the bike, the comparison with a ride that is already there, the summary) now come from the same code on the Mac and the iPhone. Nothing changes in how it looks on the Mac (B-188).

### iPhone app 0.5.0 (TestFlight, 2026-11-05)

- **Landscape:** most handlebar mounts hold the iPhone sideways. Wattspur now works in landscape too. While recording, the map fills the screen, with a glass bar on the left: speed large, average, distance, time, height and ascent, Pause and Stop. The tab bar sits at the bottom left. The overview shows the last ride and the week, month, year and all rides side by side. Rides shows the list on the left and the chosen ride on the right. More has two columns. Whoever does not want landscape turns on the orientation lock of iOS (B-243).
- **Search and filters:** above the ride list there is a search field for the name and menus for **Period**, **Distance** and, from two bikes on, **Bike**, with the number of hits (“2 of 40 rides”) and ✕ to reset. A tap on **This Week**, **This Month** or **This Year** in the overview opens the rides of that period (B-222).
- **On the Lock Screen:** while recording, the Lock Screen and the Dynamic Island show the time, distance and speed, with a button for Pause and Resume. Stop stays in the app, where you name the ride (B-223).
- **Widget “This Week”:** for the Home Screen, small or medium. It shows the kilometres and rides of the week, one bar per day and, in the medium size, the last ride. It has the same numbers as the overview and starts at zero on Monday by itself (B-224).
- **Shortcuts and Siri:** “Start a ride with Wattspur”, “End the ride in Wattspur”, “How far did I ride this week in Wattspur” and “Open my last ride in Wattspur”, in German too. They also work as actions in the Shortcuts app. Ending a ride opens **Save Ride**, as Stop does (B-225).
- **More room:** Overview, Rides and More no longer have a title at the top; the tab bar says where you are.

### iPhone app 0.4.0 (TestFlight, 2026-11-05)

The iPhone gets the ride detail of the Mac: charts to swipe, linked to the map, editing, and rides from the Flow app. The Mac app has no visible change; its import now shares its steps with the iPhone (B-188) and comes with the next Mac version.


- **Edit a ride:** the pencil at the top right of a ride's detail changes its name and its bike. With iCloud, the Mac gets the change too (B-240).
- **Charts to swipe:** with iCloud, the detail of a ride shows speed, power, cadence, heart rate and elevation, one chart per page with dots below, each with its maximum and average. Only what the ride has gets a page. Without iCloud the elevation profile stays (B-090, B-241).
- **Chart and map together:** touch and hold a chart, then move the finger: a line marks the spot, the chart shows the distance and the value there, and the map shows the spot as a dot. The charts now sit right below the map, so both fit on the screen (B-221).
- **Rides from the Flow app:** share a FIT from the Flow app (or open a FIT or GPX in the Files app) with Wattspur. With iCloud it becomes a ride on the iPhone, with power and cadence, and reaches the Mac; Wattspur asks the same questions as the Mac about the bike, a ride that is already there, or the Bosch file of a ride you recorded. Without iCloud the file goes into the folder “Wattspur Import” for the Mac (B-071, B-188).
- **Height from the barometer:** a recording now takes the height from the iPhone's air pressure sensor, at the level of the GPS height. It jitters much less than GPS alone, so the ascent comes closer to Bosch. The iPhone asks once for Motion & Fitness; without it the GPS height is used as before (B-235).
- **Build 3 (fixes from the first test):** the charts end at the end of the ride instead of a rounded distance (30.7 km no longer runs to 40 km). A recording has no height in its first seconds until the GPS level is found, so the start no longer jumps by a few metres and counts as climb (B-090, B-235).
- **Build 4 (from a test with stairs):** a recording begins its track only with a position accurate to 10 m (after 30 s at the latest), and the screen says “GPS is getting more accurate …” until then; at a standstill the GPS had jumped by 54 m in the first 6 s, with up to 87 km/h. The first height waits for the barometer instead of the GPS. The GPX of a recording now carries the accuracy of each point (`wattspur:accuracy`, metres); other programs ignore it. The file types FIT and GPX have German names (B-235, B-071).

## [1.8.4] – 2026-11-05

Wattspur syncs your library with the Wattspur app on the iPhone over iCloud: one library on both, in your own iCloud account. Together with it comes the iPhone app 0.3.0 for testers on TestFlight.

### Added

- **Sync with iCloud:** **Settings › iCloud › Sync with iCloud** now works. Rides with their time series, routes and original files, bikes, profile, goals, saved routes and the trash go into the private database of your own iCloud account, the same on the Mac and the iPhone. A change reaches the other device after 30 s to 1 min. The first time, Wattspur saves a backup of the library beside it; sync starts at the next start of Wattspur. There is no Wattspur server and no Wattspur account (B-072, B-216, V-15).
- **Sync status:** the tab **Settings › iCloud** says when the library last synced, and gives a hint when the Mac is not signed in to iCloud, when iCloud is off for Wattspur, when the iCloud storage is full, or when there has been no connection for two minutes. Short delays get no message (B-220).
- **Motorcycle:** a new bike type. Its rides stay in the list, on the map and on the bike's tile, but count in no totals, highlights, records, comparison averages or goals, and save no CO₂. With the bike filter set to the motorcycle, the analysis and the highlights show its own figures, still without CO₂ (B-239).

### Changed

- **The same rider and bike twice:** a new iPhone makes its own rider and its own “My eBike”. After the first sync, Wattspur merges them with those of the Mac, at every start and after each change from iCloud; the oldest stays, so both devices keep the same ones. The same holds for goals and for the same export imported on both devices (B-216).
- **Rides for the iPhone:** with sync on, the iPhone has the library itself, so **Settings › Import › Provide rides for the iPhone** is hidden while it is off. It stays for an iPhone without iCloud (B-218).
- **Profile:** with sync on, the profile says that profile and rides stay on your devices and in your own iCloud, no longer “on this Mac”.

### iPhone app 0.3.0 (TestFlight)

- **One library with the Mac** over iCloud: rides recorded on the iPhone reach the Mac by themselves, rides from the Mac show on the iPhone, and deleting works on both sides. **More › Sync with iCloud** turns it off; without iCloud the iPhone works as in 0.2, through a folder the Mac watches (also in Dropbox or OneDrive) (B-216, B-218).
- **Sync status** in **More**: when it last synced, and hints for no iCloud, full storage and no connection; a warning while changes still wait for the upload (B-220).
- **Share GPX:** a ride can be shared as GPX from its detail (top right) or the list (touch and hold), e.g. by AirDrop to the Mac; the bike goes with it (B-238).
- **Motorcycle:** **More › Recording › Vehicle** keeps speeds up to 300 km/h instead of 100 km/h, so a motorcycle ride has no gaps (B-239).

## [1.8.3] – 2026-11-04

The first version signed with Developer ID and notarized by Apple: macOS opens it without the “could not be verified” question. It also brings the hint on the wheel circumference, the setting for the iPhone app, and better ride matching and ascent.

### Added

- **Hint on the wheel circumference:** the tile of a bike in Profile shows a hint when the wheel sensor of its Bosch rides measures at least 2 % more or less than GPS, e.g. “The wheel sensor measures 3.7 % more than GPS. Check the wheel circumference in the Flow app.” Wattspur compares only sections with good GPS, over the newest 20 Bosch rides, and does not change any value (B-237).
- **Rides for the iPhone:** new setting **Import › iPhone: Provide rides for the iPhone** (off by default). Wattspur then writes the rides with their key figures and simplified routes into the subfolder “iPhone” of the import folder, at most once a minute, for the Wattspur app on the iPhone. The format is stable and described in `docs/reference/data-exchange.md` (B-178, B-208).
- **iCloud settings (in preparation):** a new tab **Settings › iCloud** with the switch **Sync with iCloud**, off by default. Turning it on the first time saves a backup of the library beside it first. Sync itself is not finished yet and comes with Wattspur 1.8.4; until then the switch has no effect and the tab says so (B-072).
- **Rides recorded with the iPhone:** a GPX from the Wattspur app on the iPhone goes to the bike chosen there, without the question “Which bike?”, and the ride detail shows “Source: iPhone” (B-213).

### Changed

- **Signed and notarized:** the app is signed with Developer ID and Apple notarized the DMG, so Gatekeeper no longer asks before the first start. The Hardened Runtime is on, the sandbox stays on (B-215, NFR-18).
- **Ascent of GPX rides:** a climb now counts from 2 m instead of 3 m. On three tours compared with the Bosch FIT, Wattspur counted 7 to 18 % too little before and 2 to 10 % now (on 3.11.2026: 421 m instead of 400 m, Bosch 431 m). GPX rides already in the library are calculated again at the next start (B-234).

### Fixed

- **iPhone recordings:** the GPX of a recording now keeps the time of each point to the millisecond. Before, two points within one second got the same time; one was dropped on import, and the speed chart showed single spikes of up to twice the real speed (B-233).
- **The same ride as Bosch FIT and iPhone GPX:** a recording started earlier or stopped later than the one in the Flow app was imported as a second ride, and the tour counted twice. Wattspur now also recognises the same ride when the times overlap for at least 80 % of the shorter one; as before, a GPX is attached to the Bosch ride, and a Bosch FIT for a GPX ride offers to take the Bosch values (B-232).

## [1.8.2] – 2026-11-02

A small follow-up: commutes that start a little off are found again, and the steepest-grade records no longer jump on GPX files without a barometer.

### Fixed

- **Steepest climb and descent:** the records no longer jump on GPX files without a barometer, where the altitude jitters by metres. The altitude is smoothed before the calculation and grades above 30 % do not count; the grade in the chart stays as it was. Rides are calculated again in the background at the first start (B-203).
- **Similar rides:** a commute that started a few hundred metres off (another place to park, a recording started late) was missing from the similar rides and from saved routes. Start and end of a ride may now lie 200 m apart, or 2 % of its length if that is more (about 510 m for 25 km); up to 10 km nothing changes (B-184).

## [1.8.1] – 2026-11-01

Wattspur shows the grade in the elevation chart, rates how curvy your rides are, and can draw the curvy roads of a state on its maps.

### Added

- **Grade in the elevation chart:** pointing at the elevation chart now shows the grade next to distance and height, such as “9.2 km · 168 m · ↗ 4 %”. It is taken over 100 m around the pointer, so the jitter of single GPS points does not make it jump; VoiceOver reads it too (B-200).
- **Cargo bike:** a new bike type with its own symbol, a long john with the box in front. It only changes the name and the symbol, no calculation (B-201).
- **Curviness of a ride:** the ride details show how curvy the ride was, with a word and a number per kilometre (from 10 km). A button on the map colours the route by curve (tight red, gentle amber, straight grey), **Curviest ride** is a new record, and the ride list can be sorted by it. Older rides are calculated in the background at the first start (B-180, B-181).
- **Curvy roads on the maps:** **File › Import Curvy Roads…** reads the KMZ file of a state from roadcurvature.com (the “c_300” one). **Customize Map › Layers** then shows its curvy roads below your route on the map of a ride, the comparison and the map of all rides, from the size of a district on, with their name and curvature in a tooltip. Wattspur loads no data by itself; the data is © OpenStreetMap contributors (B-182, B-183).
- **Steepest climb and descent:** two new records in **Highlights › Records** and two figures in the ride details, from the grade over 100 m (B-202).

## [1.8.0] – 2026-10-28

Wattspur shows your rides on OpenStreetMap too, including a topographic map with contour lines.

### Added

- **Map styles:** besides Apple's Standard, Satellite and Hybrid, every map (ride detail, comparison, map of all rides) can show **OpenStreetMap**, **CyclOSM** (drawn for cyclists) or **OpenTopoMap** (contour lines and hill shading). The styles are drawn a little paler so the routes stand out, and the credit of each map stays at the bottom right. They come from the OpenStreetMap community's servers: areas you have seen are kept for a while and also show offline; Wattspur never downloads areas in advance. **Settings › General** sets the style new maps start with (B-061).
- **Customize Map:** a button at the top right of each map opens a window with the map types as small pictures, after komoot's. On the map of all rides it also holds **Lines** and **Heat Map**, which used to sit next to the title; a second click on the chosen one hides the rides and leaves only the map, while a ride selected in the list still shows in blue (B-061).
- **PDFs with map styles:** the PDF of a ride, a comparison and the map shows the same style as the screen, with the credit; without a connection it falls back to Apple's standard map (B-061).
- **A day from the calendar as a filter:** clicking a day in **Highlights › Riding days**, or a record or streak, now shows only those rides under **Rides**, with a chip such as “15 Oct ✕” or “3–9 Oct ✕”. ✕ or **Back to Highlights** shows all rides again. While the chip is there, the list's period, bike and source do not hide any of these rides (B-130).
- **Data exchange:** a [reference page](docs/reference/data-exchange.md) describes the GPX export and the backup folder: the manifest, every table and column of the database, how dates, ids and large data are stored, with SQL examples and a small Python script that lists your rides as CSV and writes a ride's time series or original file. The database is Wattspur's internal storage and may change; the manifest, the original files and GPX stay. The FAQ links to it (B-177).

### Changed

- **Comparison map:** the map in the comparison works like the other maps now: it can show all map styles, zooms to the compared routes once they are loaded, and names a ride when you point at its marker.

### Fixed

- Internal: a test of the library could crash the whole test run now and then, because SwiftData's autosave fired after its database was closed.

## [1.7.1] – 2026-10-26

Wattspur saves the routes you ride again and again, and it can back up your library.

### Added

- **Saved routes:** Wattspur notices when three or more rides ride the same route in the same direction and offers **Save as Route…** above the ride list (**Not Now** keeps it away). A saved route has a name, a similarity and an option for the other direction; rides on it, now and later, belong to it without anything being stored per ride. The route is a filter of the ride list with the same chip as “Similar to” (slider and direction are saved with the route), shows the history of its rides, and can be renamed or dissolved from the chip’s **⋯** menu (⌘Z works). The filter menu lists the saved routes, by name. The ride detail names the route a ride is on (“Route: …”, a click lists its rides), the **Similar Rides** button shows how many other rides are on the route, and after an import a note says when a new ride landed on a saved route. The library gets one new table for this (B-121).
- **Library backup:** **File › Library Backup…** saves the whole library (rides, bikes, goals, notes) as a folder and restores it from one. A backup is made while the app runs; a restore replaces the library the next time you open Wattspur and keeps the old library in a folder beside it. After the restart a note says which backup came back (P-22).
- **Help menu:** *Help* now opens the handbook online (⌘?, in the language of the app), the chapters on importing and on questions and troubleshooting, and the release notes. The empty ride list links to the export guide (B-084).

## [1.7.0] – 2026-10-26

Wattspur finds rides on the same route and shows how you ride them over time, and it keeps more records.

### Added
- **Similar rides:** right-click a ride › **Show Similar Rides** (or **Similar Rides** in the ride detail) and the list shows only the rides on the same route, with the share in per cent in every row. A chip above the list names the ride and the number of rides; its slider (80–99 %) says how alike a route has to be, **Both directions** adds the way back (marked ⇄), and the order is most similar or newest first. Select two to four rides in the result and compare them as usual. **Settings › General › Similar rides** sets where the slider starts (90 %). A route counts as the same when at least that share of it lies within 50 m of the other; start and end have to fit within 200 m for the same direction. Sample ride, trash and the parts of merged rides are left out (B-118, B-119).
- **History of a route:** while **Similar to** is on and no ride is selected, the right side shows how the rides on the route develop: ride time, average speed, power or cadence over time (a dot per ride, the 5-ride average as a line), the best ride marked with a star and the latest with a ring, plus best, latest and average with how the latest differs from the average. Rides without a value (for example no power in a GPX file) are left out of that chart and counted: “9 of 12 rides have this value”. A click on a point opens the ride; **Back to History** (⌘[) returns. **Analyze These Rides** opens the analysis with all rides on the route (B-120).
- **More records:** top speed, highest power, highest cadence and **best 1-minute power** (the highest average power you held for 60 seconds without a break) join the records in Highlights. They have no minimum distance. The values come from the file's maximum; power, cadence and the best minute need a file with power values, so many GPX files do not count for them. The ride detail marks a record in Details, and the notice after an import names the new ones too. Rides you already have get their best minute in the background after the update; your library is not changed otherwise (B-122, ADV-R3).

### Changed
- **Bike symbol:** in the ride list, menus, filters and the comparison, the small bike symbol is drawn larger, with a stronger line and tint, so the rider and the wheels are easier to see (B-174).
- Internal: the groundwork for similar routes (B-116): a route can be compared with others (the share that lies within 50 m of the other route, both ways, and whether it runs the same way), and an index finds the similar rides among a thousand in well under a second.

### Fixed
- **Trash:** **Empty Trash…** now sits in the header of the trash instead of the title bar, where it reached into the sidebar. **Restore** is a small button with a symbol (also in the context menu), so the name and the figures of a ride no longer wrap onto several lines (B-161).

## [1.6.2] – 2026-10-25

Wattspur tells you when a new version is out.

### Added
- **Update notice:** once a day Wattspur asks GitHub whether a newer version has been released and, if so, shows a banner at the top of the window with a link to the release page. **Later** hides that version; a still newer one shows again. **Wattspur › Check for Updates…** asks right away, and **Settings › General › Check for new versions** switches the daily check off. Only the public release list is read; nothing about you or your rides is sent. The app is not updated by itself: you download the DMG and replace the app (B-172).

## [1.6.1] – 2026-10-25

Security fix for damaged FIT files, a tidier foundation, and two small improvements to the ride page.

### Fixed
- **A damaged or deliberately crafted FIT file could crash Wattspur** while importing or when its ride was opened: five cases are fixed (a time stamp near the end of the range, a negative serial number, huge power values, an extreme start time, and numbers that are not numbers in the distance). Such a file now imports with the bad values left out, or is reported as unreadable. The crash could come back at every launch when the file sat in the watched folder. A review of the 1.6.0 code found no way to run code through a file; all five were crashes only.
- The charts of a ride no longer crash if its records start before the ride's start time.

### Changed
- Ride details: the map with the track stays in view at the top and only the part below it scrolls, so the spot you point at in a chart is always visible on the map. The map is a little shorter in small windows.
- Ride map: the red (new) and blue (ridden before) lines are now equally wide; before, red looked heavier at most zoom levels.
- Internal: the code is split into a part that reads files and calculates (`WattspurCore`, without database or screen code) and the part that stores rides (`WattspurKit`); the ride library hands its work to six small services; one library is shared by all windows; big views (Highlights, Analysis, Comparison) are split into folders; all settings keys are in one place with their old values.
- The watched folder reads files in the background, and the housekeeping at launch (empty the old trash, read outdated rides again, trim the import log) now starts after the first window is shown.

## [1.6.0] – 2026-10-25

GPX import: rides from other bikes, apps and bike computers, next to your Bosch rides.

### Added
- **Import GPX files** by drag and drop, with **+** (⌘O) or from the watched folder (GPX 1.0 and 1.1; komoot, Strava, bike computers, Bosch's own GPX and Wattspur's export). Power, cadence, heart rate and temperature are read when the file has them; a file with several tracks or segments becomes one ride. Routes and waypoints are not imported, and a track needs times; a file that cannot be read says why in the import log (IMP-04, B-140).
- **Totals from the track:** ride time without stops (a gap of 30 s or more is a pause, speed below 0.8 m/s is standing), distance, average and top speed, and ascent and descent from smoothed elevation (climbs count from 3 m). The ride is marked **≈ Totals estimated**, with a short explanation (B-142).
- **Which bike?** When you drop GPX files by hand and have two or more bikes, a sheet asks for the bike, because a GPX file does not say it; the active bike is preselected. In the watched folder the active bike gets the ride (B-144).
- **The same ride as Bosch FIT and GPX:** Wattspur recognises it by start (±60 s), distance (±10 %) and route, only on the same bike, so a friend's file of the same tour stays a ride of its own. A GPX for a Bosch ride is **attached** without asking: heart rate and temperature are added, the Bosch values stay, a notice says so. A Bosch FIT for a GPX ride, or a second GPX file, asks what to do: **Skip**, **As new ride** or **Update**; updating takes the Bosch values and keeps name, notes and bike. In the watched folder the FIT updates the GPX ride by itself; two GPX files of one ride are skipped and noted in the log (IMP-02, B-143, B-144).
- **Source symbol** in the ride list: **GPX** for rides from a GPX file, **+GPX** for a Bosch ride with a GPX attached; a Bosch FIT alone has none. The ride detail names the source and the file (B-145).
- **Filter by source** (all sources, Bosch FIT including attached GPX, GPX) in Rides, Analysis, Map and Highlights, each remembering its own choice; it appears once there is a GPX ride. Goals count all sources. The import log has a filter FIT | GPX and the state **Attached** (B-144, B-145).
- **Missing values:** a dash with “Not in the file” instead of 0 for power, cadence, ascent and work; calories show a dash without power (“Needs power data”); CO₂ is calculated from the distance. Charts without data say so instead of staying empty (B-145).
- **“9 of 12 rides”** under a figure that only some rides have (ascent, work, calories, average power and cadence in the analysis, ascent in the year in review and in an ascent goal, the average in the comparison). Sums and averages use the rides that have the value; in the comparison, work and calories of a ride without power are empty and no longer pull the average down (B-146).
- Debug builds: the launch argument `-WattspurDemoImport "/path/a.fit,/path/b.gpx"` puts files into the demo library without touching your own rides.

### Changed
- **“Your year”** above the ride list follows the bike filter and the source filter of the list, and the year in review opens with the same filters; before, it always counted all rides (B-145).
- The note “CO₂ saved” now says “Calculated from the distance” instead of “Estimated from your pedal power” (B-145).
- Texts that said GPX files are not imported (setup assistant, Settings › Import, About, the empty map) were updated.
- Internal: heart rate and temperature are stored in the time series but not shown yet.

## [1.5.0] – 2026-10-25

Profile and several bikes: each ride belongs to a bike, and every area can look at one bike on its own.

### Added
- **Profile** in the sidebar (⌘6) instead of a small window: your name, photo and body data (weight, height, year of birth, sex; all optional and only stored, for a calorie estimate “with profile” in a later version), and your **bikes** as tiles with photo, type, drive unit and battery, distance, rides and last ride (B-134, PROF-01, PROF-03).
- **Several bikes:** name, color, type (bicycle, mountain bike, road bike, gravel bike), switch **E-bike**, photo, manufacturer, model, drive unit, battery, weight, purchase date and starting mileage. A bike is archived instead of deleted: its rides stay assigned and it stays in the filters, but it leaves the Import menu (B-074, B-134).
- **Active bike and “Import for”:** new rides, also from the watched folder, go to the active bike (the star in the profile). From two bikes on, a menu **Import for ● Bike** above the ride list switches it (B-135).
- **Assign Bike:** in the context menu of the list, for several selected rides and in the ride detail; a note at the bottom of the window with **Undo** (⌘Z). A merged ride moves with its parts and belongs to the bike of its first part (B-135).
- **The bike where you look at a ride:** its symbol in the ride list (from two bikes on), a row **Bike** in the comparison and its PDF, “Bike: name · drive unit” in the ride PDF and the bike's name as the description in an exported GPX file (B-136).
- **Bike filter** in Rides, Analysis, Map and Highlights, each remembering its own choice. In Highlights the year and the records follow it, **goals always count all bikes**. Archived bikes are listed under “Archived”. The map of all rides can now be limited to one bike (B-137, B-110).
- **After the update,** a note at the top of the window asks you once to set up your bikes; the setup assistant has a new step **Your first bike** (name, color, body data to skip) (B-138).

### Changed
- **Calories now follow the Flow app** (V-01): work × 0.97 plus 64 kcal per hour of ride time, instead of work × 1.125. Six rides with the kcal shown in Flow (7 minutes to 4:50 hours) are reproduced within 4 kcal; the old factor was up to 7 % too low on long rides with little power. Flow has no body data, so this part does not depend on your profile. The mode “with profile”, which is not offered yet, is prepared with work ÷ 25 % efficiency (factor 0.956) plus the basal metabolic rate over the ride time. Calories of existing rides change accordingly.
- All rides from earlier versions now belong to one bike named “Mein eBike” (“My eBike”); rename it in the profile.
- “Edit Profile…” in the settings opens the profile in the main window.
- Internal: the calorie mode “with profile” (basal metabolic rate on top of the pedal power) is built, but not offered yet (B-067). The model also has fields for a later GPX import (source kind, heart rate and temperature in the time series, an attached extra source); nothing in the app uses them yet (B-074).

## [1.4.3] – 2026-10-25

Small wishes from testing 1.4.1: merging suggested after an import, the joins of merged rides, charts over distance or time, and charts and map linked.

### Added
- **Charts and map linked** in the ride detail: hover a chart and all four charts show a line and the value at that spot, and a dot marks it on the map; hover the route and the dot and the lines follow. A click holds the spot (pin next to the value), another click or Esc lets go. It works on both axes and is not in the PDF. VoiceOver announces the spot when it is held (B-062, TOUR-06).
- **Distance or Time on the x axis** of the charts in the ride detail, with a switch above them; the choice is remembered and the ride PDF follows it. Time runs from the start as h:mm; pauses and gaps stay empty instead of being joined by a line. The comparison keeps the distance (B-065, TOUR-07).
- **Joins of merged rides:** a fine line in each chart and a short black tick across the route on the map where two parts meet, also in the ride PDF. If there is a gap in space between the parts, both ends get a tick; over time a pause is framed by two lines (B-131).
- **Merging suggested after an import:** when new rides and rides already in the library, on the same day, follow each other closely (a gap up to 60 minutes by default, the end near the start of the next), a hint above the list says “2 rides from 15 Oct probably belong together” with **Merge** and **Not Now**. The import log shows the same line with a button. Nothing is merged without your click. **Settings › Import › Merging** sets the gap (off, 15, 30, 60 or 120 minutes) (B-096, LIST-10).

### Fixed
- The map of all rides and the maps in the PDFs no longer show places and areas such as “Naturpark Harz”: the filter now sits on the map configuration, which had overridden it (B-132).

## [1.4.2] – 2026-10-24

Fixes from testing 1.4.1: PDF maps, new paths on the ride's map, a way back from Highlights.

### Added
- **Back to Highlights** (⌘[) above the rides you open from the calendar or a record in Highlights, also when several rides are selected; it returns to the same tab and year (B-128).

### Fixed
- A click on the map of all rides beside every route now also clears the selection in the list, so no ride stays highlighted in dark blue, also on the heat map. With **Only selected rides** on, the selection stays, because it is what the map shows (B-129).
- New paths sometimes did not show on a ride's map: the whole route was blue although the ride had new stretches. The ride's map now draws the route and the new stretches itself, in a fixed order, so the new stretches always lie on top (B-127).
- The routes in the PDF exports were drawn upside down on the map snapshot (north and south swapped), so they did not match the map under them. This affected the map of all rides (lines and heat map) and the maps in the ride and comparison PDFs. They now sit where the rides really went (B-126).

## [1.4.1] – 2026-10-22

### Fixed
- The new stretches of a ride were missing on its map although the legend and the figure “New paths” were shown: when the new paths were ready before the route had loaded, the blue route was drawn over them. They now always lie on top.

## [1.4.0] – 2026-10-22

All your rides on one map: heat lines or a heat map, the rides at a spot, the totals of the visible area, and the paths you had never ridden before.

### Added
- **New paths** in the ride detail: the share and kilometres of a ride where none of your earlier rides had passed (50 m grid), with the new stretches drawn wider in orange on its map. Also in the map's info card and as a tile for the visible area (B-115, part of IDEA-12).
- Click a route on the map: a popover lists the rides that pass there (name, date, km, newest first) and selects them all in the list with one click. Click one to make it stand out on the map with its key figures and **Open in Ride Detail** (B-109, MAP-05).
- **Heat map** on the map: **Lines | Heat Map** next to the title colours areas of about 16 pt by how many different rides pass there, in fixed steps 1, 2–4, 5–9, 10–19 and 20+ from blue to red, the same for every period, with a legend; also in the PDF (B-108, MAP-04b).
- Map and Analysis show the ride list on the left, like Rides, but only with the rides in the visible area of the map or in the analysis. The selection is the same as under Rides; a selected ride stands out on the map. Double-click a ride there (or right-click › Open in Ride Detail) to open it; **Back to Map** or **Back to Analysis** (⌘[) above the ride detail returns (B-123, B-124).
- **Map** (⌘5) replaces the teaser from 1.2: all your rides on one map. Each ride is a translucent line, so routes you ride often become wider and stronger; a legend shows how often. Filter by week, month, year, a custom period or all, or show only the rides selected in the list (one to four of them in the comparison's colours and dashes). Rides without GPS are named below the title. Below the map, tiles add up the rides in the visible area – rides, distance, ride time, ascent and average speed of whole rides – and **Show in Analysis** opens exactly these rides; the other way round, **Show on Map** in the analysis shows its rides on the map. The map keeps its area and zoom when you switch to another section and back. **Export PDF** saves the visible area with the tiles (B-106, B-107, B-114, AGG-05, AGG-06, MAP-04a).
- Every ride in the list shows its route as a small line on the left, with a green dot at the start; a merged ride shows one line per part, a ride without GPS a symbol. Drawn without map tiles, so the list stays fast (B-064, LIST-02).

### Removed
- The “coming soon” page for Map and the “soon” label in the sidebar.

## [1.3.0] – 2026-10-22

Highlights of your cycling year, records and goals, and GPX export.

### Added
- **Highlights** (⌘4) replace the teaser from 1.2, with three tabs, each with **Export PDF** at the top left (B-050 … B-053):
  - **Year:** distance, rides, ride time, ascent and CO₂ saved with the change against the year before; a calendar of your riding days (darker = more kilometres, click a day to show its rides); kilometres per month; the records of the year. ⌘← and ⌘→ switch years (ADV-J1).
  - **Records:** longest ride, longest ride time, most ascent, highest average speed and power (from 5 km on) and the longest streak of riding days, each with its ride (ADV-R1).
  - **Goals:** kilometres, rides or ascent per week, month or year, with progress, what is left, whether you are on track, and the last periods (ADV-Z1).
- **Your year** above the ride list: kilometres and rides of the current year with a bar per month; a click opens the year in review (LIST-04).
- **Export as GPX…** next to Export PDF in the ride detail and in the list's context menu: saves the track as GPX 1.1 with time (UTC), elevation, power and cadence, e.g. for komoot or a navigation device. A merged ride gets one segment per part (B-112, IMP-09).
- A quiet tip below the ride list and in the empty detail view explains that ⌘-click selects several rides to analyze, compare or merge them. It goes away after the first multiple selection or with ✕ (B-113, tester feedback).
- **New record** notice after any import, also from the watched folder, naming the record and the value it beat; the import log notes it too. Rides that hold a record get ★ in the list and a badge on the key figure in the ride detail (ADV-R2).

### Removed
- The “coming soon” page for Highlights; Map keeps its teaser until 1.4.

## [1.2.0] – 2026-10-21

Compare rides, PDF export, and a look at what comes next.

### Added
- Export a ride as PDF: **Export PDF** at the top left of the ride detail (⇧⌘E) opens the map, key figures, details and charts on A4 in Preview; its menu also offers saving (P-20).
- Compare 2 to 4 rides side by side: select them and click **Compare** (⇧⌘C) or right-click › Compare … Rides. A map shows all routes, each in its own colour and dash. A table shows every figure plus values per km, the coasting share and the average power over the ride time; ★ marks the best value where more or less is clearly better. A switch shows the difference from your average ride. Elevation, speed, cadence and power are drawn on top of each other, each ride with its own colour, dash and marker, with the averages of each ride above the chart, and ascent, descent and the steepest climb for elevation. ⌘-click adds a ride, ✕ removes one. **Export PDF** opens the comparison on A4 in Preview or saves it (B-098 … B-103, CMP-01 … CMP-07).
- The sidebar shows what is coming next: **Highlights** (⌘4) for version 1.3 and **Map** (⌘5) for version 1.4, marked “soon”. They describe the feature and show no data yet (B-111).

### Changed
- User guide: explains that Bosch averages power only over the time you pedal, and why work is therefore lower than average power × ride time.

## [1.1.0] – 2026-10-21

Merge rides, working undo, and deleting several rides at once.

### Added
- Merge rides: select two or more rides that do not overlap in time and choose “Merge … Rides…” from the context menu or “Merge…” next to the selection. A dialog shows the parts on a timeline, the name and the resulting totals. The originals are kept inside the merged ride with their files, so it can be split again and re-read after a parser update (B-095, LIST-09).

### Fixed
- Deleting several selected rides moved only one of them to the trash. Now all selected rides go, with one confirmation and one undo (⌘Z).
- ⌘Z did nothing: the library had an undo manager of its own that the Edit menu never reached. Now ⌘Z and ⇧⌘Z undo and redo renaming, moving to the trash, restoring, merging and splitting rides.

## [1.0.0] – 2026-10-20

The version for friends: app icon, DMG, sample ride, accessibility and a user guide.

### Added
- This changelog (B-081).
- App icon in the macOS 26 style: a trail that turns into a lightning bolt (B-046).
- `scripts/build-dmg.sh` builds an ad-hoc signed DMG for testers, with a “Read Me First” note on opening the app the first time (B-046).
- VoiceOver can play every chart as an Audio Graph and step through its values (B-025).
- ⌘1, ⌘2 and ⌘3 switch between Rides, Analysis and Trash; the bar chart in the analysis works with Tab and the arrow keys (B-025).
- User guide in English and German under `docs/user-guide/`: installation, first launch, importing, views, metrics and FAQ (B-080).
- Optional sample ride in the setup assistant and in Settings › General: an anonymized real ride to try Wattspur out. It is marked “Sample”, does not count in totals or the analysis and can be removed with one click (B-028).
- `swift run anonymize-fit` makes a FIT export safe to share: moves the route, hides 500 m at the start and the end, shifts the date and clears serial numbers, while keeping all totals (V-05).

### Changed
- Clearer VoiceOver labels for the sidebar and the ride list; stronger contrast for bars that are not selected and for the change versus the previous period (B-025).

## [0.3.0] – 2026-10-20

Import without effort, profile and settings.

### Added
- Watched import folder `Wattspur Import` in iCloud Drive (or any folder you choose), kept across launches with a security-scoped bookmark. New FIT files are imported automatically, also at app start; imported files move to `Imported/`, broken ones to `Failed/` (`Importiert/` and `Fehlerhaft/` in German) (B-040).
- Import log with understandable error messages for every file (B-041).
- Setup assistant on first launch: profile name, import folder, and how to export rides from the Bosch eBike Flow app (B-027).
- Local rider profile with name and optional avatar (B-049).
- Empty views explain what to do and offer an import action (B-029).
- Settings window: map type, import folder, language (B-042).
- Trash view: restore rides, empty the trash, rides are deleted for good after 30 days (B-023).
- Rides remember the parser version and are re-read from the original file after a parser update; your names and trash state are kept (B-024).

### Changed
- German translation completed and reviewed (B-044).
- The import notice is shorter, so it can always be closed.

## [0.2.0] – 2026-10-20

Analysis across rides.

### Added
- “Analysis” section with a period picker, totals and weighted averages (B-030).
- Selecting several rides in the list opens the analysis for exactly those rides (B-031).
- Bar charts per week, month or year (B-032).
- Trend charts for average power, cadence and speed per ride with a moving average (B-033).
- Change versus the previous period (± %) per week or month (B-034).

### Changed
- All rides share one default bike instead of creating a bike per ride.

## [0.1.0] – 2026-10-20

Foundation: import, ride list and ride detail.

### Added
- Own FIT decoder for exports of the Bosch eBike Flow app; the totals of the FIT session are used as the source of truth (B-002 … B-005).
- Local time of a ride from the time zone of its start coordinate (B-006).
- Import by drag and drop or file dialog, duplicate detection with skip/update, ride name taken from the file name, original files copied into the library (B-010 … B-013).
- Mac-style window with its own collapsible sidebar, toolbar and detail area (B-021).
- Ride list with name, moving time, distance, average speed and relative date; search, sorting and period filter; rename, move to trash with undo (B-014, B-015, B-022).
- Ride detail: map with route, start and finish and switchable map type; metrics grid; charts for altitude, speed, cadence and power; extra metrics such as pause time, work and altitude range; calories and CO₂ as estimates (B-016 … B-020).
- About window and “Create Diagnostics” menu command (B-094, B-026).
- English and German localization via a string catalog (B-008).
- CI with GitHub Actions: WattspurKit tests and app build (B-009).

[Unreleased]: https://github.com/hops-1/wattspur/compare/v1.8.4...HEAD
[1.8.4]: https://github.com/hops-1/wattspur/compare/v1.8.3...v1.8.4
[1.4.3]: https://github.com/hops-1/wattspur/compare/v1.4.2...v1.4.3
[1.4.2]: https://github.com/hops-1/wattspur/compare/v1.4.1...v1.4.2
[1.4.1]: https://github.com/hops-1/wattspur/compare/v1.4...v1.4.1
[1.4.0]: https://github.com/hops-1/wattspur/compare/v1.3...v1.4
[1.3.0]: https://github.com/hops-1/wattspur/compare/v1.2...v1.3
[1.2.0]: https://github.com/hops-1/wattspur/compare/v1.1...v1.2
[1.1.0]: https://github.com/hops-1/wattspur/compare/v1.0...v1.1
[1.0.0]: https://github.com/hops-1/wattspur/compare/v0.3...v1.0
[0.3.0]: https://github.com/hops-1/wattspur/compare/v0.2...v0.3
[0.2.0]: https://github.com/hops-1/wattspur/compare/v0.1...v0.2
[0.1.0]: https://github.com/hops-1/wattspur/releases/tag/v0.1
