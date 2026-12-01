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

### Test: converter inside the app
Only in builds from TestFlight, from iPhone and iPad 1.8.1, and only if you turn it on: **More › Test Tools › Google Routes via mapstogpx.com** (on the iPad under **Settings**). Then:

1. Share the route from Google Maps to **Wattspur**. Nothing comes during a recording: open Wattspur again afterwards. The link waits for at most an hour.
2. The link from the Google Maps app does not hold the route details. Wattspur therefore opens it at **Google Maps** first (from 1.8.2). If Google asks about cookies, you choose; the buttons are further down the page. Once Google shows the route, it goes on by itself after a moment. If the page gets stuck, **Load Again** helps; **Skip to Converter** leaves the step out.
3. Wattspur shows the page **mapstogpx.com** and has put the matching link on the clipboard.
4. Paste the link on the page and start the conversion. The page is not made for phones: if you do not see the button, swipe sideways.
5. Wattspur imports the GPX file the page offers. Choose the type when Wattspur asks; the tour is under **Tours**.

Wattspur fills in nothing on either page and taps nothing there. They belong to others, may show ads and can change or fail at any time; see [Privacy](../../PRIVACY.md). Switched off, the way above applies again.

Good to know:
- Google and the converter receive your link, and so your route. Both have terms and privacy rules of their own. Whether you may use a route this way also depends on Google's terms.
- The line can differ from the way Google showed. If you chose another route than the suggested one in the app, compare it with care.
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
- **Detail:** the map with the line and the elevation profile over its lower edge, below it distance, ascent, descent, altitude, type, shape, source and when you imported it. **Navigate** starts the ride along the tour (from 1.8, see [Navigating](#navigating)). **Planned vs. Ridden** stays empty for now.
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

**On the way:**

- **Not on the route yet:** the start of the tour is marked green, and beside your position it says, for example, “350 m to the route”. You can also join in the middle of the tour; after about 60 m in its direction Wattspur knows where you are.
- **Off the route** (from about 40 m beside the line): your position turns orange, with the distance beside it. There is no sound and no notification. Back on the line it goes on, also after a shortcut. Wattspur does not calculate a new route.
- **Destination reached:** a flag marks the destination and the window names the length of the tour. The recording goes on until you end it.

**Ending:** the **×** in the hint ends only the navigation, after asking; the recording goes on. **Stop** ends the ride as usual. When it is saved, also by an automatic end, the ride remembers its tour, even if you ended the navigation before.

**Limits:** the hints come from the shape of the line only. Wattspur knows no roads and names none. So some bends get an arrow you do not need, and a flat fork sometimes gets none; the blue line on the map always shows the way. There is no voice and no vibration. With the iPhone locked you see no hints; the recording goes on. If iOS ends Wattspur during the ride, the navigation continues with the recording. Keep your eyes on the road.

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

## Figures
Wattspur works out distance, ascent and descent itself from the points of the file, the same way on every device. The heights are smoothed and a change counts from 2 m. So the numbers may differ a little from komoot's. A file without heights has no ascent and no elevation profile.

**Share GPX** passes on the original file, for example to a bike computer.

## Trash, iCloud and backup
- Deleted tours stay in the trash for **30 days**: on the Mac in the trash in the sidebar, on the iPhone under **More › Trash** (a swipe to the right brings them back).
- **With iCloud** the tours are the same on Mac, iPhone and iPad. A device with an older version shows no tours; rides keep syncing. Without iCloud the tours stay on the device.
- A library **backup** keeps the tours. An older backup without tours still restores. A restore replaces the whole library, so tours added after the backup are gone too.

---
Next: [Contents](README.md)
