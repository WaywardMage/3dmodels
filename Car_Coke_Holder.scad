include <BOSL2/std.scad>

// --- Parameters ---
height = 175;
top_radius = 100/2;
bottom_radius = 73/2;
thickness = 2.5;
$fn = 100; 

// Hex Pattern Settings
hex_size = 8;      // Radius of individual hexagon
hex_spacing = 18;  // Distance between centers
wall_thick = 2.0;

module tumbler_body(r1, r2, h) {
    cylinder(h = h, r1 = r1, r2 = r2);
}

module hex_cutout_mask() {
    // Calculate max circumference to wrap pattern fully
    max_circ = 2 * PI * top_radius;
    
    // cylindrical_extrude wraps the 2D grid around the Z-axis
    cylindrical_extrude(or=top_radius + 5, ir=bottom_radius - 5)
        // grid_copies creates the hex layout
        grid_copies(spacing=hex_spacing, size=[max_circ, height], stagger=true)
            zrot(30) // Rotate for "pointy-top" hexagons
            hexagon(r=hex_size);
}

module final_tumbler() {
    difference() {
        // 1. Main Outer Shell
        tumbler_body(bottom_radius, top_radius, height);
        
        // 2. Internal Hollow (the drink area)
        translate([0, 0, thickness])
            tumbler_body(bottom_radius-thickness, top_radius-thickness, height);
            
        // 3. Hexagonal Cutouts
        // We use an intersection to keep the top and bottom edges solid for strength
        //intersection() {
        //    hex_cutout_mask();
        //    translate([0, 0, thickness * 3]) 
        //        tumbler_body(bottom_radius, top_radius, height - thickness * 6);
        //}
    }
}

final_tumbler();
