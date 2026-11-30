/*
  KLVX / WSR-88D display model
  Nominal assembled height: 180 mm (7.1 in)
  Designed for 0.4 mm nozzle FDM, no supports for the flat tower parts.

  Set PART to export individual pieces:
  panel_long, panel_short, base, top_platform, radome_lower,
  radome_upper, dish, stair_flight, stair_landing, display_base,
  assembly, cutaway, print_layout
*/

PART = "assembly";
// Set true to show every required copy in its intended print orientation.
// This overrides PART. Use your slicer's auto-arrange for the actual bed size.
PRINT_READY_LAYOUT = false;
// When true, the print layout uses one complete side-printed staircase instead
// of six loose flights and five landings. Separate parts remain the safer mode.
PREASSEMBLED_STAIRS = false;
// Print all stairs and landings as one flat, foldable PETG accordion using
// thin flexure hinges. Overrides PREASSEMBLED_STAIRS in the print layout.
FOLDABLE_STAIRS = true;
$fn = 96;

// Fit controls. Increase clearance to 0.30-0.35 for less precise printers.
clearance = 0.25;
wall_t = 2.4;
beam = 2.4;
tower_h = 119;
tower_w = 42;
tower_top_w = 36;
short_w = tower_w - 2*wall_t;
short_top_w = tower_top_w - 2*wall_t;
tower_inset = (tower_w-tower_top_w)/2;
panel_h = sqrt(tower_h*tower_h+tower_inset*tower_inset);
tower_tilt = atan(tower_inset/tower_h);
deck_t = 3.0;
radome_d = 53;
radome_shell = 1.2;
radome_groove_w = 0.65;
radome_groove_depth = 0.25;
show_radome_panels = true;
display_base_h = 9;
display_base_bottom = 76;
display_base_top = 64;
display_recess = 1.2;
tab_w = 5.0;
tab_h = 3.0;
tab_depth = 2.2;
stair_width = 5.5;       // ~4.6 ft at this model scale
stair_run = 15;          // ~12.6 ft horizontal run
stair_offset = 3.5;      // alternating left/right flight centerline
stair_tongue_w = 2.4;
stair_tongue_l = 2.0;
stair_flights = 6;
stair_rise = (tower_h-2)/stair_flights; // ~16.4 ft rise per flight
stair_length = sqrt(stair_run*stair_run + stair_rise*stair_rise);

module capsule2d(p1, p2, d) {
  hull() { translate(p1) circle(d=d, $fn=20); translate(p2) circle(d=d, $fn=20); }
}

module truss_panel_2d(wb,wt) {
  sections = 5;
  bay_h = panel_h/sections;
  function width_at(z) = wb+(wt-wb)*(z/panel_h);

  // Sloping perimeter legs create the shallow tapered tower profile.
  capsule2d([-wb/2+beam/2,0],[-wt/2+beam/2,panel_h],beam);
  capsule2d([ wb/2-beam/2,0],[ wt/2-beam/2,panel_h],beam);

  // Six horizontal chords define five structural bays.
  for (i=[0:sections]) {
    z = i*bay_h;
    w = width_at(z);
    translate([-w/2,z-beam/2]) square([w,beam]);
  }

  // KLVX bay bracing: a framed bay with one triangular chevron. Both
  // diagonals rise from the lower corners to the midpoint of the upper chord;
  // they do not cross to form an X.
  for (i=[0:sections-1]) {
    z0=i*bay_h; z1=(i+1)*bay_h;
    w0=width_at(z0);
    capsule2d([-w0/2+beam/2,z0+beam/2],[0,z1-beam/2],beam);
    capsule2d([ w0/2-beam/2,z0+beam/2],[0,z1-beam/2],beam);
  }

  // two centered snap tabs at each end
  for (x=[-wb*0.26,wb*0.26])
    translate([x-tab_w/2,-tab_h]) square([tab_w,tab_h+0.2]);
  for (x=[-wt*0.26,wt*0.26])
    translate([x-tab_w/2,panel_h-0.2]) square([tab_w,tab_h+0.2]);
}

module panel(wb,wt) { linear_extrude(height=wall_t) truss_panel_2d(wb,wt); }

// One complete stair flight. It prints flat on its treads with both guardrails
// rising vertically from the bed; no floating pieces and no support required.
module stair_flight(keyed=true) {
  deck_t = 1.2;
  stringer = 1.0;
  tread_d = 0.75;
  guard_h = 4.2;         // ~3.5 ft guardrail
  post = 0.8;
  union() {
    // Twin longitudinal stringers.
    for (x=[-stair_width/2+stringer/2,stair_width/2-stringer/2])
      translate([x-stringer/2,0,0]) cube([stringer,stair_length,deck_t]);
    if (keyed) {
      // Centered end tongues register in the open landing-edge sockets.
      translate([-stair_tongue_w/2,-stair_tongue_l,0])
        cube([stair_tongue_w,stair_tongue_l+0.25,deck_t]);
      translate([-stair_tongue_w/2,stair_length-0.25,0])
        cube([stair_tongue_w,stair_tongue_l+0.25,deck_t]);
    }
    // Full-width end treads tie each centered tongue into both stringers.
    translate([-stair_width/2,0,0]) cube([stair_width,0.9,deck_t]);
    translate([-stair_width/2,stair_length-0.9,0])
      cube([stair_width,0.9,deck_t]);
    // Full-width treads, not side-profile pegs.
    for (y=[0.8:1.6:stair_length-0.8])
      translate([-stair_width/2,y-tread_d/2,0]) cube([stair_width,tread_d,deck_t]);
    // Guardrail posts and continuous handrails on both sides.
    for (x=[-stair_width/2+post/2,stair_width/2-post/2]) {
      for (y=[0.8:6.0:stair_length-0.8])
        translate([x-post/2,y-post/2,deck_t-0.12]) cube([post,post,guard_h+0.12]);
      translate([x-post/2,0,deck_t+guard_h-post]) cube([post,stair_length,post]);
    }
  }
}

// Intermediate switchback landing with a grated deck silhouette. This also
// prints flat; the low curb represents the landing guardrail at display scale.
module stair_landing(slotted=true) {
  // Wide enough to bridge the alternating left/right flight centerlines.
  lw = stair_width+2*stair_offset+2;
  ld = 7;
  union() {
    difference() {
      translate([-lw/2,-ld/2,0]) cube([lw,ld,1.2]);
      for (x=[-lw/2+2.2:2.4:lw/2-1])
        translate([x,-ld/2+1,-0.1]) cube([0.8,ld-2,1.4]);
      if (slotted)
        // Four open sockets allow the same landing part at every level. The
        // alternating flights use diagonally opposite socket positions.
        for (x=[-stair_offset,stair_offset], side=[-1,1])
          translate([x-(stair_tongue_w+2*clearance)/2,
                     side<0 ? -ld/2-0.1 : ld/2-stair_tongue_l-0.1,-0.1])
            cube([stair_tongue_w+2*clearance,stair_tongue_l+0.2,1.5]);
    }
    // Edge curbs make the landing visible without fragile scale railings.
    translate([-lw/2,-ld/2,1.08]) cube([1.2,ld,2.72]);
    translate([ lw/2-1.2,-ld/2,1.08]) cube([1.2,ld,2.72]);
  }
}

module staircase_assembly(fused=false) {
  stair_z0 = deck_t+2;
  union() {
    for (bay=[0:stair_flights-1]) {
      y0 = (bay%2==0) ? -stair_run/2 : stair_run/2;
      y1 = -y0;
      xoff = (bay%2==0) ? -stair_offset : stair_offset;
      z0 = stair_z0 + bay*stair_rise;
      a = atan2(stair_rise,y1-y0);
      if (bay%2==0)
        translate([xoff,y0,z0]) rotate([a,0,0]) stair_flight();
      else
        translate([xoff,y0,z0]) rotate([a,0,0]) mirror([0,0,1]) stair_flight();
    }
    for (level=[1:stair_flights-1])
      translate([0,(level%2==1)?stair_run/2:-stair_run/2,
                 stair_z0+level*stair_rise]) stair_landing();
    if (fused)
      // Hidden underside pads overlap both flight ends and the landing deck,
      // turning the supported one-piece export into a single fused structure.
      for (level=[1:stair_flights-1])
        translate([0,(level%2==1)?stair_run/2:-stair_run/2,
                   stair_z0+level*stair_rise+0.25])
          cube([stair_width+2*stair_offset+1.5,3.2,1.5],center=true);
  }
}

module staircase_print_side() {
  // Rotate the complete stairwell onto its widest landing edge. The offsets
  // place its lowest side at Z=0 and its first flight at X=0.
  translate([-(deck_t+2),0,(stair_width+2*stair_offset+2)/2])
    rotate([0,90,0]) staircase_assembly(true);
}

module staircase_foldable() {
  // A single flat chain with two flexures around each landing. Fold successive
  // flights in opposite directions, set the landings level, then glue angles.
  hinge_gap = 1.2;
  hinge_t = 0.45;
  hinge_w = stair_tongue_w;
  ld = 7;
  pitch = stair_length + ld + 2*hinge_gap;

  union() {
    for (i=[0:stair_flights-1]) {
      xoff = (i%2==0) ? -stair_offset : stair_offset;
      y0 = i*pitch;
      translate([xoff,y0,0]) stair_flight(false);
      if (i<stair_flights-1) {
        ly = y0+stair_length+hinge_gap+ld/2;
        translate([0,ly,0]) stair_landing(false);
        // Flight-to-landing flexure at this flight's lateral position.
        translate([xoff-hinge_w/2,y0+stair_length-0.3,0])
          cube([hinge_w,hinge_gap+0.6,hinge_t]);
        // Landing-to-next-flight flexure at the opposite lateral position.
        nx = ((i+1)%2==0) ? -stair_offset : stair_offset;
        translate([nx-hinge_w/2,y0+stair_length+hinge_gap+ld-0.3,0])
          cube([hinge_w,hinge_gap+0.6,hinge_t]);
      }
    }
  }
}

module platform_slots(w,sw,z0=0) {
  slot_w = tab_w + 2*clearance;
  slot_d = tab_depth + 2*clearance;
  for (x=[-w*0.26,w*0.26]) {
    translate([x,-w/2,z0]) cube([slot_w,slot_d,deck_t+1],center=true);
    translate([x, w/2,z0]) cube([slot_w,slot_d,deck_t+1],center=true);
  }
  for (y=[-sw*0.26,sw*0.26]) {
    translate([-w/2,y,z0]) cube([slot_d,slot_w,deck_t+1],center=true);
    translate([ w/2,y,z0]) cube([slot_d,slot_w,deck_t+1],center=true);
  }
}

module base() {
  difference() {
    union() {
      translate([0,0,deck_t/2]) cube([48,48,deck_t],center=true);
      // shallow beveled plinth
      cylinder(h=1.2,d1=52,d2=48,$fn=4);
    }
    platform_slots(tower_w,short_w,deck_t/2);
  }
}

module display_base() {
  difference() {
    // Low square frustum: the requested squashed-trapezoid edge profile.
    linear_extrude(height=display_base_h,
                   scale=display_base_top/display_base_bottom)
      square([display_base_bottom,display_base_bottom],center=true);
    // Pocket captures the existing 52 mm tower-foot profile with clearance.
    translate([-26.3,-26.3,display_base_h-display_recess])
      cube([52.6,52.6,display_recess+0.2],center=false);
  }
}

module top_platform() {
  difference() {
    union() {
      translate([0,0,deck_t/2]) cube([42,42,deck_t],center=true);
      translate([0,0,deck_t]) cylinder(h=2.4,d=36);
      // Radome locating peg ring. Its 25.4 mm OD fits inside the lower
      // radome collar's 25.9 mm ID with 0.25 mm radial clearance.
      translate([0,0,deck_t+2.2]) difference() {
        cylinder(h=2.6,d=25.4);
        cylinder(h=3,d=22.4);
      }
    }
    platform_slots(tower_top_w,short_top_w,deck_t/2);
    // dish pedestal socket
    translate([0,0,-0.1]) cylinder(h=deck_t+5,d=4.5+2*clearance);
  }
}

// Truncated-icosahedron (soccer-ball) edge network projected onto the radome.
// Each original triangular icosahedron face contributes the six edges of one
// hexagon; the corner cuts collectively form the twelve pentagons.
phi = (1+sqrt(5))/2;
ico_v = [
  [-1, phi,0],[1, phi,0],[-1,-phi,0],[1,-phi,0],
  [0,-1, phi],[0,1, phi],[0,-1,-phi],[0,1,-phi],
  [phi,0,-1],[phi,0,1],[-phi,0,-1],[-phi,0,1]
];
ico_f = [
  [0,11,5],[0,5,1],[0,1,7],[0,7,10],[0,10,11],
  [1,5,9],[5,11,4],[11,10,2],[10,7,6],[7,1,8],
  [3,9,4],[3,4,2],[3,2,6],[3,6,8],[3,8,9],
  [4,9,5],[2,4,11],[6,2,10],[8,6,7],[9,8,1]
];
function unit(v)=v/norm(v);
function trunc_pt(a,b)=unit(2*ico_v[a]+ico_v[b]);
function arc_pt(p,q,t)=unit((1-t)*p+t*q);

module radome_groove_edge(p,q) {
  rr = radome_d/2 + radome_groove_w/2-radome_groove_depth;
  steps=3;
  for (i=[0:steps-1]) hull() {
    translate(rr*arc_pt(p,q,i/steps)) sphere(d=radome_groove_w,$fn=12);
    translate(rr*arc_pt(p,q,(i+1)/steps)) sphere(d=radome_groove_w,$fn=12);
  }
}

module radome_panel_grooves() {
  for (f=ico_f) {
    a=f[0]; b=f[1]; c=f[2];
    // Three shortened original edges of the hexagon.
    radome_groove_edge(trunc_pt(a,b),trunc_pt(b,a));
    radome_groove_edge(trunc_pt(b,c),trunc_pt(c,b));
    radome_groove_edge(trunc_pt(c,a),trunc_pt(a,c));
    // Three corner cuts; these are also the pentagon boundaries.
    radome_groove_edge(trunc_pt(a,b),trunc_pt(a,c));
    radome_groove_edge(trunc_pt(b,a),trunc_pt(b,c));
    radome_groove_edge(trunc_pt(c,a),trunc_pt(c,b));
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
    if (show_radome_panels) radome_panel_grooves();
    if (!top) translate([0,0,-radome_d/2-0.1]) cylinder(h=8,d=25.4+2*clearance);
  }
}

module radome_upper() {
  union() {
    sphere_shell_half(true);
    // Internal seam ring connects the inset alignment tabs to the upper shell
    // while remaining entirely above the lower-half mating plane.
    translate([0,0,0]) difference() {
      cylinder(h=0.8,d=2*((radome_d-2*radome_shell)/2+0.3));
      cylinder(h=1.0,d=2*((radome_d-2*radome_shell)/2-1.25));
    }
    // inner alignment spigot; split into arcs to flex rather than bind
    for (a=[15,105,195,285]) rotate([0,0,a])
      rotate_extrude(angle=60,$fn=48)
        // Keep the entire tab inside the lower shell's inner radius, with
        // 0.25 mm radial clearance instead of intersecting the shell wall.
        translate([(radome_d-2*radome_shell)/2-1.25,-2.2]) square([1.0,2.4]);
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
    // Bottom socket collar that snaps onto the top-platform ring.  The collar
    // must extend at least 4.9 mm above the spherical pole before its outer
    // wall intersects the shell; 5.8 mm gives a positive printable overlap.
    translate([0,0,-radome_d/2]) difference() {
      cylinder(h=5.8,d=30);
      cylinder(h=6.1,d=25.4+2*clearance);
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
  translate([0,-tower_w/2,deck_t+tab_h]) rotate([90-tower_tilt,0,0])
    mirror([0,0,1]) panel(tower_w,tower_top_w);
  // Use the same Z orientation at the back. A 180-degree Z rotation here
  // reverses the panel's vertical axis and leaves its upper tabs detached.
  translate([0,tower_w/2,deck_t+tab_h]) rotate([90+tower_tilt,0,0]) panel(tower_w,tower_top_w);
  // short left/right walls fit between the long wall corner rails
  // Panels are centered on Y; offsetting them by half their width caused the
  // loose blocks visible in the initial perspective render.
  translate([-tower_w/2,0,deck_t+tab_h]) rotate([0,tower_tilt,0]) rotate([90,0,90]) panel(short_w,short_top_w);
  translate([tower_w/2,0,deck_t+tab_h]) rotate([0,-tower_tilt,0]) rotate([90,0,-90]) panel(short_w,short_top_w);
  staircase_assembly();
  translate([0,0,deck_t+tower_h+2*tab_h]) top_platform();
}

module assembly(exploded=0) {
  display_base();
  seat_z = display_base_h-display_recess;
  translate([0,0,seat_z]) {
    assembled_tower();
    ztop = deck_t+tower_h+2*tab_h+deck_t+2.2;
    translate([0,0,ztop+radome_d/2+exploded]) radome_lower();
    translate([0,0,ztop+radome_d/2+2*exploded]) radome_upper();
    translate([0,0,ztop-0.2]) dish();
  }
}

module print_layout() {
  // Row 1: four flat tower walls, with at least 10 mm between footprints.
  translate([25,5,0]) panel(tower_w,tower_top_w);
  translate([77,5,0]) panel(tower_w,tower_top_w);
  translate([126,5,0]) panel(short_w,short_top_w);
  translate([174,5,0]) panel(short_w,short_top_w);

  // Row 2: display base, platforms, both radome halves, and the dish.
  translate([38,175,0]) display_base();
  translate([105,175,0]) base();
  translate([155,175,0]) top_platform();
  // Lower radome is flipped so the equatorial rim is on the bed.
  translate([210,175,0]) rotate([180,0,0]) radome_lower();
  translate([270,175,0]) radome_upper();
  translate([325,165,0]) dish();

  // Row 3: either loose stair pieces or one complete side-printed stairwell.
  if (FOLDABLE_STAIRS)
    translate([15,230,0]) staircase_foldable();
  else if (PREASSEMBLED_STAIRS)
    translate([15,234,0]) staircase_print_side();
  else {
    for (i=[0:5]) translate([15+i*10,230,0]) stair_flight();
    for (i=[0:4]) translate([92+i*20,234,0]) stair_landing();
  }
}

module scale_figure() {
  // Validation-only 6 ft (7.1 mm) human silhouette at nominal model scale.
  color("red") union() {
    translate([0,0,5.9]) sphere(d=1.25,$fn=24);
    translate([-0.65,-0.35,2.4]) cube([1.3,0.7,3.3]);
    translate([-0.55,-0.3,0]) cube([0.42,0.6,2.6]);
    translate([0.13,-0.3,0]) cube([0.42,0.6,2.6]);
  }
}

if (PRINT_READY_LAYOUT) print_layout();
else if (PART=="panel_long") panel(tower_w,tower_top_w);
else if (PART=="panel_short") panel(short_w,short_top_w);
else if (PART=="base") base();
else if (PART=="top_platform") top_platform();
// Flip the lower shell for export so its wide equator, not its spherical pole, is on the bed.
else if (PART=="radome_lower") rotate([180,0,0]) radome_lower();
else if (PART=="radome_upper") radome_upper();
else if (PART=="dish") dish();
else if (PART=="stair_flight") stair_flight();
else if (PART=="stair_landing") stair_landing();
else if (PART=="staircase_complete") staircase_print_side();
else if (PART=="staircase_foldable") staircase_foldable();
else if (PART=="display_base") display_base();
else if (PART=="exploded") assembly(12);
else if (PART=="cutaway") {
  assembled_tower(false);
  ztop = deck_t+tower_h+2*tab_h+deck_t+2.2;
  translate([0,0,ztop+radome_d/2]) radome_lower();
  translate([0,0,ztop-0.2]) dish();
}
else if (PART=="scale_check") { assembly(); translate([27,0,0]) scale_figure(); }
else if (PART=="joint_check") {
  // Half-section validation of the platform peg inside the lower collar.
  difference() {
    union() {
      top_platform();
      translate([0,0,deck_t+2.2+radome_d/2]) radome_lower();
    }
    translate([0,-60,-10]) cube([60,120,80]);
  }
}
else if (PART=="print_layout") print_layout();
else assembly();
