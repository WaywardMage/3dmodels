# NFC slider phone stand (Pixel 6a, landscape)

A landscape desk stand with a 3-position slider behind the phone. The slider carries two 25 mm NFC tags in threaded pockets, each closed by a coin-screw cap, so you can swap tags any time:

| Thumb tab | Tag over the antenna | Tasker   |
|-----------|----------------------|----------|
| Left      | OFF tag              | stop task  |
| Center    | none                 | nothing    |
| Right     | ON tag               | start task |

ON and OFF are momentary. Slide the tab to an end (the slot ends are hard stops), let the tag read, then slide it back to center. There are no detents.

Files:
- `nfc_slider_stand.scad`: the parametric source.
- `nfc_slider_print.3mf`: every part laid out on one plate, each as its own object.
- `build_3mf.py`: rebuilds the 3MF.
- `print_plate.stl`: the same layout as one merged mesh.
- `cradle.stl`, `slider.stl`, `cap.stl`, `stand.stl`: the parts, one file each.
- `preview_*.png`: rendered previews.

## 1. Calibrate before printing (important)

The slider only works if the tags pass directly over the phone's NFC antenna, and if the parked tag sits far enough away that it doesn't read.

1. Turn the screen on and unlock the phone. Slowly slide one tag across the back of the phone to find where it triggers most reliably. On the Pixel 6a this is in the upper middle of the back, just below the camera bar.
2. Measure from the **top edge** of the phone (camera end) to the center of that spot, and enter it as `nfc_from_top`. If the spot is off the centerline, enter the offset as `nfc_side_offset` (positive = toward the power-button side).
3. With the tag on that spot, slide it along the phone's length until it stops triggering. Lock and unlock between tries, because a tag already in the field won't re-fire. Set `stop_pitch` to that distance plus about 10 mm. The default is 40.
4. If you use a case, put the phone in it and measure `phone_l / phone_w / phone_t`.
5. Measure your tags' thickness and set `tag_t` (default 1.0 mm, typical for PVC coin tags). The pocket, the slider height and the channel all follow it. Thin sticker tags (about 0.1-0.3 mm) will rattle at the default; either set `tag_t` to match or put the sticker on a thin card.

Then regenerate the parts and the 3MF:

```
python build_3mf.py -D nfc_from_top=48 -D stop_pitch=40
```

This renders each part STL, then writes `nfc_slider_print.3mf`. Any `-D` overrides go to OpenSCAD; editing the defaults in the `.scad` works too. Set `bed_x`/`bed_y` if your bed isn't 256 × 256 mm. To render a single part, use `openscad -D 'part="slider"' -o slider.stl nfc_slider_stand.scad` (parts: `cradle`, `slider`, `cap`, `stand`, `print`).

OpenSCAD echoes the dimensions, the antenna position and the plate layout, and it stops with an error if the parameters conflict or the parts don't fit the bed.

## 2. Print

Open `nfc_slider_print.3mf` in Bambu Studio (or any slicer). The cradle, stand, slider, cap 1 and cap 2 come in as separate objects, already laid out and in print orientation. To reprint only some parts, delete the others or turn them off. None of the parts needs supports or a print pause. Use PLA or PETG with 0.2 mm layers.

- **Caps:** print with the slot side up. If they bind, raise `thr_cl` (default 0.25 mm) and reprint just the caps. If your printer runs tight, scaling the caps to 99% in the slicer also works.
- **Slider:** prints with the tag pockets facing up.
- **Cradle:** prints back-face down.
- **Stand:** prints base down.

## 3. Load the tags

Drop a tag into each pocket. Screw a cap in with a coin until it sits flush (US quarter or nickel; the slot is 2 mm wide). With the tab **up** and the pockets facing you, the pocket **farther from the tab** is the **ON** tag and the pocket **under/near the tab** is the **OFF** tag. Each tag sits behind 2 mm of cap plus about 0.65 mm of air.

## 4. Assemble

Drop the slider straight into the channel from the front, with the caps facing forward and the stem in the slot. The phone holds it in, and the stand's tilt keeps it seated when the phone is out. Set the cradle into the stand. Then drop the phone in from the front, screen forward and camera end on the **left**, so it sits on the bottom ledge between the two end stops. Push it against the left end stop. That stop is what keeps the antenna aligned with the slider. The right end stop keeps the phone from sliding out. It's only 18 mm tall, so the USB-C port above it stays clear for a cable.

In the OFF position, the left end of the slider sticks out about 45 mm past the left end of the cradle. That's expected. A smaller `stop_pitch` shortens it.

## 5. Tasker notes

- Android only reads NFC with the screen **on**, and normally only when unlocked. Slide the tab with the phone awake.
- A tag fires once when it enters the field. Leaving the slider on ON doesn't re-trigger the tag, so the task won't restart over and over.
- Profile: *Event → Net → NFC Tag*, filter on each tag's ID (or the text you wrote to it). Map the ON tag to your start task and the OFF tag to a stop task.

## Tuning knobs

| Parameter | What it does |
|-----------|--------------|
| `thr_cl` | Cap thread clearance. Raise it if the caps bind; lower it if they're loose. |
| `cap_h`, `coin_w` | Cap thickness (plastic between the tag and the phone) and coin slot width |
| `slide_cl` | Slider looseness |
| `tilt` | Stand angle (default 68°) |
| `tag_t` | Measured tag thickness |
| `bed_x`, `bed_y`, `bed_gap` | Build plate size and part spacing for the print layout |
