// --- Parameters ---
num_stops = 6;
spacing = 15;
lid_h = 4;        // Thick enough to hold a recessed track
slot_w = 10;      // Width of the visible slot
shelf_w = 2;      // How far the "ledge" sticks out inside
clearance = 0.4;

// --- Lid with Recessed T-Slot ---
module recessed_lid() {
    difference() {
        // The main lid body
        cube([(num_stops+2)*spacing, 40, lid_h]);
        
        // 1. The visible top slot (goes all the way through)
        translate([spacing/2, 15, -1])
            cube([(num_stops+1)*spacing, slot_w, lid_h + 2]);
            
        // 2. The wider internal "shelf" (cutout from the bottom)
        translate([spacing/2, 15 - shelf_w, -1])
            cube([(num_stops+1)*spacing, slot_w + (shelf_w*2), lid_h - 1.5]);

        // 3. V-Notches for the stops (on the internal wall)
        for (i = [1 : num_stops]) {
            translate([i * spacing + spacing/2, 15 - shelf_w, 1])
                rotate([0,0,45]) cube([2, 2, 3], center=true);
        }
    }
}

// --- The Flush Slider ---
module flush_slider() {
    // Positioned at stop 1
    translate([spacing + spacing/2 - 5, 15 - shelf_w + clearance, 0.5]) {
        union() {
            // Main body that fits in the wide internal slot
            cube([10, slot_w + (shelf_w*2) - (clearance*2), 2]);
            
            // The indicator "handle" that pokes up through the lid
            translate([0, shelf_w, 0])
                cube([10, slot_w - (clearance*2), lid_h + 1]);
                
            // The Flexible Clicker (pokes out the side into the notches)
            translate([5, -0.5, 1])
                rotate([0,0,45]) cube([1.5, 1.5, 2], center=true);
        }
    }
}

// --- Render ---
recessed_lid();
color("orange") flush_slider();
