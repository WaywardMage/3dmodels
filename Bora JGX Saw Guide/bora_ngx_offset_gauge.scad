// Bora NGX 1-1/8 in offset gauge -- end-on profile extruded along the rail.
// All measured rail dimensions are in mm.

$fn = 32;
inch = 25.4;

// Measured Bora NGX rail dimensions.
t_track_depth = 6.75;          // rail top to T-track floor
rail_height = 15.55;           // rail top to table-side floor
track_center_to_right_edge = 8; // horizontal: slot center to rail's right edge
upper_lip_thickness = 1.25;    // thickness of rail material retaining A

// A: rectangular bolt that slides through the measured 11.8 x 5.0 mm opening.
// Leave 0.15 mm clearance at each side and 0.30 mm vertically for printing.
a_width = 6.00;
a_height = 4.70;
a_corner_radius = 0.80;

// B: connector passing through the T-slot and over the guide.
// Confirm the slot-mouth width before the final print; 6.0 mm is a first-fit
// value only, intentionally separate from the measured rail dimensions above.
slot_mouth_width = 6.00;
b_wall = 3.00;
b_top_thickness = 3.50;

// C: the table-level alignment tab.
tab_length = 1.125 * inch;     // exact 28.575 mm from rail edge to its tip
tab_thickness = 3.50;
extrusion_length = 35;         // railwise extrusion length; adjust as needed
show_profile = false;          // true = inspect/export the 2D end-on profile

// Derived locations, with table level at Z = 0.
track_floor_z = rail_height - t_track_depth;  // 8.80 mm above C/table level
lip_underside_z = rail_height - upper_lip_thickness;
rail_right_x = track_center_to_right_edge;
right_leg_left_x = rail_right_x;
neck_left_x = -slot_mouth_width / 2;
neck_bottom_z = track_floor_z + 0.12 + a_height - 0.30;

module rounded_rectangle(width, height, radius) {
    offset(r = radius)
        offset(delta = -radius)
            square([width, height]);
}

// The complete 2D end-on profile.
module gauge_profile() {
    union() {
        // A: rounded, solid key captured below the 1.25 mm upper lips.
        translate([-a_width / 2, track_floor_z + 0.12])
            rounded_rectangle(a_width, a_height, a_corner_radius);

        // B: a narrow neck through the mouth, then over the guide and down
        // outside its right edge. The lip clearance remains around A.
        translate([neck_left_x, neck_bottom_z])
            square([slot_mouth_width, rail_height + b_top_thickness - neck_bottom_z]);
        translate([neck_left_x, rail_height])
            square([rail_right_x + b_wall - neck_left_x, b_top_thickness]);
        translate([right_leg_left_x, 0])
            square([b_wall, rail_height + b_top_thickness]);

        // C: the flat 1-1/8 in alignment tab begins at the rail's right edge.
        translate([rail_right_x, 0])
            square([tab_length, tab_thickness]);
    }
}

// Extrude the one profile in the rail direction.
if (show_profile)
    gauge_profile();
else
    rotate([90, 0, 0])
        linear_extrude(height = extrusion_length, center = true)
            gauge_profile();
