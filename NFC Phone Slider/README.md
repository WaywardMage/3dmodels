# NFC slider phone stand (Pixel 6a, landscape)

A landscape desk stand with a 3-position slider behind the phone. The slider is printed in place inside the cradle, so the two are one part: it can't fall out, pop forward or twist. It carries two 25 mm NFC tags in threaded pockets, each closed by a coin-screw cap, so you can swap tags any time:

| Thumb tab | Tag over the antenna | Tasker   |
|-----------|----------------------|----------|
| Left      | OFF tag              | stop task  |
| Center    | none                 | nothing    |
| Right     | ON tag               | start task |

ON and OFF are momentary. Slide the tab to an end (the slot ends are hard stops), hold it there until the task fires (under a second), and let go. Two rubber bands pull the slider back to center, so a tag is never left sitting on the antenna. A parked tag would fire again every time the screen wakes or unlocks.

Files:
- `nfc_slider_stand.scad`: the parametric source.
- `nfc_slider_print.3mf`: a Bambu Studio project with three plates. Every part is its own object.
  - **Plate 1:** the cradle with its slider printed inside it, two caps, and the desk stand.
  - **Plate 2:** two OontZ Angle 3 speaker brackets and two crossbars for travel (see [Travel stand](#travel-stand-oontz-angle-3)).
  - **Plate 3:** a wall mount, its hinged front frame and two thumb knobs (see [Wall mount](#wall-mount)).
- `bambu_project_settings.config`: printer and filament settings that `build_3mf.py` embeds (Bambu A1, PLA). Bambu Studio needs settings to slice the plates. Replace this file with one saved from your own printer if yours differs.
- `build_3mf.py`: rebuilds the 3MF.
- `print_plate.stl`: the same layout as one merged mesh.
- `cradle.stl` (cradle and slider together), `cap.stl`, `stand.stl`, `oontz.stl`, `oontz_bar.stl`, `wall.stl`, `wall_frame.stl`, `knob.stl`: the parts, one file each.
- `preview_*.png`: rendered previews.

## 1. Calibrate before printing (important)

The slider only works if the tags pass directly over the phone's NFC antenna, and if the parked tag sits far enough away that it doesn't read.

1. Turn the screen on and unlock the phone. Slowly slide one tag across the back of the phone to find where it triggers most reliably. On the Pixel 6a this is in the upper middle of the back, just below the camera bar.
2. Measure from the **top edge** of the phone (camera end) to the center of that spot, and enter it as `nfc_from_top`. If the spot is off the centerline, enter the offset as `nfc_side_offset` (positive = toward the power-button side).
3. With the tag on that spot, slide it along the phone's length until it stops triggering. Lock and unlock between tries, because a tag already in the field won't re-fire. Set `stop_pitch` to that distance plus about 10 mm. The default is 40.
4. If you use a case, put the phone in it and measure `phone_l / phone_w / phone_t`.
5. The bands use integral hooks (`band_anchor = "hook"`), with nothing sticking out to break. This is the only version that's maintained now; the older `"pin"` version (round posts) is still in the source but isn't updated or checked. Each end of the cradle's top strip has a slot cut down into the top edge that leans toward the center as it goes down. The band's pull toward the center drives it to the bottom of the slot, under the overhanging outer lip. The slider's stem has a notch on each side; in this version the stem is 3 mm wider, so the notches still leave its full 10 mm of plastic. Each band wraps the plate from its slot to the stem: one strand runs across the front of the strip, the other across the back.
6. Measure your rubber bands. Lay one flat and measure it end to end, then set `band_flat` (default 72 mm). OpenSCAD echoes the ideal range (`BANDS: ... ideal band_flat 67-71 mm`) and how far the bands stretch. Any band in or near that range works.
7. Measure your tags' thickness and set `tag_t` (default 1.0 mm, typical for PVC coin tags). The pocket, the slider height and the channel all follow it. Thin sticker tags (about 0.1-0.3 mm) will rattle at the default; either set `tag_t` to match or put the sticker on a thin card.

Then regenerate the parts and the 3MF:

```
python build_3mf.py -D nfc_from_top=48 -D stop_pitch=40
```

This renders each part STL, then writes `nfc_slider_print.3mf`. A build with `-o other.3mf` renders its parts in a temporary folder, so it doesn't overwrite the default STLs. Any `-D` overrides go to OpenSCAD; editing the defaults in the `.scad` works too. Set `bed_x`/`bed_y` if your bed isn't 256 × 256 mm. To render a single part, use `openscad -D 'part="cap"' -o cap.stl nfc_slider_stand.scad` (parts: `cradle`, `cap`, `stand`, `oontz`, `oontz_bar`, `wall`, `wall_frame`, `knob`, `print`, `print_oontz`, `print_wall`; `slider` alone, `section`, `wall_check`, `frame_check`, `fit_check` and `swing_check` are for checking).

OpenSCAD echoes the dimensions, the antenna position and the plate layout, and it stops with an error if the parameters conflict or the parts don't fit the bed.

## 2. Print

Open `nfc_slider_print.3mf` in Bambu Studio (or any slicer). The cradle (with its slider), stand, cap 1 and cap 2 come in as separate objects, already laid out and in print orientation. To reprint only some parts, delete the others or turn them off. None of the parts needs supports or a print pause. Use PLA or PETG with 0.2 mm layers.

- **Caps:** print with the slot side up. If they bind, raise `thr_cl` (default 0.25 mm) and reprint just the caps. If your printer runs tight, scaling the caps to 99% in the slicer also works.
- **Cradle and slider:** print together, back-face down, with the slider inside its channel just short of the ON position (`print_back`, 6 mm), so the stem has a wide gap at the slot's end instead of a tight one. The slider's edges are a shallow hexagon in matching grooves, with 0.4 mm of clearance (`slide_cl`) on every face. Every gap is vertical or at 45°, so nothing prints in mid-air and no supports are needed. Print **without a brim** and keep the slicer's elephant-foot compensation on (Bambu's default), so the first layer doesn't bridge the gap. When the print is done, hold the cradle and push the tab firmly toward OFF to break the slider free; it should then slide easily. If it stays stuck, reprint with `slide_cl` at 0.5.
- **Stand:** prints base down.
- **Upgrading from an earlier print:** reprint only the **cradle** (it now includes the slider). Reuse your caps, tags and bands. The desk stand and OontZ brackets gained a shallow groove behind the slider so it slides freely; your old ones still work.

## 3. Load the tags

Drop a tag into each pocket. Screw a cap in with a coin until it sits flush (US quarter or nickel; the slot is 2 mm wide). With the tab **up** and the pockets facing you, the pocket **farther from the tab** is the **ON** tag and the pocket **under/near the tab** is the **OFF** tag. Each tag sits behind 2 mm of cap plus about 0.4 mm of air.

## 4. Assemble

The slider is already in the cradle. Set the cradle into the stand. Then drop the phone in from the front, screen forward and camera end on the **left**, so it sits on the bottom ledge between the two end stops. Push it against the left end stop. That stop is what keeps the antenna aligned with the slider. It runs the full height of the phone, because it also ties the cradle together across the channel; the slider passes behind it at OFF. The right end stop keeps the phone from sliding out. It's only 18 mm tall, so the USB-C port above it stays clear for a cable.

**Fit the bands.** For each band:
1. Stretch it over the thumb tab and slide it down the stem.
2. Pull its free end out toward one end of the cradle, with one strand in front of the strip and one behind it.
3. Drop the end down into that end's slot from the top edge.
4. Seat the band in the stem notch on the side *away* from that slot: the left band in the right-hand notch, and the right band in the left-hand notch. At center both bands should be just snug. Slide the tab to each end and let go: it should come back to within a few mm of center.

In the OFF position, the left end of the slider sticks out about 45 mm past the left end of the cradle. That's expected. A smaller `stop_pitch` shortens it.

## Travel stand (OontZ Angle 3)

On a trip, the speaker itself is the stand. The cradle leans against the speaker's **plain back face** and faces away from it, so the speaker plays into the room. The Angle 3's stereo drivers are on the other sloped face, and its bass radiator fires down out of the bottom face, so neither is covered.

- **Print:** plate 2 (two brackets and two crossbars, about 1 h 15 min and 36 g). Print plate 1 without the desk stand for the rest.
- **Brackets:** each one is a thin skin that lies on the back face. A hook wraps all the way over the rounded top ridge and 6 mm down the driver face (`hook_lip`), so the bracket can't lift off. The lip covers only the very top edge of the grille. A small foot on the table seats the cradle's bottom ledge, the way the desk stand does. The speaker's bottom isn't flat, so it doesn't sit on the table: each bracket has a base with a pad under each bottom edge, raising the speaker 10 mm (`oontz_lift`). The middle of the base is open, so the bass radiator still has room to breathe. Two crossbars run through holes in both bases and lock the brackets into one rigid frame that sits flat on the table.
- **Fit:** push the crossbars' narrow ends through the square holes in one bracket until they stop at the shoulders, then add the other bracket. The fit is snug; a drop of glue makes the frame permanent. Slide the speaker into the frame from the end *without* the buttons. Then set the cradle's ledge into the two feet and lean it back.
- **Measure your speaker first.** The defaults come from retail listings, which disagree. Set `oontz_base` (width of the bottom face) and `oontz_h` (height to the ridge), and `oontz_r` (corner radius) if needed. The lean angle follows from these; OpenSCAD echoes it (about 61°, against 68° on the desk stand).
- **Preview:** `openscad -D 'part="assembly"' -D 'stand_type="oontz"' nfc_slider_stand.scad`, or see `preview_oontz_side.png`.

## Wall mount

Two parts: a **mount** that screws flat to the wall, and a **front frame** hinged to the mount along the bottom, which closes over the phone and is held shut by two thumb screws at the top. The frame is what makes it safe overhead: on a vertical wall nothing else holds the phone or the cradle in. (The desk stand gets away without it because the phone leans back.) No tools are needed to take the cradle out: undo the two knobs, swing the frame down and lift the cradle off.

- **Mount.** It holds the cradle upright, 9 mm off the wall (`wall_gap`), and touches the cradle's back only along a strip at the bottom (below the slider channel) and on two pads behind the top corners (beside the stem's travel, below the band strands). Everywhere else there's at least 4 mm of air behind the cradle, so the slider, the stem and the back band strands run free. The cradle sits on a seat under its bottom ledge, between low end cheeks. Nothing on the mount is in front of the cradle, so the cradle goes straight in from the front with the phone already in it.
- **Front frame.** Its window is 3 mm smaller than the phone all round (`fr_overlap`), so its lip covers the edge of the screen (the bezel) on all four sides, 1 mm in front of the glass. It also sits in front of the cradle's bottom ledge and both end stops, and two small blocks on its back reach in front of the cradle's top corners. With the frame on, neither the phone nor the cradle can move more than about 1 mm. The top bar stays below the thumb tab, which still sticks up above it, and the frame is cut back over the USB-C plug. The cradle's OFF/ON labels end up behind the top bar, so the frame has its own.
- **Hinge.** Seven knuckles along the bottom (`hinge_n`): four on the mount, including both ends, and three on the frame. The pin is a 176 mm length of 1.75 mm filament. The barrel stays below the seat's top, so it doesn't get in the cradle's way. Opened, the frame swings forward and down and hangs from the hinge.
- **Thumb screws.** One at each top corner: an M3 × 16 mm socket-head screw locked into a printed knob, threading into an M3 nut in the mount's arm. The nut drops into a slot from the top of the arm and stays there. The screw slides freely through the frame and the arm, so it only takes about five turns to tighten. Finger-tight is enough.
- The left arm starts above the slider, so at OFF the slider slides out the left end between the cheek and the arm. The right arm is above the USB-C plug.

- **Print:** plate 3 has the mount standing on its bottom as it hangs, the frame face down, and two knobs. No supports. For the rest, print plate 1 without the desk stand. The cradle, slider and caps are the same as for the desk stand.
- **Hardware:** two M3 × 16 socket-head screws, four M3 nuts, and about 18 cm of 1.75 mm filament for the hinge pin.
- **Mount:** two #8 or 4 mm countersunk wood screws, 60 mm apart, through the wall plate. Use drywall anchors unless you hit a stud. Level it first.
- **Knobs (once):** push an M3 × 16 screw down through the knob's top until its head sits in the counterbore, then thread a nut onto it from below and tighten it up into the hex pocket with a hex key. That locks the screw to the knob.
- **Hinge (once):** drop an M3 nut into the slot in the top of each arm. Line up the frame's knuckles between the mount's, straighten about 18 cm of filament and push it in from the right end until it stops at the blind left end. Trim it about 1 mm proud, then melt that end into a small mushroom with a soldering iron or lighter (or add a drop of glue) so it can't work out.
- **Put the cradle in:** with the frame hanging open, put the phone in the cradle, set the cradle's ledge on the seat and push it back against the pads. Swing the frame up and turn the two knobs finger-tight. Don't leave the cradle on the mount with the frame open: nothing holds it in, so keep a hand on it.
- **Take it out (for travel):** support the cradle, undo the two knobs and let the frame swing down, then lift the cradle out. Screw the knobs back into the empty mount so they don't get lost. The power button is on the phone's top edge, behind the top bar, so double-tap the screen to wake the phone.
- **Preview:** `openscad -D 'part="assembly"' -D 'stand_type="wall"' nfc_slider_stand.scad`, or see `preview_wall_assembly.png`, `preview_wall_side.png` (slider at OFF), `preview_wall_open.png` (frame hanging open), `preview_wall_frame.png` (the frame's back, as printed) and `preview_wall_mount.png` (plate 3); `wall_open` swings the frame in the preview. Four checks must render empty: `wall_check` (mount vs the cradle, the phone and everything that moves, plus the cradle's way in from the front), `frame_check` (frame vs the same, plus the front band strands and the thumb tab with room for a thumb), `fit_check` (mount vs frame) and `swing_check` (the frame swinging open, at angles from 1° to 190°, vs the mount, the cradle, the phone and the bands).
- `wall_tilt` (default 90) tilts the cradle back instead, with the mount still flat on the wall. Raise `wall_gap` if you do. Keep the frame either way.

## 5. Tasker notes

- Android only reads NFC with the screen **on**, and normally only when unlocked. Slide the tab with the phone awake.
- A tag fires once when it enters the field. It doesn't fire continuously while it stays there, but it fires again every time the screen wakes or unlocks. The return bands exist to prevent that.
- **Guard against overshoot.** If you let go hard, the slider can coast past center far enough that the other tag briefly reads, for example an OFF right after an ON. A cooldown at the top of both tasks ignores any tag read within 3 seconds of the last one:
  ```
  A1: If [ %TIMES - %NfcLast < 3 ]
  A2:   Stop
  A3: End If
  A4: Variable Set  %NfcLast  To %TIMES
  ```
  `%NfcLast` has a capital letter, so it's a global variable and persists between runs. If overshoot happens often, use a slightly shorter band.
- Profile: *Event → Net → NFC Tag*, filter on each tag's ID (or the text you wrote to it). Map the ON tag to your start task and the OFF tag to a stop task.

## Tuning knobs

| Parameter | What it does |
|-----------|--------------|
| `thr_cl` | Cap thread clearance. Raise it if the caps bind; lower it if they're loose. |
| `cap_h`, `coin_w` | Cap thickness (plastic between the tag and the phone) and coin slot width |
| `slide_cl` | Print-in-place clearance between the slider and the cradle (default 0.4; raise to 0.5 if the slider fuses) |
| `hex_c` | Size of the 45° chamfers on the slider's edges, which the grooves overlap to hold it in |
| `rail_w`, `rail_h`, `rail_gap` | The rail behind the stem: width, height from the cradle back, and clearance under the stem's bridge |
| `relief` | Depth of the groove in the stands behind the slider |
| `band_flat` | Measured band length. Must fall in the echoed ideal range. |
| `band_anchor` | `"hook"` (maintained) or `"pin"` (old, not updated) |
| `hook_gap`, `hook_depth`, `hook_slant` | Hook slot width (band thickness + clearance), depth from the top edge, and inward lean |
| `mast_notch` | Depth of the band notches in the slider's stem (hook version) |
| `band_r`, `band_zone`, `band_head` | Pin and peg waist radius (default 3 mm; the posts print upright, so thicker is much stronger), waist height, and head flare |
| `above_extra` | Extra height for the strip above the phone (default 0: it is sized to fit the label row and the band row) |
| `label_h` | Height of the OFF/ON label row |
| `tilt` | Stand angle (default 68°) |
| `tag_t` | Measured tag thickness |
| `bed_x`, `bed_y`, `bed_gap` | Build plate size and part spacing for the print layout |
| `oontz_base`, `oontz_h`, `oontz_r` | OontZ speaker: bottom-face width, height to the ridge, corner radius |
| `clip_t`, `clip_w`, `clip_cl` | Speaker bracket skin thickness, width, and clearance to the speaker |
| `hook_lip`, `foot_t` | How far (mm) the bracket hook reaches down the driver face past the ridge, and the plastic under the cradle's corner |
| `oontz_lift`, `pad_w`, `strap_t` | How high the speaker sits on the bracket pads, pad length, and the ground strap between the pads |
| `bar_w`, `bar_h`, `bar_mid`, `bar_cl` | Crossbar tenon section, middle width (the shoulders), and tenon clearance |
| `wall_gap`, `wall_tilt` | Wall mount: wall to the cradle back (default 9 mm), and the cradle's angle (90 = upright) |
| `wall_plate_t`, `wall_foot`, `wall_cheek_t`, `wall_cheek_y` | Wall plate thickness, plastic under the cradle (the hinge fits in it), end-cheek / arm thickness (the arms take the nuts) and cheek height |
| `fr_overlap`, `fr_skin`, `fr_chamfer`, `fr_r` | Front frame: how far its lip covers the screen edge, its thinnest spot (in front of the ledge), the 45° chamfer round the window, and the window's corner radius |
| `hinge_r`, `hinge_flat`, `hinge_n`, `hinge_gap`, `hinge_pin` | Hinge: barrel radius, how much it's flattened to print, knuckle count (odd), gap between knuckles, pin hole |
| `fr_hole`, `w_hole`, `nut_af`, `nut_h`, `nut_cl`, `nut_wall` | Thumb screws: clearance holes in the frame and the arm, M3 nut size, its clearance, and the plastic in front of it |
| `knob_d`, `knob_h`, `knob_screw`, `scr_head_d`, `scr_head_h` | Thumb knob size, screw length, and the screw head it takes |
| `screw_d`, `screw_head`, `screw_x` | Wall screw hole, countersink diameter, and spacing (± X) |
