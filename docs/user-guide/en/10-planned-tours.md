# Planned tours

From Mac 1.11 and iPhone/iPad 1.7. A **planned tour** is a route you still want to ride, for example from komoot: the line with heights, without times. It does not count as a ride and shows up in no total. From iPhone 1.8 Wattspur guides you along the tour on the iPhone, see [Navigating](#navigating).

![Planned tours on the Mac with map and elevation profile](../images/en/planned-tours.png)

## Getting a tour from komoot
Wattspur does not connect to komoot. You give the app a GPX file:

1. In komoot, open the tour and tap **⋯**.
2. Choose **Download GPX file**.
3. Give the file to Wattspur: on the iPhone and iPad with **Share › Wattspur**, on the Mac by dragging it in.

A **shared link** to a tour is not enough. If you share one to Wattspur on the iPhone or iPad, the app shows these three steps. Files from other planners work the same way.

## A route from Google Maps
Google Maps passes on no file, only a link, and Wattspur loads no links. This is how the route becomes a tour all the same:

1. Turn the route into a **GPX file** with a converter of your choice.
2. Give the file to Wattspur: on the iPhone and iPad with **Share › Wattspur**, on the Mac by dragging it in.
3. Choose the **type** when Wattspur asks. The tour is under **Tours**, on the Mac and iPad under **Planned Tours**.

If you share the Google Maps link itself to Wattspur on the iPhone or iPad, the app shows this way (from iPhone 1.8.1).

Good to know when you make the file with a converter:
- Such files mostly have **no heights**: then there is no elevation profile, no ascent and, while navigating, no climbing left.
- The turn arrows come from the shape of the line only, see [Navigating](#navigating).

## Ride or planned tour?
- A file **without times** (a route, `rte`, or a track without times) becomes a planned tour without asking.
- If the file has **estimated times**, as komoot's do, Wattspur asks **Ride or Planned Tour?** and shows map, name, distance and ascent. For komoot **Planned Tour** is preselected, for other planners **Ride**. As a ride it counts with the times in the file, on the day they name.
- A **recorded** ride stays a ride, as before.
- The **watched folder** on the Mac does not ask: komoot files with estimated times and files without times become tours, everything else rides.

Wattspur does not read waypoints (`wpt`). It takes the name from the file, or the file name if there is none. Importing the same tour again gives no second one; if it was in the trash, it comes back.

## Type: bicycle, car, motorcycle
From Mac 1.11.3 and iPhone/iPad 1.7.2. Every tour is a tour for the **bicycle**, the **car** or the **motorcycle**. The switch **Cycling | Vehicles** (see [Views](04-views.md)) then applies to the tours too: **Cycling** lists the bicycle tours, **Vehicles** those for car and motorcycle. If you have no vehicles yet, the switch appears as soon as there is a car or motorcycle tour.

- **On import:** with vehicles in the library, Wattspur asks for the type. For a file with estimated times the choice is in the sheet **Ride or Planned Tour?**. Files without times get the sheet **Which Type of Tour?**, once for all files of an import. **Car** is preselected while you look at **Vehicles**, else **Bicycle**.
- The **watched folder** does not ask: its tours are bicycle tours. So are the tours that were there before.
- **Change Type:** on the Mac by right-clicking in the list or with the vehicle button beside the name (⌘Z takes it back), on the iPhone and iPad with a long press on the tour or at the bottom of the tour. The switch goes along, so the tour stays in sight.
- A tour you import again keeps its type.

Devices with an older version show all tours together.

## Search and filter
From Mac 1.11.3 and iPhone/iPad 1.7.2.

- **Name:** the search field above the list.
- **Length** and **Ascent:** one slider each with two handles, **from** and **to**. The slider runs up to the longest and steepest tour there is to choose from. A handle at an end sets no limit there. With a limit on the ascent, tours without heights are hidden.
- **Type** (only under **Vehicles**): **All**, **Car** or **Motorcycle**.

On the Mac the sliders are behind the filter button beside the search field, on the iPhone and iPad behind the pills **Length**, **Ascent** and **Type**.

## On the Mac
**Planned Tours** in the sidebar (⌘7).

- **Import:** drag a GPX file into the list or choose **Import GPX…**.
- **List:** name with a small outline of the route, distance, ascent and source (komoot or GPX).
- **Detail:** the map with the planned line, coloured by slope or in **blue** (your rides are magenta), distance, ascent, descent and the elevation profile.
- **Map style:** the button at the top right of the map, with the same styles as for rides. The choice applies to both.
- **Rename, Share GPX, Trash:** with the buttons beside the name or by right-clicking in the list. Delete moves the tour to the trash, ⌘Z brings it back.

## On the iPhone
The tab **Tours** is between **Rides** and **Map**.

- **Import:** share a file to **Wattspur**, or fetch it from the Files app with **+** beside the search field. If there were only tours, the app then shows the tab **Tours**.
- **List:** each tour as a card with its line in blue, with kilometres, metres of ascent, loop or **One Way** and the source. At the top you search by name. The pills **Length**, **Ascent**, **Loops**, **One Way** and, with tours from more than one source, **Source** narrow the list (see above); ✕ resets them. A loop ends at most 200 m from its start.
- **Detail:** the map with the line and the elevation profile over its lower edge, below it distance, ascent, descent, altitude, curviness (from 1.11.1, see [Curviness and surface](#curviness-and-surface)), type, shape, source and when you imported it. **Navigate** starts the ride along the tour (from 1.8, see [Navigating](#navigating)). **Planned vs. Ridden** lists the rides of this tour (from 1.9, see [Planned vs. ridden](#planned-vs-ridden)).
- **Share GPX**, **Rename …**, **Move to Trash**, also with a long press on a tour in the list.
- Held sideways, the list and the tour stand side by side, as with the rides.

## On the iPad
The sidebar shows **Planned Tours** after **Rides**: the tours on the left, the chosen tour on the right, as on the iPhone. A narrow window shows the list first. You navigate on the iPhone.

## Navigating
From iPhone 1.8. Wattspur guides you along a bicycle, motorcycle or car tour (cars from 1.8, build 57). The button does not work on the iPad and Mac. In a car the iPhone belongs in a mount; use it only while standing. The navigation does not show in CarPlay.

**Starting:** open the tour and tap **Navigate**. That begins a recording like **Start Ride**. A bicycle tour starts with your bike, a motorcycle tour with the motorcycle you used last, else with **Motorcycle** without a device of your own. A car tour likewise starts with the car you used last, else with **Car**. You can still change the device when you save.

**The map:** the planned line lies on the map wide, blue and half transparent, your track on top. The direction of travel is always up and your position in the lower third. Two round buttons sit at the bottom right:

- **3D** and **2D** switch between the tilted and the flat map (on Apple's maps only).
- The **sun** keeps the screen on. It is on at first and works only while Wattspur is in front. Off, the iPhone dims after its usual time.

**The info window** shows the next hint at the top: an arrow in the blue field, the distance to it, what is left of the tour and the ascent still to go (without heights in the tour only the distance). If the next turn follows at most 100 m later, **then** and its arrow stand below. Under it are speed, distance and time, in a car the lateral acceleration too; a swipe shows the profile of your ride. Held sideways, all of it is in the bar on the left.

**The height profile of the tour** (from iPhone 1.8.3): if the tour has heights, **Altitude** in the profile shows not only what you rode in the accent colour but behind it, in **grey**, all that is still to come. The km axis counts what you rode plus the rest of the tour. Wattspur moves the grey profile up or down so that it joins your measured altitude; its shape comes from the tour, so the metres in the grey part may differ a little from the file. While you are not on the route yet, the whole tour is grey, without the way there. Off the route, the rest stays as it was from the place where you left it. At the destination, after **End Navigation**, for tours without heights and under **Speed** there is no grey.

**The Live Activity** (from iPhone 1.9): while navigating, the Lock Screen shows the next hint in place of the figures: the arrow on blue, the distance large and a round Pause button beside it. Time, distance and speed are small below, and at the top right is what is left of the tour. The Dynamic Island shows the arrow and the distance, and so does the small tile in CarPlay and on the Apple Watch. Off the route the tile turns orange with the distance to the route and the compass direction to it, at the destination it turns green with “Destination reached”. The distance is updated at once at 500, 200 and 50 m and at the turn, else every few seconds. There is still no sound and no notification. Without navigation the Live Activity stays as it was.

**On the way:**

- **Not on the route yet:** the start of the tour is marked green, and beside your position it says, for example, “350 m to the route”. You can also join in the middle of the tour; after about 60 m in its direction Wattspur knows where you are.
- **Off the route** (from about 40 m beside the line): your position turns orange, with the distance beside it. A dotted orange line leads as the crow flies to the nearest point of the route still ahead of you, and the info window below says how far it is and in which direction (an arrow turned to your direction of travel, and the compass direction). This is a straight line, not a way: here Wattspur does not know whether a road leads there. With the ways of the tour loaded, the dotted line shows a way instead (see [Way back to the route](#way-back-to-the-route)). There is no sound and no notification. Back on the line it goes on, also after a shortcut. The tour itself stays as it is: Wattspur does not calculate a new route to the destination.
- **Destination reached:** a flag marks the destination and the window names the length of the tour. The recording goes on until you end it.

**Ending:** the **×** in the hint ends only the navigation, after asking; the recording goes on. **Stop** ends the ride as usual. When it is saved, also by an automatic end, the ride remembers its tour, even if you ended the navigation before.

**Limits:** the hints come from the shape of the line only, with loaded ways too. Wattspur names no roads. So some bends get an arrow you do not need, and a flat fork sometimes gets none; the blue line on the map always shows the way. There is no voice and no vibration. With the iPhone locked you see no hints; the recording goes on. If iOS ends Wattspur during the ride, the navigation continues with the recording. Keep your eyes on the road.

## Way back to the route
From iPhone 1.11, for **bicycle tours** only. When you leave the tour, Wattspur can show a way back on the map. For that it needs the ways around the tour, which you load beforehand.

**Loading:** open the tour and tap **Load for the Road**; beside it is about how much that is. If the ways are missing and there is a network, Wattspur also asks at **Navigate**: **Load Ways** starts the navigation at once and loads alongside, **Start Without** leaves it. Nothing is loaded unless you choose it, and never by itself in the background.

**Under way:** off the route, the dotted orange line shows the computed way back. It leads to the place of the remaining route that is best to reach, and may leave out a stretch of the tour for that. If you move more than about 30 m away from it, Wattspur searches again. The credit of the map data is then at the top of the map. Distance and arrow in the info window stay as the crow flies.

**Only arrow and distance**, with the straight line as before, remain when no ways are loaded (never loaded, no network, server unreachable) or Wattspur finds no way. The same holds as long as you have not been on the route yet.

**Storage:** the ways are on this iPhone only, not in iCloud and not in your backup. **Remove Ways** in the tour deletes them. They also go when the tour goes to the trash or is no bicycle tour any more, and after 30 days without use. Very long tours cannot be loaded; the tour then says so.

**Limits:** the way comes from OpenStreetMap data (through OpenFreeMap) and may be wrong or closed. Signs and what you see in front of you come first. Wattspur loads the data from tiles.openfreemap.org; the service sees which area you load, see [Privacy](../../PRIVACY.md).

## Curviness and surface
From iPhone and iPad 1.11.1 and Mac 1.13.1.

**Curviness:** the detail of every tour says whether it is **straight**, **curvy** or **very curvy**, with the curves per kilometre. Wattspur counts the tight and gentle curves along the planned line for it, without a network. Under 1 km there is nothing. The limits are the same as for [rides](05-metrics.md#curviness) (straight below 190, very curvy from 270). They come from ridden rides; a planned line is often coarser and may look straighter.

**Surface** (iPhone and iPad, bicycle tours only): with the ways of the tour loaded, a section shows how much is **paved**, **unpaved** and **not specified**, in kilometres and percent. On the iPhone these are the same data as for the [way back to the route](#way-back-to-the-route) (**Load for the Road**); on the iPad the button is **Load Ways**. It is an estimate from OpenStreetMap: cobblestones count as paved, and where a cycle path runs close beside a road Wattspur may pick the wrong one. The Mac has no surface.

## Slope and position
From Mac 1.11.1 and iPhone/iPad 1.7.1, as are the switch to the tab **Tours** after an import and the map styles on the Mac.

**Colours by slope:** line and elevation profile show how steep it is. The legend names the steps in percent:

| Colour | Slope |
|---|---|
| Blue | downhill, steeper than −3 % |
| Green | flat, −3 to 3 % |
| Yellow | 3 to 6 % |
| Orange | 6 to 10 % |
| Red | 10 to 15 % |
| Purple | 15 % and more |

Wattspur smooths the heights and works out the slope over 100 m, so an inaccurate height makes no colourful spikes. The button with the curve at the top left of the map switches the colours off and on; switched off, the line is blue. Without heights in the file there are no colours.

**Looking at a spot:** profile and map show the same place, with kilometre, altitude and slope.

- **On the Mac:** move the pointer over the profile or the route. A click holds the spot, another click or **Esc** lets it go.
- **On the iPhone and iPad:** drag a finger across the profile; the spot goes when you lift it. A tap on the route shows the spot until you tap beside it.

## Planned vs. ridden
Since iPhone 1.9 and Mac 1.12 Wattspur lays a ride over the tour it followed; since iPhone 1.9.1 and Mac 1.12.1 it lies **on the map of the ride**. A ride belongs to a tour when you **navigated** the tour, or when you assign it yourself.

- **Where to find it:** in the **ride** (iPhone, iPad, Mac) the card **Planned vs. Ridden** below the figures and charts; in the **tour** the list of rides below, a tap opens the ride.
- **Map:** the switch **Show the tour on the map** lays the tour wide in blue under your ride, and the places where you left the tour in orange over it. Every map style of the ride works.
- **A ride without a tour:** if you did not navigate the tour, Wattspur suggests the tour that fits the ride (at least 80 % of the ride on the tour, at least half of the tour ridden): **Compare** assigns it. **Another Tour…** lists all tours. **⋯ › Unlink the Tour** assigns the ride to no tour again; **Choose Another Tour…** swaps it.
- **Figures:** distance and ascent of the tour and of the ride side by side, the difference, and how much of the ride was on the tour.
- **Deviations:** one row for each place. **Detour** means you left the tour and came back later, and the ride was longer than the part of the tour. **Shortcut** means the ride was shorter; the row says how much of the tour was left out. **Off the tour** means you were not on the tour at the start or end, or did not come back. A place counts from 100 m.
- **Not ridden:** parts of the tour that no part of the ride came near, for example when you stopped early or the track has a gap.

“On the tour” means at most 30 m from the line. Where a tour runs over itself, Wattspur may match the skipped part wrongly.

## Figures
Wattspur works out distance, ascent and descent itself from the points of the file, the same way on every device. The heights are smoothed and a change counts from 2 m. So the numbers may differ a little from komoot's. A file without heights has no ascent and no elevation profile.

**Share GPX** passes on the original file, for example to a bike computer.

## Trash, iCloud and backup
- Deleted tours stay in the trash for **30 days**: on the Mac in the trash in the sidebar, on the iPhone under **More › Trash** (a swipe to the right brings them back).
- **With iCloud** the tours are the same on Mac, iPhone and iPad. A device with an older version shows no tours; rides keep syncing. Without iCloud the tours stay on the device.
- A library **backup** keeps the tours. An older backup without tours still restores. A restore replaces the whole library, so tours added after the backup are gone too.

---
Next: [Contents](README.md)
