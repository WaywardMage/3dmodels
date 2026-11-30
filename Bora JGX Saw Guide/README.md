# BORA NGX Guide Saw-Offset Gauge

![Customizer variable map](bora_ngx_offset_gauge_variables.png)

## The problem this solves

When using a circular saw with a BORA NGX Clamp Edge Guide, the guide must be set back from the intended cut line by the distance between the saw blade and the guide-contact edge of the saw base (the saw's offset). Measuring that setback independently at both ends of a long cut is slow and invites a potentially skewed guide.

This small gauge slides into the NGX T-track and provides a fixed, table-level alignment tab. Place one gauge near each end of the Clamp Edge, put the tip of each tab on the two cut marks, then clamp the edge guide, remove the saw guide offsets and you're ready to make the cut.

The default profile is my personal configuration for my Ryobi P507.  I can't say it'll work for all saws or even all Ryobi saws, so make sure you measure or lookup the value for your particular saw.

Pro tip: I find it helps to get everything roughly aligned the fine tune one side of the edge clamp and then put a spring clamp or trigger clamp on that offset guide tab and that will hold the clamp in place long enough for you to line up the other end and engage the edge guide's main clamp to secure it to the material.

## Compatibility and use

- Designed around the BORA NGX Clamp Edge dimensions in the supplied `.scad` file.
- Print two gauges for normal setup: one at each end of the guide.
- Test-fit one gauge before relying on it for a finished cut. Printer calibration and material affect the T-track fit.
- The gauge establishes guide position only. Verify the actual blade-to-guide offset with a test cut before committing to a project.

## Printing

The model is oriented with `extrusion_length` on the Z axis, ready to slice without rotating it. Print with the broad C-tab standing vertically as supplied.

PETG is a good default for shop durability; PLA also works for a light-duty gauge kept away from heat. Use adequate walls for the narrow B connector. No supports should be required for the default geometry.

## Optional filament-pin pivot hinge

The default configuration creates a compact pivot at the top of B. It separates C and B’s right-hand leg into a movable flap so you can swing the tab out of the saw’s travel path after the guide is clamped.

Print the model as supplied, then assemble the pivot with a 1.75 mm filament offcut about 4 mm longer than `extrusion_length`. The two fixed B ears sit at the Z ends; C’s movable ear fits between them. Insert the filament, trim it close to the outer faces, then carefully heat-mushroom both ends to retain the axle. Disable `use_filament_pivot_hinge` to print the original rigid, one-piece gauge instead.

## Customizer parameters

All dimensions are millimeters.

### Basic settings

| Variable | Default | Description |
| --- | ---: | --- |
| `saw_gauge_tab` | 28.575 | Saw offset from the guide’s right edge to the end of C. Set this to the measured offset for your saw. |
| `saw_gauge_tab_thickness` | 2.00 | Thickness of C. A thicker tab is more durable; a thinner tab is easier to align with a pencil mark. |
| `extrusion_length` | 35 | Z-axis length of the gauge. This determines how much rail length each gauge occupies. |

### Filament-pin pivot hinge

| Variable | Default | Description |
| --- | ---: | --- |
| `use_filament_pivot_hinge` | `true` | Creates the pivoted C flap. Set to `false` for a rigid one-piece gauge. |
| `filament_diameter` | 1.75 | Diameter of the filament used as the axle. |
| `filament_hole_clearance` | 0.45 | Radial clearance added around the filament axle (2.65 mm bore for 1.75 mm filament). |
| `pivot_outer_radius` | 3.50 | Outside radius of the printed pivot ears. |
| `pivot_axial_clearance` | 0.80 | Gap between the fixed and moving ears along Z; provides additional anti-fusion clearance. |
| `pivot_fixed_ear_length` | 5.00 | Z length of each fixed B ear at the two ends of the pivot. |

### BORA NGX rail settings — advanced

These are the measured dimensions of the intended NGX rail. Leave them unchanged unless fitting a different guide or revising the model from new measurements.

| Variable | Default | Description |
| --- | ---: | --- |
| `t_track_depth` | 6.75 | Depth from the rail top to the T-track floor. |
| `rail_height` | 15.55 | Height from the rail top to the table-side floor. |
| `track_center_to_right_edge` | 8.20 | Horizontal distance from the T-track centerline to the right edge of the guide. |
| `upper_lip_thickness` | 1.25 | Thickness of the rail material that retains A in the T-track. |

### T-track key and connector — advanced

| Variable | Default | Description |
| --- | ---: | --- |
| `a_width` | 6.00 | Width of A, the rounded key that slides into the T-track. Keep it no larger than the opening if the gauge must slide in from the rail end. |
| `a_height` | 4.70 | Height of A. Includes clearance below the measured 5 mm slot height. |
| `a_corner_radius` | 0.80 | Corner radius on A; helps it enter and slide smoothly. |
| `slot_mouth_width` | 6.00 | Width of B’s neck through the T-track mouth. Adjust only after a fit test. |
| `b_wall` | 3.00 | Thickness of B’s outer vertical connector. |
| `b_top_thickness` | 3.50 | Thickness of B’s bridge across the top of the guide. |

## Files

- `bora_ngx_offset_gauge.scad` — parametric OpenSCAD source and Customizer settings.
- `bora_ngx_offset_gauge.3mf` — printable model export.
- `bora_ngx_offset_gauge_variables.png` — annotated Customizer-variable map.

## Safety note

This is a setup aid, not a cutting guide or saw guard. Keep hands clear of the blade, clamp the guide securely, and make a test cut after changing any fit or offset parameter.
