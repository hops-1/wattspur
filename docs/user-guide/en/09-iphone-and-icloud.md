# iPhone and iCloud

From Wattspur 1.8.4 on, Wattspur also runs on the iPhone, first for testers on TestFlight. The Mac and the iPhone share **one library** over iCloud: what you record on the iPhone is on the Mac shortly after, and what you import on the Mac shows on the iPhone. The iCloud is your own. There is no Wattspur server and no Wattspur account.

## Getting Wattspur onto the iPhone
1. You get an invitation to **TestFlight** by email or as a link.
2. Get the **TestFlight** app from the App Store and open the invitation in it.
3. Tap **Install** next to Wattspur.

## Turning sync on
**On the Mac:** **Wattspur › Settings › iCloud › Sync with iCloud**. Each time, Wattspur first saves a backup of your library beside it. Sync starts the next time you open Wattspur. The first upload takes a few minutes, depending on how much there is.

**On the iPhone:** **More › iCloud & Library › Sync with iCloud** is already on in a new installation. After the first sync your rides from the Mac are there.

The Mac and the iPhone have to be signed in to iCloud with the same Apple Account.

**What syncs:** rides with their time series, routes and original files, bikes, profile, goals, saved routes and the trash. Your settings and the watched folder stay on each device.

**How fast:** a change reaches the other device after 30 seconds to about a minute. Without a network the iPhone records as usual. The ride reaches the Mac once there is a network again.

## The tab “More”
From 0.6.2 on, **More** is a list like the iOS Settings. Each row opens a page of its own:
- **Profile** (at the top, with photo and name), from iPhone 1.1 in three parts:
  - **For the Calories:** name, photo, weight, height, year of birth and sex. **Edit** at the top right changes them on the iPhone; with iCloud they apply on the Mac too, and what you change on the Mac comes to the iPhone. Values outside 20–300 kg and 80–250 cm are not saved.
  - **Totals per sport:** distance, rides, ride time, longest ride and top speed, separately for cycling, vehicles and running. A car ride never counts for cycling.
  - **Devices:** your bikes, vehicles and shoes with their kilometres; a tap opens one, **Edit** changes name, kind, colour, photo, manufacturer, model and the kilometres before Wattspur, for a bicycle also the switch **E-Bike**. **Add Device** adds a new one, for example your car. You can archive there too; the last device stays. From iPhone 1.1.1, an archived device without rides can be deleted there with **Delete Device**; if it still has rides, assign them to another device first. With iCloud everything comes to the Mac.
- **Maps:** the map style for every map.
- **iCloud & Library:** sync on or off, when it last synced, hints when something is wrong.
- **Trash:** deleted rides, for 30 days.
- **Help & Handbook:** this handbook and what is new in each version.
- **About Wattspur:** version, map sources and privacy.
- **Test Tools:** only in builds from TestFlight.

In landscape the list is on the left and the chosen page on the right.

## The same rider and bike twice
A new iPhone first makes its own rider and its own “My eBike”. After the first sync, Wattspur merges them with those of the Mac, on both devices. The older one always stays, usually the Mac's. The same holds for goals and for a file you imported on both devices.

## Is everything synced?
- **On the Mac:** **Settings › iCloud** shows “On. Last synced … ago.”
- **On the iPhone:** **More › iCloud & Library › Last synced**.

Short delays are normal and get no message. You see a hint when:
- the device is not signed in to iCloud, or iCloud is off for Wattspur,
- your iCloud storage is full,
- there has been no connection for two minutes.

On the iPhone a warning also shows while changes still wait for the upload.

## Careful when turning it off
If you turn iCloud off for Wattspur on the iPhone (**Settings › your name › iCloud**) or sign out of iCloud, iOS deletes the copy on the iPhone. Your rides stay in iCloud and on the Mac and come back once it is on again. A ride that was not uploaded yet may be lost, though. So turn it off only when **Last synced** shows no warning.

## Without iCloud
If you do not want to use iCloud, or your storage is full and you do not want a larger plan, turn off **More › iCloud & Library › Sync with iCloud** on the iPhone. It takes effect the next time Wattspur opens. The rides then stay on the iPhone, and new recordings too. To get a ride to the Mac, send it with **Share GPX**, e.g. by AirDrop, and import it there like any other file.

**The folder exchange has ended:** up to the iPhone app 0.5 and Wattspur 1.8.9, the iPhone could also show the rides the Mac wrote into the folder “Wattspur Import”. With the iPhone app 0.6 and Wattspur 1.8.10 this way is gone. If you used it, the iPhone tells you once; turn on sync with iCloud on both, and your rides from the Mac come to the iPhone. A subfolder “iPhone” left in the import folder is no longer used; you can delete it.

## Looking at a ride
Tap a ride in the list. The map is at the top, the charts right below it.
- **Swipe:** with iCloud, each measure has a page of its own: speed, power, cadence, heart rate and elevation. Only what the ride has gets a page. The dots below show where you are. Each page names the maximum and the average; elevation names the ascent and the descent.
- **Touch, hold and move:** a line marks the spot. At the top you then see the distance and the value there, for example “0.4 km · 25.2 km/h”. A dot on the map shows where that was. When you let go, the line and the dot disappear.

## Editing a ride
The pencil at the top right of a ride's detail changes its **name** and its **bike**. With iCloud the Mac gets the change too. Without iCloud it stays on the iPhone.

## Rides from the Flow app
The Bosch file of a ride has more values than a GPS recording, such as power and cadence. This is how it gets onto the iPhone:
1. In the **Flow app**, open the ride and share it as a **FIT** file.
2. Choose **Wattspur** in the share menu. You can also open a FIT or GPX file in the **Files** app with Wattspur.

**With iCloud** it becomes a ride on the iPhone and reaches the Mac too. Wattspur asks the same questions as the Mac:
- **Which Vehicle?** A GPX file does not say which bike or vehicle it belongs to. With two or more, Wattspur asks.
- **Already in the library:** if you recorded the ride with the iPhone too, you can choose **Use the Bosch Values**, **Keep Both** or **Skip**. Wattspur shows the start, distance and time of both.
- A GPX file for a Bosch ride is attached to the ride. The Bosch values stay.
- **One tour in several Bosch parts:** the Flow app splits a tour with long pauses into several rides, the iPhone records it as one. When the Bosch rides lie wholly inside the time of your recording and add up to its distance, Wattspur merges them into one ride. It gets the recording's name and bike and its heart rate, lean angle and surface. The recording itself goes to the trash, where you can restore it. It does not matter which file comes last. If you imported the parts earlier, drop one of their FIT files once more.
- **One Bosch ride over several recordings:** sometimes the Flow app saves the way there and back of one day as one ride, the iPhone as two recordings. When the recordings lie wholly inside the time of the Bosch ride and add up to its distance, Wattspur splits the Bosch ride: each recording becomes a ride with the Bosch values of its time and the recording's name, bike, heart rate, lean angle and surface. The recordings go to the trash. If the Bosch ride is there already, share its FIT file to Wattspur once more.
- **Bosch covers only a part of your recording** (from iPhone and iPad 1.8.2 and Mac 1.11.4): if the Flow app stops earlier than the iPhone, or starts later, you still get one ride. For the time of the Bosch file the Bosch values count, the rest comes from your recording (from 200 m on). For this the Bosch ride has to lie wholly inside the time of the recording, show the same route there (length within 10 %), belong to the same bike and be noticeably shorter (below 90 % of the recording; otherwise Wattspur asks as above). The ride gets the recording's name and bike, the recording goes to the trash. A second Bosch file for the rest takes its place later. If both are there as two rides already, import the FIT file once more.

**Without iCloud** it becomes a ride on the iPhone only.

## Sharing to Wattspur from other apps
From 0.7.0 on, **Wattspur** is in the row of apps in the share menu, also for apps that share a ride as data rather than as a file. This is how:
1. In the other app, share the ride as a **FIT** or **GPX** file. You can also share several files at once.
2. Tap **Wattspur**. Wattspur opens and imports the files. With several files a summary comes at the end.

If Wattspur does not open by itself, open the app. It then picks up the shared files.

- **Heart rate, cadence and power** are read from GPX files of other trackers too, when the file has them (Garmin, Wahoo, Strava).
- **A planned tour from komoot** becomes a planned tour in the tab **Tours** from iPhone 1.7 (see [Planned tours](10-planned-tours.md)). Up to 1.6 Wattspur said: “this is a planned route, not a ride”.
- **A link** (for example komoot.com/tour/…) is not a ride. Wattspur does not load links, but tells you how to export the GPX file in that app. For a Google Maps link it explains from 1.8.1 the way through a [file](10-planned-tours.md#a-route-from-google-maps).

These apps are tested:

| App | What you share | Result |
|---|---|---|
| Bosch eBike Flow | ride as a FIT file | works (checked with 0.7.0); Wattspur opens and imports |
| komoot | ridden tour as a GPX file | works (checked with 0.7.0); a planned tour goes to **Tours** from 1.7, a link gives the hint |
| Strava | activity as a GPX file | not checked yet |
| Garmin Connect | activity as a GPX or FIT file | not checked yet |
| Google Maps | only a link | a hint from 1.8.1; the route comes as a [GPX file](10-planned-tours.md#a-route-from-google-maps) |

## FIT and GPX from the Files app
From 0.6.2 on, Wattspur also takes files that are already in the Files app, without a Mac:
- **Choose files:** in **Rides** the **+** button beside the search, or **More › iCloud & Library › Import Files …**. You can choose several FIT and GPX files at once, also from iCloud Drive and other providers.
- **Folder “Import”:** put files into **On My iPhone › Wattspur › Import** in the Files app. Wattspur reads them the next time it opens. Afterwards they are in **Importiert**, or in **Fehler** if a file cannot be read.

The same questions as above apply: which bike, what happens to a ride that is already there, and a Bosch file completes your recording with power, cadence and heart rate. With many files Wattspur shows at the top how far it is, and a summary at the end, for example “12 new, 3 completed, 1 duplicate”.

## Backing up the library
From 0.7.0 on, the iPhone backs up the whole library too, in the same format as the Mac (**File › Library Backup…**). You find it under **More › iCloud & Library › Backup**.
- **Back Up Library …:** choose a folder, for example in iCloud Drive, under **On My iPhone** or on a USB stick. Wattspur creates a folder “Wattspur Backup …” there and says “Backed Up” with the place.
- **Restore Backup …:** choose a backup folder. Wattspur shows the date, the version and the number of rides and asks you to confirm. Then close Wattspur in the app switcher and open it again: the backup replaces the library. The old library stays in a folder “Library Before Restore …”. With **Sync with iCloud** on, the backup also replaces the rides in iCloud and on the Mac; Wattspur tells you so first. The Mac shows the same state after a few minutes. If the restore fails, your library stays as it was, and Wattspur tells you what to do. Restoring is not possible during a recording.
- **Back Up Automatically:** with the switch on, Wattspur backs up when it opens, if the last backup is older than a week and nothing is being recorded. The backup goes into the folder you chose last, so back up once by hand. Wattspur keeps the newest three automatic backups there and deletes only its own. If the folder is gone, a notice shows below the switch.

A backup from the iPhone restores on the Mac, and the other way round. What a backup holds is described in [Data exchange](../../reference/data-exchange.md).

## Height while recording
While recording, Wattspur measures the height with the iPhone's **barometer**, from the air pressure. That is much calmer than the GPS height alone, so the ascent comes closer to Bosch. The height above sea level still comes from the GPS: Wattspur keeps matching the two. So a change in the weather during the ride does not get in the way either.

The first time you record, the iPhone asks once for **Motion & Fitness**. If you do not allow it, Wattspur uses the GPS height as before. You can change it in **Settings › Privacy & Security › Motion & Fitness**.

## Lean angle, acceleration and surface
From 0.5.1 on, the iPhone also reads its motion sensors while recording, with the same permission **Motion & Fitness** as the barometer. The ride detail then has tiles for the strongest lean to the left and right, the strongest acceleration and braking, the best time from a standstill and the share of uneven surface. The carousel has the page **Lean Angle**, for a ride in a car **Lateral Acceleration** in g (from iPhone 1.1). The map colours the track by lean angle; the switch at the top of the map changes to **Surface**. How the values come about is under [Metrics](05-metrics.md). The Mac shows the same values in the ride detail.

For tests, **More › Test Tools** has the switch **Record Raw Motion**. When it is on, every recording also puts a file into the Files app (**On My iPhone › Wattspur › Bewegung**), about 20 MB per hour. Normally it stays off. The test tools are only in builds from TestFlight.

## On the road: direction, elevation and profile
From iPhone 1.8 a small info window lies over the bottom of the map: the **speed** large, beside it **distance**, **time** and **altitude**, in a car the lateral acceleration below, then **Pause** and **Stop**. The round buttons sit above it on the right. When Wattspur guides you along a planned tour the window looks a little different, see [Navigating](10-planned-tours.md#navigating).

- **Map in the direction of travel:** the arrow button at the bottom right of the recording map switches between **north up** and **direction of travel up**, like a navigation app. The direction comes from the GPS movement, not from the compass, which is wrong in a pocket. Standing still and below about 7 km/h the map does not turn. From iPhone 1.8 your position then sits in the lower third, so you see more of what lies ahead.
- **3D map** (from iPhone 1.8): on Apple's maps (**Standard**, **Satellite** and **Hybrid**) the **3D** button tilts the map, which then also shows buildings and terrain. It turns **direction of travel up** on as well, and your position stays where it is. In 3D the button reads **2D** and brings the flat map back; **north up** is always flat. You can zoom as usual, in 3D only up to a medium distance so the map stays tilted. The OpenStreetMap styles have no 3D: the button is gone and the map stays flat, also with **direction of travel up**. Your choice counts again as soon as you pick one of Apple's maps.
- **Track by elevation:** the mountain button colours the track so far from blue (low) to red (high); the scale grows with the heights you have ridden. In the ride detail, the pink button at the top left of the map chooses between **Lean Angle**, **Surface**, **Elevation**, **Slope**, **New Roads** (from 1.11.1) and **Plain**, depending on what the ride has. The legend sits small at the bottom left; tap it to fold it to its colours, tap again for the values.
- **New roads** (from iPhone and iPad 1.11.1): the stretches none of your earlier rides had passed are blue, and the legend names their share. It is worked out as on the Mac ([Metrics](05-metrics.md#map)), but only for the ride shown, once you choose the colour.
- **Track by slope** (from iPhone 1.7.1): with **Slope** in the same menu, track and elevation profile show how steep it is, in the [colours of the planned tours](10-planned-tours.md#slope-and-position). Touch and hold the elevation profile to also see the slope there in percent.
- **Profile while riding:** swipe the figures below the map aside (in landscape, the figures in the bar on the left). The profile of the ride so far grows there; choose **Altitude** or **Speed** at the top. While [navigating](10-planned-tours.md#navigating) a tour with heights, **Altitude** also shows the route ahead in grey.

Wattspur remembers these settings.

## Map styles
From 0.6 on, the iPhone has the map styles of the Mac: Apple's **Standard**, **Satellite** and **Hybrid**, and **OpenStreetMap**, **CyclOSM** (for cyclists, with cycle paths in blue) and **OpenTopoMap** (contour lines and hill shading). Choose the style with the layers button at the top right of a ride's map and of the recording map, or under **More › Maps › Map Style**. It counts for every map, including the recording, and Wattspur remembers it.

The OpenStreetMap styles come from servers run by volunteers. Wattspur loads only the tiles on screen and keeps them for a while, so areas you have seen also show without a network. In an area you have not seen, the route shows on a plain ground. The **credit** of the map stays at the bottom right; in the ride's map, tap it to read the licence.

## Map of all rides
The tab **Map** shows all your rides on one map.
- **Lines** or **Heat Map** (in the layers button, above the map styles): the heat map colours each area by how many rides pass there, from blue (one ride) to red (20 and more).
- **Period** (calendar button) and **Bike** (only from two bikes on) choose which rides show. At the top right, the layers button chooses the map style.
- Below the buttons you see how many rides it is and how far, for example “84 rides · 1,520 km”.
- **Tap a route:** a list shows the rides there, and they stand out on the map. Tap one to open it.

Wattspur remembers the choices. The map shows where you ride, and so where you live. Think before you share a screenshot of it.

## Sharing a ride as GPX
At the top right of a ride's detail, or by touching and holding a ride in the list: **Share GPX**. The file holds the whole track with time and altitude, and the bike. You can AirDrop it to the Mac, save it in the Files app or open it in komoot. Rides without GPS cannot be shared.

## In the handlebar mount (landscape)
Most handlebar mounts hold the iPhone sideways. Wattspur works in landscape too:
- **While recording** the map fills the screen. On the left a bar shows the speed large, with distance, time, height and ascent below it, and Pause and Stop at the bottom. From iPhone 1.8 the bar sits at the bottom left and is only as high as it needs; before, it also showed the average. While [navigating](10-planned-tours.md#navigating) it is as high as the screen. From iPhone 1.6 the speed is the mean of the last 2 seconds: it still updates every second, but jumps less with poor GPS (in a forest, say).
- **Clock and battery:** in landscape iOS hides the status bar. From iPhone 1.6.11 the recording therefore shows a small capsule at the top right with the time and the iPhone's battery, with a green bolt while charging. Below 20 % the battery symbol turns orange. The map style button sits below it. From iPhone 1.8.2, left of that button are the arrow that brings your position back and the compass; upright they sit below it. In landscape the buttons keep clear of the camera side. In portrait iOS shows both itself.
- **The tab bar** sits at the bottom left, in every section.
- **Overview:** the last ride on the left, the week, month, year and all rides on the right.
- **Rides:** the list on the left, the chosen ride on the right.

If you do not want the screen to turn, switch on the orientation lock in the Control Center.

## Finding rides
Above the ride list:
- **Search** for a name, for example “Michelstadt”. Upper and lower case do not matter.
- **Period:** this week, this month, this year, the last 30 or 365 days, or all rides.
- **Length** and **Ascent:** one slider each from **from** to **to** (from iPhone and iPad 1.7.2; before there were fixed steps for the distance). The sliders run up to the longest ride and the biggest ascent of the chosen sport; a handle at an end sets no limit. When set, the pill shows both values.
- **Bike:** only from two bikes on.
- **Source:** **Bosch FIT** or **GPX**. GPX includes your recordings from the iPhone, because Wattspur saves them as GPX. The menu shows once there is a GPX ride.

Below it you see how many rides match, for example “2 of 40 rides”. ✕ resets everything. A tap on **This Week**, **This Month** or **This Year** in the overview opens the rides of that period. The Mac uses the same rules, so both find the same rides.

## The recording on the Lock Screen
While you record, the **Lock Screen** shows the time, distance and speed. The button there pauses the ride and resumes it. On iPhones with the **Dynamic Island** the distance shows next to the camera; touch and hold it for more. To stop, open Wattspur: you name the ride and save it there. From iPhone 1.6.4, Wattspur suggests the places at start and end with the start time, for example “Darmstadt – Frankfurt am Main – 14:32”, for a round trip “Reinheim Round Trip – 14:32”. Without a network it stays “Ride on …”. From iPhone 1.2, in a **car** the Lock Screen also shows the lateral acceleration as a bar (0.5 g left to 0.5 g right), and on a **motorcycle** the lean angle, with an arrow for the side. Like distance and speed, the value is updated every few seconds at most.

## Widget “This Week”
1. Touch and hold an empty spot on the Home Screen.
2. Tap **Edit › Add Widget** and choose **Wattspur**.
3. Choose the small or the medium size.

The widget shows the kilometres and rides of this week, with one bar per day. The medium size also shows your last ride. The numbers are the same as in the overview. On Monday the widget starts at zero by itself.

From iPhone 1.2 you can choose the sport: touch and hold the widget, tap **Edit Widget**, then under **Sport** choose **Cycling** or **Vehicles**. Without a choice it shows cycling. The last ride is then the last ride of that sport.

## Shortcuts and Siri
Say for example:
- “Start a ride with Wattspur”, or with a device: “Start a ride with Nugget in Wattspur” (from iPhone 1.1)
- “End the ride in Wattspur”: Wattspur opens **Save Ride**, as Stop does.
- “How far did I ride this week in Wattspur”
- “Open my last ride in Wattspur”

On an iPhone set to German, the German sentences apply, for example „Starte eine Fahrt mit Wattspur“. You also find these four as actions in the **Shortcuts** app, for example for an automation when you connect to the bike's holder.

## Start recording automatically
With an automation in the **Shortcuts** app, recording starts by itself as soon as the iPhone connects to the car (CarPlay) or to a Bluetooth device, for example the hands-free kit or the headset on your motorcycle helmet. This needs iOS 17 or later.

1. Open **Shortcuts**, tap **Automation** at the bottom, then **+**.
2. Choose **CarPlay** or **Bluetooth**, then **Connects**. For Bluetooth, pick your device.
3. Make sure the automation runs without asking:
   - **iOS 27 and later:** Tap the arrow next to the trigger. **Automation** is on, **Confirm Before Run** is off. Whether it notifies you is up to you.
   - **Up to iOS 26:** Choose **Run Immediately** and tap **Next**.
4. Add the action **Wattspur › Start Ride**. In the action, tap **Device** and choose your car or motorcycle. With Auto-Start (see below), leave the field empty.

For the end, add a second automation with **Disconnects** and **End Ride**. Wattspur then opens **Save Ride**. With the iPhone locked, the sheet waits until you open Wattspur (iPhone 1.6.5 and later).

Good to know:
- Recording starts when the iPhone connects, often when you start the engine. Time standing still does not count as riding time.
- If the iPhone is locked, iOS may ask you to unlock it first when starting. Shortcuts can then report that the shortcut timed out, even though the recording runs.
- If a ride is already being recorded, no second one starts.
- Wattspur uses the device from the action. Without one, it uses the device of the last recording, with Auto-Start a car or motorcycle (see below).

### Auto-start: wait until you drive off (iPhone 1.6 and later)
Switch on **Auto-Start** under **More › Recording**. In the automation, leave the **Device** field of **Start Ride** empty. Then:

- When the iPhone connects, the recording opens as **Ready**. The ride begins only when you drive off, above 10 km/h. The time counts from then.
- Which device it is, you set under **Starts With**: CarPlay or a Bluetooth device, for each car or motorcycle. For a Bluetooth device, connect the iPhone to it first; its name then shows up. CarPlay is offered only for cars and motorcycles. Without a matching connection Wattspur uses the car or motorcycle used last, never a bike (iPhone 1.6.5 and later). A bike starts only with its own Bluetooth device. This also holds when you say "Start a ride with Wattspur" with Auto-Start on: name the bike for a bike tour.
- **Cancel** ends "Ready" without a question, also on the Lock Screen. If you do not drive off, "Ready" ends after the time standing still.
- Under **End** you choose when the ride ends by itself: **When Disconnected** (with the second automation **Disconnects › End Ride**) and **After Standing Still** for 5, 10 or 20 minutes (10 by default).
- A ride that ends by itself is saved without a question: with the device and the places at start and end as its name, for example "Darmstadt – Frankfurt am Main – 14:32" (the start time from iPhone 1.6.4). This also works with the iPhone locked (1.6.5 and later). A notification tells you; tap it to open the ride. Rides under 500 m are not kept.

## CarPlay (iPhone 1.6.4 and later)
When the iPhone is connected to the car, Wattspur shows up in CarPlay. It is the same recording as on the iPhone: what you start or end in one place applies in the other too.

- **Without a recording** it shows the vehicle. **Start Ride** uses it. **Change Vehicle** lists your cars and motorcycles, then car and motorcycle without a device of your own.
- **While you drive** it shows speed, time and distance, in a car the lateral acceleration and on a motorcycle the lean angle. The values are updated every 5 seconds at most, so they do not distract you while driving.
- **Pause** pauses the ride, **Resume** continues it.
- **End** asks once more. **Save** saves the ride without the sheet **Save Ride**, with the places and the start time as its name. This also applies to rides under 500 m.
- **Ready** from auto-start can be ended there with **Cancel**.
- **The tile on the Dashboard:** While recording, the CarPlay Dashboard shows a tile “Wattspur” with the vehicle's symbol, the ride time, the distance and the speed (from iPhone 1.6.10; before only the symbol and the distance). During a pause it says **Paused**, with auto-start **Ready**. The Apple Watch shows the same tile when the Live Activity appears there. It only shows values; tapping it opens nothing. This is how Apple handles Live Activities in CarPlay. Open Wattspur with its icon in the bar on the left. The widget **This Week** is quicker: add it on the iPhone under **Settings › General › CarPlay**, in your car's widgets. It then sits left of the Dashboard, and a tap on it opens Wattspur in CarPlay. A long press shows Apple's menu to remove the tile for this drive. It only hides the tile until the end of the drive; the recording goes on.
- **After the app was ended** (iPhone 1.6.9 and later): if iOS ends Wattspur during the ride, for example when memory runs low, the recording goes on by itself at the next start. If it was interrupted for more than 15 minutes, the iPhone asks whether to continue, and CarPlay offers only **Continue Recording**.
- CarPlay has no map and no ride list. You see the ride on the iPhone afterwards.

## Planned tours (iPhone 1.7 and later)
A tour you planned in komoot or another planner is in the tab **Tours**, on the iPad under **Planned Tours** in the sidebar. The chapter [Planned tours](10-planned-tours.md) tells you how it gets there and what you can do with it.


## What you ride: bike, motorcycle, car
From iPhone 1.1 you choose the device at the start. A tap on **Start Ride** takes the device of the last recording. Below it, “with Nugget ▾” in small type opens **What Are You Riding?** with your bikes, vehicles and shoes. Below them, **Vehicle Type** offers **Bicycle**, **Car** and **Motorcycle** without a device of your own, e.g. for a hired bike or a rental car (Bicycle from iPhone 1.1.1). A tap on a row starts the ride with it. When you save, the device is already chosen; you can still change it there. The Live Activity shows its symbol.

The device also sets which points Wattspur leaves out because they would mean an impossible speed (GPS jumps): 100 km/h on a bicycle, 300 km/h on a motorcycle or in a car. In a car the recording shows the lateral acceleration below the speed as a bar from 0.5 g left to 0.5 g right. From iPhone 1.1.1 a car takes the mean of each second, no longer the strongest peak: at speed the holder sways, and the peak showed two to three times the value from the GPS course.

Rides on a motorcycle or in a car, also without a device, do not count in the totals of your bicycles (see [Profile and Bikes](07-profile-and-bikes.md)). A ride on a **Bicycle** without a device counts in the cycling totals but towards none of your bikes. Siri and the **Start Ride** action in Shortcuts offer the same three types. The former setting **More › Recording › Vehicle** is gone; what was set there applies until the first choice.

## Cycling and vehicles apart
From iPhone 1.2: if you have a car or a motorcycle besides your bikes, or rides with one, **Overview**, **Rides** and **Map** show a capsule **Cycling ▾**. Tap it to choose **Cycling** or **Vehicles**; the choice holds for all three tabs and stays for the next launch. The tiles, the last ride, the list and the map then show only that sport, and the device filter offers only its devices (**All Bikes** or **All Vehicles**). On the map only the symbol shows. Each iPhone keeps its own choice; on the Mac the switch sits at the top of the sidebar (see [Views](04-views.md)).

## Highlights on the iPhone
From version 1.5 the **Overview** shows a **Highlights** tile. It shows your next goal, or your records when there is no goal. A tap opens three parts: **Year** with tiles, the calendar of your riding days, the kilometres per month and the records of the year; **Records**; **Goals**. **+** adds a goal, the pencil changes it. The numbers are the same as on the Mac and the iPad. The share symbol at the top right exports the chosen part as a PDF.

## Splitting a merged ride
From version 1.5 this works on the iPhone and iPad too: in the ride, or with a long press in the list, **Split into Original Rides**. After a question the original rides are back in the list one by one.

## On the iPad
From version 1.3 Wattspur runs on the iPad too. Full screen or in a wide window, a sidebar like on the Mac sits on the left: the switch **Cycling · Vehicles** at the top, then **Overview**, **Rides** and **Map**, then Trash, then **Profile** and **Settings**. Settings opens the list with View, Maps, iCloud & Library, Help and About on the right. Under **View** you choose how the charts of a ride stand: **Stacked** to swipe, as on the iPhone, or **One Below the Other**, as on the Mac. The button at the top of the sidebar folds it to the symbols, as on the Mac, and opens it again. Under **Rides** the list and the ride stand side by side, The map stays at the top; the charts and figures scroll below it. Put a finger on a chart, and the map shows the spot. In a narrow window (Split View) Wattspur looks as on the iPhone. The iPad does not record rides yet: record them with the iPhone, and iCloud brings them to the iPad.

### Analysis, highlights and comparison on the iPad
From version 1.4 the iPad does what the Mac does. After the map the sidebar shows **Analysis** and **Highlights**. The analysis shows a period with the totals, the change to the period before, the averages, the bars and the trends. The highlights show your year, your records and your goals; add a goal with **Add Goal…** and change it with the pencil, over iCloud on the Mac too. Both follow the sport at the top of the sidebar.

Under **Rides**, tap **Select** beside the month above the list and then two to four rides: the comparison appears on the right with a map, a chart and a table. **Merge…** makes one ride of the chosen ones; the originals stay inside it, and the Mac can split them again. Drag FIT and GPX files from the Files app (Split View) onto the list. The share button of a ride offers **Share GPX** and **Share PDF**; the PDF is one page with the map, the key figures, speed and elevation.

From version 1.7 the sidebar shows **Planned Tours** after **Rides**: the tours on the left, the chosen tour with map, elevation profile and figures on the right, as on the iPhone (see [Planned tours](10-planned-tours.md)). You navigate on the iPhone (from 1.8).

From version 1.5 the switch **Difference from Average** above the table shows under each value of the comparison how far it is from your average, as on the Mac. The share symbol beside **Merge…** exports the comparison as a PDF (map, then table). **Cancel** beside the month above the list ends the selection.

---
Next: [FAQ](06-faq.md) · [Contents](README.md)
