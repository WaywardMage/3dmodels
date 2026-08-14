// Bora NGX 1-1/8 in offset gauge -- end-on profile extruded along the rail.
// All measured rail dimensions are in mm.

//$fn = 32;
/* [Basic Settings] */
// Saw offset from the guide’s right edge to the end of C. Set this to the measured offset for your saw. 28.575 is the value for Ryobi P507 (1 1/8" in mm)
saw_guage_tab = 28.575;

// A thicker tab is more durable; a thinner tab is easier to align with a pencil mark.
saw_guage_tab_thickness = 2.00;

// Z-axis length of the gauge. This determines how much rail length each gauge occupies.
extrusion_length = 35;

//show_profile = true;          // true = inspect/export the 2D end-on profile

/* [Edge Guide Settings (Advanced)] */
// Bora NGX rail dimensions.  As long as you're using a BORA NGX edge guide, you shouldn't have to mess with these.

// Depth from the rail top to the T-track floor.
t_track_depth = 6.75;             

// Height from the rail top to the table-side floor
rail_height = 15.55;              

// Horizontal distance from the T-track centerline to the right edge of the guide
track_center_to_right_edge = 8.2; 

// Thickness of the rail material that retains A in the T-track.
upper_lip_thickness = 1.25;       // thickness of rail material retaining A

// A: rectangular "bolt" that slides through the T-track opening.

// Leave 0.15 mm clearance at each side and 0.30 mm vertically for printing.  Set this to be the same as slot_mouth_width if you intent to use the saw guide without disassembling the edge guide.  If you intend to leave the saw guide on all of the time, you can set this to be wider in order to lock the saw guide into the edge guide.

// Width of the rounded key that slides into the T-track. Keep it no larger than the opening if the gauge must slide in from the rail end.
a_width = 6.00;

// Height of A. Includes clearance below the measured 5 mm slot height.
a_height = 4.70;

// Corner radius on A; helps it enter and slide smoothly.
a_corner_radius = 0.80;

// B: connector passing through the T-slot and over the guide.
// Confirm the slot-mouth width before the final print; 6.0 mm is a first-fit
// value only, intentionally separate from the measured rail dimensions above.

// Width of B’s neck through the T-track mouth. Adjust only after a fit test.
slot_mouth_width = 6.00;

// Width of the material between the t-track opening and the side of the edge clamp
b_wall = 3.00;

// Thickness of B’s bridge across the top of the guide
b_top_thickness = 3.50;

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
            square([saw_guage_tab, saw_guage_tab_thickness]);
    }
}

// Extrude the one profile in the rail direction.
//if (show_profile)
//    gauge_profile();
//else
    linear_extrude(height = extrusion_length, center = true)
        gauge_profile();
