/*
  KLVX / WSR-88D display model
  Nominal assembled height: 180 mm (7.1 in)
  Designed for 0.4 mm nozzle FDM, no supports for the flat tower parts.

  Set PART to export individual pieces:
  panel_long, panel_short, base, top_platform, radome_lower,
  radome_upper, dish, stairs, assembly, cutaway, print_layout
*/

PART = "assembly";
$fn = 96;

// Fit controls. Increase clearance to 0.30-0.35 for less precise printers.
clearance = 0.25;
wall_t = 2.4;
beam = 2.4;
tower_h = 119;
tower_w = 40;
short_w = tower_w - 2*wall_t;
deck_t = 3.0;
radome_d = 53;
radome_shell = 1.2;
tab_w = 5.0;
tab_h = 3.0;
tab_depth = 2.2;
stair_w = 18;
stair_t = 2.0;
stair_sep = 11;

module capsule2d(p1, p2, d) {
  hull() { translate(p1) circle(d=d, $fn=20); translate(p2) circle(d=d, $fn=20); }
}

module truss_panel_2d(w) {
  // perimeter rails
  translate([-w/2,0]) square([beam,tower_h]);
  translate([w/2-beam,0]) square([beam,tower_h]);
  square([w,beam], center=true);
  translate([0,tower_h/3]) square([w,beam], center=true);
  translate([0,2*tower_h/3]) square([w,beam], center=true);
  translate([0,tower_h-beam]) square([w,beam], center=true);

  // X bracing in each of the three bays
  for (z0=[0:tower_h/3:2*tower_h/3]) {
    capsule2d([-w/2+beam/2,z0+beam], [w/2-beam/2,z0+tower_h/3-beam], beam);
    capsule2d([w/2-beam/2,z0+beam], [-w/2+beam/2,z0+tower_h/3-beam], beam);
  }

  // two centered snap tabs at each end
  for (x=[-w*0.26,w*0.26]) {
    translate([x-tab_w/2,-tab_h]) square([tab_w,tab_h+0.2]);
    translate([x-tab_w/2,tower_h-0.2]) square([tab_w,tab_h+0.2]);
  }
}

module panel(w) { linear_extrude(height=wall_t) truss_panel_2d(w); }

module stairs_2d() {
  bay_h = tower_h/3;
  rail_d = 1.6;
  run = stair_w-4;

  // Alternating stair flights, seen in elevation. Each flight is one
  // connected printable lattice of stringer and horizontal treads.
  for (bay=[0:2]) {
    // Centers land inside the horizontal platforms so each flight and
    // landing union into one continuous mesh.
    z0 = (bay==0) ? 0.9 : bay*bay_h + 0.9;
    z1 = (bay==2) ? tower_h-0.9 : (bay+1)*bay_h + 0.9;
    xa = (bay%2==0) ? -run/2 : run/2;
    xb = -xa;
    capsule2d([xa,z0],[xb,z1],rail_d);
    // Inclined handrail and posts, clearly visible in the KLVX underside view.
    capsule2d([xa,z0+4.2],[xb,z1+4.2],1.25);
    for (s=[0.15:0.17:0.85]) {
      x = xa + (xb-xa)*s;
      z = z0 + (z1-z0)*s;
      capsule2d([x,z],[x,z+4.2],1.15);
    }
    for (s=[0.10:0.10:0.90]) {
      x = xa + (xb-xa)*s;
      z = z0 + (z1-z0)*s;
      // Wide enough to read as a tread at 6-8 inch finished height.
      translate([x-3.2,z-0.65]) square([6.4,1.3]);
    }
  }

  // Grated landing silhouettes at base and every change of direction.
  for (z=[0,bay_h,2*bay_h,tower_h-1.8])
    translate([-stair_w/2,z]) square([stair_w,1.8]);

  // Twin locating tabs keep the stair insert registered in both decks.
  for (x=[-5.5,5.5]) {
    translate([x-2,-tab_h]) square([4,tab_h+0.2]);
    translate([x-2,tower_h-0.2]) square([4,tab_h+0.2]);
  }
}

module stairs() { linear_extrude(height=stair_t) stairs_2d(); }

module platform_slots(z0=0) {
  slot_w = tab_w + 2*clearance;
  slot_d = tab_depth + 2*clearance;
  for (x=[-tower_w*0.26,tower_w*0.26]) {
    translate([x,-tower_w/2,z0]) cube([slot_w,slot_d,deck_t+1],center=true);
    translate([x, tower_w/2,z0]) cube([slot_w,slot_d,deck_t+1],center=true);
  }
  for (y=[-short_w*0.26,short_w*0.26]) {
    translate([-tower_w/2,y,z0]) cube([slot_d,slot_w,deck_t+1],center=true);
    translate([ tower_w/2,y,z0]) cube([slot_d,slot_w,deck_t+1],center=true);
  }
  // Four sockets capture two parallel stair side frames. Their local run
  // direction becomes tower depth when assembled.
  for (x=[-stair_sep/2,stair_sep/2], y=[-5.5,5.5])
    translate([x,y,z0]) cube([stair_t+2*clearance,4+2*clearance,deck_t+1],center=true);
}

module base() {
  difference() {
    union() {
      translate([0,0,deck_t/2]) cube([46,46,deck_t],center=true);
      // shallow beveled plinth
      cylinder(h=1.2,d1=50,d2=46,$fn=4);
    }
    platform_slots(deck_t/2);
  }
}

module top_platform() {
  difference() {
    union() {
      translate([0,0,deck_t/2]) cube([46,46,deck_t],center=true);
      translate([0,0,deck_t]) cylinder(h=2.4,d=36);
      // radome locating ring
      translate([0,0,deck_t+2.2]) difference() {
        cylinder(h=2.6,d=30);
        cylinder(h=3,d=25.4);
      }
    }
    platform_slots(deck_t/2);
    // dish pedestal socket
    translate([0,0,-0.1]) cylinder(h=deck_t+5,d=4.5+2*clearance);
  }
}

module sphere_shell_half(top=true) {
  // hemisphere shell with a flat equatorial rim
  difference() {
    intersection() {
      difference() {
        sphere(d=radome_d);
        sphere(d=radome_d-2*radome_shell);
      }
      if (top) translate([-radome_d,-radome_d,0]) cube([2*radome_d,2*radome_d,radome_d]);
      else translate([-radome_d,-radome_d,-radome_d]) cube([2*radome_d,2*radome_d,radome_d]);
    }
    if (!top) translate([0,0,-radome_d/2-0.1]) cylinder(h=8,d=25.4+2*clearance);
  }
}

module radome_upper() {
  union() {
    sphere_shell_half(true);
    // inner alignment spigot; split into arcs to flex rather than bind
    for (a=[15,105,195,285]) rotate([0,0,a])
      rotate_extrude(angle=60,$fn=48)
        translate([(radome_d-2*radome_shell)/2-0.8,-2.2]) square([0.8,2.2]);
    // subtle lightning mast socket
    translate([0,0,radome_d/2-0.4]) cylinder(h=1.8,d=2.8);
  }
}

module radome_lower() {
  union() {
    sphere_shell_half(false);
    // equatorial reinforcement rim
    translate([0,0,-0.8]) difference() {
      cylinder(h=1.6,d=radome_d);
      cylinder(h=2,d=radome_d-2*radome_shell);
    }
    // bottom socket collar that snaps onto top platform ring
    translate([0,0,-radome_d/2]) difference() {
      cylinder(h=3.2,d=30);
      cylinder(h=3.5,d=25.4+2*clearance);
    }
  }
}

module dish() {
  dish_d = radome_d * 28/39; // documented 28 ft dish inside 39 ft radome
  dish_depth = 4.0;
  union() {
    // pedestal and elevation yoke, simplified for this display scale
    cylinder(h=12,d=4.5);
    translate([0,0,9]) rotate([90,0,0]) cylinder(h=11,d=3.2,center=true,$fn=32);
    translate([0,0,12]) rotate([70,0,0]) {
      // printable shallow paraboloid-like reflector
      difference() {
        scale([1,1,dish_depth/(dish_d/2)]) sphere(d=dish_d);
        translate([0,0,dish_depth*0.55]) cube([dish_d+2,dish_d+2,dish_depth*2],center=true);
        translate([0,0,-0.65]) scale([1,1,dish_depth/(dish_d/2)]) sphere(d=dish_d-1.4);
      }
      // feed horn and three support spars
      translate([0,0,4.6]) cylinder(h=3.2,d1=2.3,d2=1.4,$fn=24);
      for(a=[0,120,240]) rotate([0,0,a])
        hull() {
          translate([0,0,5.0]) sphere(d=1.1,$fn=12);
          translate([dish_d*0.38,0,0]) sphere(d=1.1,$fn=12);
        }
    }
  }
}

module assembled_tower(show_front=true) {
  base();
  // long front/back walls; flat-model Z becomes assembled Z
  if (show_front)
    translate([0,-tower_w/2,deck_t+tab_h]) rotate([90,0,0]) panel(tower_w);
  // Use the same Z orientation at the back. A 180-degree Z rotation here
  // reverses the panel's vertical axis and leaves its upper tabs detached.
  translate([0,tower_w/2,deck_t+tab_h]) rotate([90,0,0]) panel(tower_w);
  // short left/right walls fit between the long wall corner rails
  // Panels are centered on Y; offsetting them by half their width caused the
  // loose blocks visible in the initial perspective render.
  translate([-tower_w/2,0,deck_t+tab_h]) rotate([90,0,90]) panel(short_w);
  translate([tower_w/2,0,deck_t+tab_h]) rotate([90,0,-90]) panel(short_w);
  // Two stair side frames run front-to-back, matching the real switchback
  // stairwell. Opposed rotations put both extrusion thicknesses inward.
  translate([-stair_sep/2,0,deck_t+tab_h]) rotate([90,0,90]) stairs();
  translate([ stair_sep/2,0,deck_t+tab_h]) rotate([90,0,-90]) stairs();
  translate([0,0,deck_t+tower_h+2*tab_h]) top_platform();
}

module assembly(exploded=0) {
  assembled_tower();
  ztop = deck_t+tower_h+2*tab_h+deck_t+2.2;
  translate([0,0,ztop+radome_d/2+exploded]) radome_lower();
  translate([0,0,ztop+radome_d/2+2*exploded]) radome_upper();
  translate([0,0,ztop-0.2]) dish();
}

module print_layout() {
  translate([-50,0,0]) panel(tower_w);
  translate([0,0,0]) panel(tower_w);
  translate([48,0,0]) panel(short_w);
  translate([92,0,0]) panel(short_w);
  translate([-43,137,0]) base();
  translate([8,137,0]) top_platform();
  // Lower radome is flipped so the equatorial rim is on the bed.
  translate([66,145,0]) rotate([180,0,0]) radome_lower();
  translate([126,145,0]) radome_upper();
  translate([166,135,0]) dish();
  translate([132,0,0]) stairs();
  translate([154,0,0]) stairs();
}

if (PART=="panel_long") panel(tower_w);
else if (PART=="panel_short") panel(short_w);
else if (PART=="base") base();
else if (PART=="top_platform") top_platform();
// Flip the lower shell for export so its wide equator, not its spherical pole, is on the bed.
else if (PART=="radome_lower") rotate([180,0,0]) radome_lower();
else if (PART=="radome_upper") radome_upper();
else if (PART=="dish") dish();
else if (PART=="stairs") stairs();
else if (PART=="exploded") assembly(12);
else if (PART=="cutaway") {
  assembled_tower(false);
  ztop = deck_t+tower_h+2*tab_h+deck_t+2.2;
  translate([0,0,ztop+radome_d/2]) radome_lower();
  translate([0,0,ztop-0.2]) dish();
}
else if (PART=="print_layout") print_layout();
else assembly();
