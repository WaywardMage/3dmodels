
thickness_inches = 0.07;
height_inches = 1.51;
diameter_inches = 1.74;
handle_hole_size_inches = 1/8;

thickness_mm = thickness_inches * 25.4;
height_mm = height_inches * 25.4;
diameter_mm = diameter_inches * 25.4;
handle_hole_size_mm = handle_hole_size_inches * 25.4;

module bucket_inner() {
    //difference() {
        cylinder(h = height_mm, d = diameter_mm, $fn = 100);
        // carve out the middle
        //translate([0, 0, thickness_mm * 2])
        //cylinder(h = height_mm + 10, 
        //    d = diameter_mm - (thickness_mm * 2), 
        //    $fn = 100);
    //}
}

module bucket() {
    difference() {
        translate([0, 0, -thickness_mm*1.5])
        cylinder(h = height_mm, 
        d = diameter_mm + thickness_mm * 2, $fn = 100);
        bucket_inner();
    }
}

module handle_holes() {
    translate([0, diameter_mm/2 + 2, height_mm - 10])
    rotate([90, 0, 0])
    cylinder(h = diameter_mm + handle_hole_size_mm * 2, d = handle_hole_size_mm, $fn=100);
}

difference() {
    bucket();
    handle_holes();
}