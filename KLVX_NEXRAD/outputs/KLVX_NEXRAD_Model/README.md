# KLVX WSR-88D snap-together display model

This is a simplified FDM model of the KLVX-style WSR-88D installation, designed around a 180 mm (7.1 in) assembled height. It preserves the characteristic 100 ft open truss tower, oversized spherical radome, and center-fed dish while thickening the tower members enough to print reliably with a 0.4 mm nozzle.

## Parts

- 2 × `panel_long.stl`
- 2 × `panel_short.stl`
- 1 × `base.stl`
- 1 × `top_platform.stl`
- 1 × `radome_lower.stl`
- 1 × `radome_upper.stl`
- 1 × `dish.stl`
- 2 × `stairs.stl` (left and right stairwell side frames)

The four tower panels print flat. The radome halves print with their equatorial rims on the bed. The dish should print upright as supplied; a brim is useful.

## Suggested print settings

- 0.4 mm nozzle, 0.20 mm layers
- 3 walls, 4 top/bottom layers
- 15–20% infill
- PLA or PETG
- No supports for tower, platforms, or radome halves
- Optional build-plate-only support for the tilted dish

## Assembly

1. Press the two long and two short tower panels into the matching base slots. Long panels face front/back; short panels fit between them on the sides.
2. Insert two copies of the flat staircase side frame into the four central base slots. They sit parallel, with the flights switching through the tower depth and their handrails at the outside edges.
3. Press the top platform down over the wall and staircase-frame tabs. The shallow circular ring faces upward.
4. Insert the dish pedestal into the center socket.
5. Seat the lower radome collar on the circular platform ring.
6. Press the upper radome onto the lower half. Four flexible arc tabs align the seam while leaving the top removable.

Dry-fit first. If your printer makes the joints too tight, lightly file the tabs or increase `clearance` in the OpenSCAD source from 0.25 to 0.35 mm and re-export.

## Validation renders

The `validation_views` folder contains front, side, top, corrected perspective, exploded, and complete print-bed-layout views. These are generated from the same OpenSCAD source as the exported parts and are included to expose disconnected geometry or incorrect part orientation before slicing.

## Scale basis

The source uses a 53 mm radome to represent the documented 39 ft radome, and sizes the dish to the documented 28 ft reflector. Tower proportions target the approximately 98–100 ft steel tower described for WSR-88D installations. Fine ladders, railings, panel seams, cables, and building details were intentionally omitted at this small display scale.
