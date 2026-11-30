// Bora NGX 1-1/8 in offset gauge -- end-on profile extruded along the rail.
// All measured rail dimensions are in mm.

//$fn = 32;
/* [Basic Settings] */
// Saw offset from the guide’s right edge to the end of C. Set this to the measured offset for your saw. 28.575 is the value for Ryobi P507 (1 1/8" in mm)
saw_guage_tab = 28.575;

// A thicker tab is more durable; a thinner tab is easier to align with a pencil mark.
saw_guage_tab_thickness = 2.00;

// Z-axis length of the gauge. This determines how much rail length each gauge occupies.
// With the filament hinge enabled, this must be at least 17.6 mm: two 5 mm
// fixed ears + two 0.80 mm gaps + one 6 mm movable center ear. A shorter
// hinged model intentionally renders nothing and reports an OpenSCAD error.
// The rigid (no-hinge) model may use any practical extrusion length.
extrusion_length = 35;

show_profile = false;           // true = inspect/export the 2D end-on profile
// Preview only: set to 180 to inspect C folded over B. Leave at 0 for export.
hinge_preview_angle = 0;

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

/* [Filament-Pin Pivot Hinge] */
// Adds a compact, non-flexing pivot at the top of B. Use a piece of filament
// as the axle; heat-mushroom its ends after assembly to retain it.
// Hinge geometry requires extrusion_length >= 17.6 mm with the default values.
use_filament_pivot_hinge = true;
filament_diameter = 1.75;
// 0.45 mm radial clearance gives a 2.65 mm bore for common 1.75 mm filament.
filament_hole_clearance = 0.45;
pivot_outer_radius = 3.50;
// Larger Z clearance prevents fused outer and center ears after printing.
pivot_axial_clearance = 0.80;
pivot_fixed_ear_length = 5.00;
// Keep the movable center ear long enough to be a stable, printable hinge.
pivot_min_moving_ear_length = 6.00;
// C meets only the center hinge ear. A full 1 mm profile gap keeps C from
// fusing to either fixed outer-ear section during printing.
pivot_motion_clearance = 1.00;

// Derived locations, with table level at Z = 0.
track_floor_z = rail_height - t_track_depth;  // 8.80 mm above C/table level
lip_underside_z = rail_height - upper_lip_thickness;
rail_right_x = track_center_to_right_edge;
right_leg_left_x = rail_right_x;
neck_left_x = -slot_mouth_width / 2;
neck_bottom_z = track_floor_z + 0.12 + a_height - 0.30;
// Hinged mode has its own B profile. The axle sits to the left of C, above the
// rail, with its bottom level with B's guide-contact surface. Keep a modest
// gap from A/B's neck while placing the hinge close enough for a stout support.
neck_right_x = neck_left_x + slot_mouth_width;
pivot_neck_clearance = 0.50;
pivot_left_tangent_x = neck_right_x + pivot_neck_clearance;
pivot_x = pivot_left_tangent_x + pivot_outer_radius;
pivot_y = rail_height + pivot_outer_radius;
pivot_right_tangent_x = pivot_x + pivot_outer_radius;
hinged_bridge_end_x = pivot_left_tangent_x - pivot_motion_clearance;
pivot_moving_ear_length = extrusion_length - 2 * pivot_fixed_ear_length - 2 * pivot_axial_clearance;
pivot_min_extrusion_length = 2 * pivot_fixed_ear_length
    + 2 * pivot_axial_clearance
    + pivot_min_moving_ear_length;
pivot_z_min = -extrusion_length / 2;
pivot_hole_diameter = filament_diameter + 2 * filament_hole_clearance;
pivot_pin_length_hint = extrusion_length + 4;

module rounded_rectangle(width, height, radius) {
    offset(r = radius)
        offset(delta = -radius)
            square([width, height]);
}

// Shared T-track anchor for hinged mode.
module hinged_anchor_profile() {
    union() {
        // A: rounded, solid key captured below the 1.25 mm upper lips.
        translate([-a_width / 2, track_floor_z + 0.12])
            rounded_rectangle(a_width, a_height, a_corner_radius);

        // B: neck through the T-track mouth.
        translate([neck_left_x, neck_bottom_z])
            square([slot_mouth_width, rail_height + b_top_thickness - neck_bottom_z]);
    }
}

// A hinged gauge needs two fixed ears, clearance gaps, and a center ear.
// Stop rendering rather than silently producing overlapping or unusable parts.
if (use_filament_pivot_hinge)
    assert(
        extrusion_length >= pivot_min_extrusion_length,
        str(
            "extrusion_length must be at least ", pivot_min_extrusion_length,
            " mm when use_filament_pivot_hinge is true."
        )
    );

// Center Z section of hinged B. It stops before the axle so C can rotate.
module hinged_clearance_b_profile() {
    union() {
        hinged_anchor_profile();
        translate([neck_left_x, rail_height])
            square([hinged_bridge_end_x - neck_left_x, b_top_thickness]);
    }
}

// Hinged mode's C flap. Its tab still starts at rail_right_x, exactly like the
// rigid gauge; only the B-to-C connection is different.
module hinged_flap_profile() {
    union() {
        // Ends below B with clearance; the central hinge link fills upward.
        translate([right_leg_left_x, 0])
            square([b_wall, rail_height - pivot_motion_clearance]);
        translate([rail_right_x, 0])
            square([saw_guage_tab, saw_guage_tab_thickness]);
    }
}

// Original rigid gauge geometry, used when the optional pivot is disabled.
// This intentionally does not reuse either hinge profile: the rigid version
// has one continuous B bridge and a C tab referenced directly to rail_right_x.
module solid_profile() {
    union() {
        translate([-a_width / 2, track_floor_z + 0.12])
            rounded_rectangle(a_width, a_height, a_corner_radius);
        translate([neck_left_x, neck_bottom_z])
            square([slot_mouth_width, rail_height + b_top_thickness - neck_bottom_z]);
        translate([neck_left_x, rail_height])
            square([rail_right_x + b_wall - neck_left_x, b_top_thickness]);
        translate([right_leg_left_x, 0])
            square([b_wall, rail_height + b_top_thickness]);
        translate([rail_right_x, 0])
            square([saw_guage_tab, saw_guage_tab_thickness]);
    }
}

module fixed_body() {
    linear_extrude(height = extrusion_length, center = true)
        hinged_clearance_b_profile();
}

module flap_body() {
    linear_extrude(height = extrusion_length, center = true)
        hinged_flap_profile();
}

// These links are deliberately extruded only in their ear's Z range. This
// creates a real fork: fixed B owns both outer ears, and C owns the center ear.
module fixed_pivot_link_profile() {
    // Outer ears can use a broad A/B-to-ear support because C's center ear
    // occupies a different Z section. Extend into the ear; the bore is cut last.
    translate([neck_left_x, rail_height])
        square([pivot_x + 1.00 - neck_left_x, pivot_outer_radius]);
}

module moving_pivot_link_profile() {
    // Extends C's upright directly into the center ear; no separate corner tab.
    translate([right_leg_left_x, rail_height - pivot_motion_clearance])
        square([b_wall, pivot_outer_radius + pivot_motion_clearance]);
}

module pivot_ear(z_start, ear_length) {
    translate([pivot_x, pivot_y, z_start])
        difference() {
            // Set the facet count locally: OpenSCAD's automatic preview
            // resolution can otherwise turn this small filament bore into a hex.
            cylinder(h = ear_length, r = pivot_outer_radius, $fn = 48);
            translate([0, 0, -0.01])
                cylinder(h = ear_length + 0.02, d = pivot_hole_diameter, $fn = 48);
        }
}

// Fixed B ears at each Z end and a movable C ear between them. Axial gaps
// keep the printed pieces separate until the filament axle is installed.
module fixed_pivot_section(z_start) {
    difference() {
        union() {
            translate([pivot_x, pivot_y, z_start])
                cylinder(h = pivot_fixed_ear_length, r = pivot_outer_radius, $fn = 48);
            translate([0, 0, z_start])
                linear_extrude(height = pivot_fixed_ear_length)
                    fixed_pivot_link_profile();
        }
        translate([pivot_x, pivot_y, z_start - 0.01])
            cylinder(h = pivot_fixed_ear_length + 0.02, d = pivot_hole_diameter, $fn = 48);
    }
}

module fixed_pivot_ears() {
    fixed_pivot_section(pivot_z_min);
    fixed_pivot_section(pivot_z_min + extrusion_length - pivot_fixed_ear_length);
}

module moving_pivot_ear() {
    moving_ear_z = pivot_z_min + pivot_fixed_ear_length + pivot_axial_clearance;
    // Cut the filament bore after joining C's support to the center ear.
    // This keeps support material from intruding into the round bore.
    difference() {
        union() {
            translate([pivot_x, pivot_y, moving_ear_z])
                cylinder(h = pivot_moving_ear_length, r = pivot_outer_radius, $fn = 48);
            translate([0, 0, moving_ear_z])
                linear_extrude(height = pivot_moving_ear_length)
                    moving_pivot_link_profile();
        }
        translate([pivot_x, pivot_y, moving_ear_z - 0.01])
            cylinder(
                h = pivot_moving_ear_length + 0.02,
                d = pivot_hole_diameter,
                $fn = 48
            );
    }
}

// Rotate only the movable C assembly about the filament axle. This is a
// visualization aid; export with hinge_preview_angle = 0.
module movable_hinge_assembly() {
    translate([pivot_x, pivot_y, 0])
        rotate([0, 0, hinge_preview_angle])
            translate([-pivot_x, -pivot_y, 0]) {
                flap_body();
                moving_pivot_ear();
            }
}

if (show_profile && use_filament_pivot_hinge)
    difference() {
        union() {
            hinged_clearance_b_profile();
            hinged_flap_profile();
            fixed_pivot_link_profile();
            moving_pivot_link_profile();
            translate([pivot_x, pivot_y])
                circle(r = pivot_outer_radius, $fn = 48);
        }
        translate([pivot_x, pivot_y])
            circle(d = pivot_hole_diameter, $fn = 48);
    }
else if (show_profile)
    solid_profile();
else if (use_filament_pivot_hinge) {
    fixed_body();
    fixed_pivot_ears();
    movable_hinge_assembly();
}
else
    linear_extrude(height = extrusion_length, center = true)
        solid_profile();
