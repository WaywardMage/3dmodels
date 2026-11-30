# KLVX WSR-88D snap-together display model

This is a simplified FDM model of the KLVX-style WSR-88D installation, designed around a 180 mm (7.1 in) assembled height. It preserves the characteristic 100 ft open truss tower, oversized spherical radome, and center-fed dish while thickening the tower members enough to print reliably with a 0.4 mm nozzle.

The tower uses five triangular-chevron structural bays and a shallow four-sided taper from a 42 mm base footprint to a 36 mm upper frame. Each framed bay has two braces rising from its lower corners to the midpoint of the upper chord, matching the KLVX photographs. Six human-scaled switchback stair flights alternate 3.5 mm left and right; five widened intermediate landings bridge the alternating flight positions.

The two radome halves carry a shallow projected truncated-icosahedron pattern: twelve pentagons and twenty hexagons, like a soccer ball. The default grooves are 0.65 mm wide by 0.25 mm deep. Set `show_radome_panels=false` for a smooth radome or adjust the two groove parameters near the top of the OpenSCAD source.

## Parts

- 2 × `panel_long.stl`
- 2 × `panel_short.stl`
- 1 × `base.stl`
- 1 × `top_platform.stl`
- 1 × `radome_lower.stl`
- 1 × `radome_upper.stl`
- 1 × `dish.stl`
- 6 × `stair_flight.stl`
- 5 × `stair_landing.stl`

## OpenSCAD print-layout option

Set `PRINT_READY_LAYOUT = true` near the top of `klvx_nexrad.scad` to display every required copy in its intended print orientation. This overrides the `PART` selector and includes the display base, two long walls, two short walls, both tower platforms, both radome halves, the dish, six stair flights, and five landings. Their XY footprints are separated in three staging rows. Use your slicer's auto-arrange function to fit the parts to your printer's actual build plate.

Alternatively, leave the switch false and set `PART = "print_layout"` for the same result.

Set `PREASSEMBLED_STAIRS = true` to replace the six loose flights and five landings in the print layout with one complete staircase rotated onto its side. You can also export it directly with `PART = "staircase_complete"`. This greatly simplifies tower assembly, but it has a smaller bed-contact area and more horizontal rail/landing features; use a brim and organic/tree support touching the build plate. Leave the option false for the most reliable print.

The print layout uses the foldable staircase by default (`FOLDABLE_STAIRS = true`). This overrides `PREASSEMBLED_STAIRS`; export it directly with `PART = "staircase_foldable"`. Ten 0.45 mm flexure hinges keep all six flights and five landings attached. Print this version in PETG at 0.15 mm layers with 100% cooling after the first layers, then gently flex each joint, fold alternate flights in opposite directions, level the landings, and lock the final angles with medium CA glue. Do not use brittle PLA for this option. The flat chain is about 190 mm long. Set `FOLDABLE_STAIRS = false` to return to the loose-parts layout.

For separate stair assembly, every flight has a 2.4 × 2.0 mm tongue at both ends. Each landing has four open edge sockets so the same STL works at every alternating level. Insert the two adjoining flight tongues into diagonally opposite sockets, verify that both guardrails face upward, then secure with a small drop of medium CA glue. The sockets include the global 0.25 mm-per-side clearance.
- 1 × `display_base.stl`

The four tower panels print flat. The radome halves print with their equatorial rims on the bed. The dish should print upright as supplied; a brim is useful.

## Suggested print settings

- 0.4 mm nozzle, 0.20 mm layers
- 3 walls, 4 top/bottom layers
- 15–20% infill
- PLA or PETG
- No supports for tower, platforms, or radome halves
- Optional build-plate-only support for the tilted dish

## Printability notes

- Print both wall types flat. The 2.4 mm chords and braces are sized for a 0.4 mm nozzle.
- Print six stair flights tread-side down as exported. Their 0.8 mm posts and short guardrail bridges are intended for two extrusion lines and support-free bridging.
- Print both radome halves with the equatorial rim on the bed and use a 5 mm brim. The 1.2 mm shell retains about 0.95 mm beneath the panel grooves.
- The dish is the only part that should need build-plate/tree support; use a brim around its pedestal.
- The nominal snap clearance is 0.25 mm per side. Before a full build, print one wall tab and the base, plus the upper platform and lower collar, to verify your printer's dimensional behavior.
- Assemble and glue the stair flights and landings before installing the final tower wall. The stair pieces are too enclosed to position comfortably after all four walls are closed.

## Assembly

1. Seat the structural tower base in the shallow pocket on the blank display plinth. Its sloped faces are intentionally unlettered so labeling can be added in the slicer.
2. Press the two long and two short tower panels into the matching structural-base slots. Long panels face front/back; short panels fit between them on the sides.
3. Assemble the six ladder-deck stair flights inside the tower as a front-to-back switchback. The first rises from the front-bottom to the rear landing and each subsequent flight reverses direction. Glue the five intermediate landing decks at the flight junctions.
4. Press the top platform down over the wall tabs. The shallow circular ring faces upward.
5. Insert the dish pedestal into the center socket.
6. Seat the lower radome collar on the circular platform ring.
7. Press the upper radome onto the lower half. Four flexible arc tabs align the seam while leaving the top removable.

Dry-fit first. If your printer makes the joints too tight, lightly file the tabs or increase `clearance` in the OpenSCAD source from 0.25 to 0.35 mm and re-export.

## Validation renders

The `validation_views` folder contains front, side, top, corrected perspective, exploded, and complete print-bed-layout views. These are generated from the same OpenSCAD source as the exported parts and are included to expose disconnected geometry or incorrect part orientation before slicing.

## Scale basis

The source uses a 53 mm radome to represent the documented 39 ft radome, and sizes the dish to the documented 28 ft reflector. Tower proportions target the approximately 98–100 ft steel tower described for WSR-88D installations. Fine ladders, railings, panel seams, cables, and building details were intentionally omitted at this small display scale.
