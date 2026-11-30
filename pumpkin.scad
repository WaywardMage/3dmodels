$fn = 100;
rib_diameter = 12; 
ribs = 13;

for (i=[0:ribs-1]) rib(i); 
stem();

module rib(i) { 
    color("DarkOrange") 
    rotate([0, 0, i*(360/ribs)]) 
    translate([15, 0, 0]) 
        scale([1, 1, 0.9]) { 
            rotate([90, 0, 0]) { 
            rotate_extrude() { 
                translate([20, 0, 0]) 
                scale([1, 1.5]) 
                circle(d=rib_diameter); 
            } 
        } 
    } 
}

module stem() { 
    color("Green") 
    translate([0, 0, 15]) 
    cylinder(d=rib_diameter, h=11, $fn=$fn/2); 
    color("Green") 
    translate([0, -25, 0]) 
    rotate([-30, 0, 0]) 
    rotate([0, -90, 0]) 
    translate([30, 0, 0]) 
    rotate_extrude(angle=60) { 
        translate([10, 0, 0]) 
        circle(d=rib_diameter, $fn=$fn/2); 
    } 
}