// ===============================
// Parameters
// ===============================
disc_diameter = 124;     // mm
disc_thickness = 2;     // mm
hole_diameter = 83;     // mm
disc_spacing = 30;      // mm
connector_diameter = 5; // mm
num_connectors = 6;     // count

// ===============================
// Derived parameters
// ===============================
connector_height = disc_spacing;  // connectors span between discs
connector_radius = connector_diameter / 2;
disc_radius = disc_diameter / 2;
hole_radius = hole_diameter / 2;

// Place connectors at midpoint of ring width
connector_center_radius = (disc_radius + hole_radius) / 2;

// ===============================
// Modules
// ===============================

// A single disc with central hole
module holed_disc() {
    difference() {
        cylinder(h = disc_thickness, r = disc_radius, $fn = 100);
        translate([0, 0, -1]) // extend slightly for clean subtraction
            cylinder(h = disc_thickness + 2, r = hole_radius, $fn = 100);
    }
}

// A single disc without a central hole
module solid_disc() {
    cylinder(h = disc_thickness, r = disc_radius, $fn = 100);
}

// A connector peg between discs
module connector(angle) {
    // position around circle
    x = connector_center_radius * cos(angle);
    y = connector_center_radius * sin(angle);

    translate([x, y, -connector_height])
        cylinder(h = connector_height, r = connector_radius, $fn = 60);
}

// ===============================
// Assembly
// ===============================
module smallifier() {
    rotate([0, 180, 0])
        // Top disc
        holed_disc();

    // Bottom disc
    //translate([0, 0, -disc_spacing])
    //    //holed_disc();
    //    solid_disc();

    // Connectors
    for (i = [0 : 360/num_connectors : 360 - 360/num_connectors])
        connector(i);
}

rotate([0, 180, 0])
    smallifier();

//translate([0, disc_diameter + 2, 0])
//    solid_disc();