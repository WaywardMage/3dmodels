$fn =100;

diameter = 32.8;
cylinder(h=5, r1=40/2, r2=40/2);
translate([0, 0, 5])
cylinder(h=5, r1=diameter/2, r2=diameter/2);
//@cylinder([5, 35, 35]);

difference() {
 cylinder(h=7, r=44/2, r=44/2);
 #translate([0, 0, 2])
 cylinder(h=5, r=40/2, r=40/2);
}
//cylinder(h=5, r=39.8/2, r=39.8/2);