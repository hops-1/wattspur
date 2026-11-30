# Planned tours

From Mac 1.11 and iPhone/iPad 1.7. A **planned tour** is a route you still want to ride, for example from komoot: the line with heights, without times. It does not count as a ride and shows up in no total. Wattspur cannot navigate yet; that comes with a later version.

![Planned tours on the Mac with map and elevation profile](../images/en/planned-tours.png)

## Getting a tour from komoot
Wattspur does not connect to komoot. You give the app a GPX file:

1. In komoot, open the tour and tap **⋯**.
2. Choose **Download GPX file**.
3. Give the file to Wattspur: on the iPhone and iPad with **Share › Wattspur**, on the Mac by dragging it in.

A **shared link** to a tour is not enough. If you share one to Wattspur on the iPhone or iPad, the app shows these three steps. Files from other planners work the same way.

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
- **Detail:** the map with the line and the elevation profile over its lower edge, below it distance, ascent, descent, altitude, type, shape, source and when you imported it. **Navigate** is already there but works only with a later version. **Planned vs. Ridden** stays empty until then.
- **Share GPX**, **Rename …**, **Move to Trash**, also with a long press on a tour in the list.
- Held sideways, the list and the tour stand side by side, as with the rides.

## On the iPad
The sidebar shows **Planned Tours** after **Rides**: the tours on the left, the chosen tour on the right, as on the iPhone. A narrow window shows the list first. You navigate on the iPhone, with a later version.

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
