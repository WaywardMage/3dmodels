// Parametric dog-treat slicer - hinged cutter, filament-pin hinge
// ---------------------------------------------------------------
// A channel with an end stop holds the treat. A lid hinged along the
// side of the channel carries one blade per cut. Each blade swings in
// its own cutting plane (like a paper cutter), so cuts stay square.
// The blade edge is curved: shallow near the hinge, dropping away
// toward the far side, so it keeps slicing progressively right through
// the bottom of the treat instead of chopping the last bit flat.
//
// Knife slots through both walls let a kitchen knife finish a cut.
// Two parts (base + lid), both print flat with no supports. Assemble by
// pushing a length of 1.75 mm filament through the hinge knuckles and
// melting/flattening the ends (or a dab of glue in the end knuckles).
//
// x = along the treat, y = across, z = up.
// x = 0 is the inside face of the end stop.
// ---------------------------------------------------------------

/* [Treat] */
treat_length    = 140;   // mm
treat_width     = 20;    // mm
treat_thickness = 20;    // mm  <-- measure your treat and set this
pieces          = 3;     // number of equal pieces

/* [Base] */
side_clearance = 0.5;    // gap each side of the treat in the channel
wall        = 2.4;       // side wall / end stop thickness
floor_t     = 5.5;       // floor thickness (holds the curved blade groove)
wall_above  = 2;         // how far the walls rise above the treat
overrun     = 10;        // channel length past the last cut
kerf        = 2.0;       // knife / blade slot width

/* [Blades] */
blade_root    = 4;       // wedge thickness where the blade meets the lid
blade_tip     = 0.5;     // edge thickness (>= ~1.2x nozzle)
edge_below    = 0.6;     // edge depth below the floor at the hinge side
edge_drop     = 3;       // extra depth at the far side (0 = straight, flat edge)
edge_curve    = 2;       // 1 = straight tilt, 2+ = rounder, steeper toward the far side
blade_gap     = 0.4;     // clearance between blade and base all round
sweep_step    = 3;       // degrees between swept-clearance samples

/* [Lid] */
plate_t = 4;             // lid plate thickness
tab     = 6;             // finger tab past the far wall

/* [Hinge] */
knuckles    = 5;         // odd number, base knuckles at both ends
knuckle_r   = 4;
knuckle_gap = 0.4;       // gap between knuckles along the axis
pin_d       = 1.75;      // filament diameter used as the hinge pin
pin_clr     = 0.35;      // hole oversize (horizontal holes print small)

/* [Output] */
part      = "print";     // [print, base, lid, assembled]
lid_angle = 0;           // assembled view: 0 = closed, 180 = print pose

$fn = 48;

// ---------- derived ----------
piece     = treat_length / pieces;
cuts      = [for (k = [1 : pieces - 1]) k * piece];
inner_w   = treat_width + 2 * side_clearance;
inner_h   = treat_thickness + wall_above;
inner_len = cuts[len(cuts) - 1] + overrun;
outer_w   = inner_w + 2 * wall;
base_h    = floor_t + inner_h;
x0        = -wall;
x1        = inner_len;

// blade edge profile (closed position): z as a function of y
by0 = blade_gap;
by1 = inner_w - blade_gap;
N   = 16;
function edge_z(y) = floor_t - edge_below
                     - edge_drop * pow(max(0, (y - by0) / (by1 - by0)), edge_curve);

// hinge axis along x beside the near wall; at this height a
// 180-degree flip puts the lid's top face flat on the print bed
hinge_off = knuckle_r + 0.9;
hy        = -wall - hinge_off;
hz        = (base_h + plate_t) / 2;
lid_y0    = hy + 2.5;

assert(pieces >= 2, "pieces must be 2 or more");
assert(knuckles % 2 == 1, "knuckles must be odd");
assert(edge_below + edge_drop + blade_gap < floor_t - 1,
       "floor_t too thin for the blade groove");

echo(str("Piece length: ", piece, " mm   Cuts at: ", cuts,
         "   Base: ", x1 - x0, " x ", outer_w, " x ", base_h, " mm",
         "   Floor under deepest groove: ",
         floor_t - edge_below - edge_drop - blade_gap, " mm"));

// a shape drawn in the y-z plane, extruded thickness t centred on x = c
module in_cut_plane(c, t) {
    translate([c - t / 2, 0, 0]) rotate([90, 0, 90])
        linear_extrude(t) children();
}

// ---------- base ----------
module base_channel() {
    difference() {
        translate([x0, -wall, 0]) cube([x1 - x0, outer_w, base_h]);
        translate([0, 0, floor_t]) cube([inner_len + 1, inner_w, inner_h + 1]);
        // clearance for the wedge blades as the lid swings through
        for (c = cuts) blade_sweep(c);
        // knife slot through both walls + curved groove under the blade edge
        for (c = cuts) in_cut_plane(c, kerf)
            polygon(concat(
                [[-wall - 1, base_h + 1], [-wall - 1, edge_z(by0) - blade_gap]],
                [for (i = [0 : N]) let (y = by0 + i * (by1 - by0) / N)
                    [y, edge_z(y) - blade_gap]],
                [[outer_w, edge_z(by1) - blade_gap], [outer_w, base_h + 1]]));
    }
}

// ---------- hinge ----------
seg = (x1 - x0 - (knuckles - 1) * knuckle_gap) / knuckles;
function seg_start(i) = x0 + i * (seg + knuckle_gap);

module axis_cyl(s, len, r) {
    translate([s, hy, hz]) rotate([0, 90, 0]) cylinder(h = len, r = r);
}
// teardrop pin hole along the hinge axis; up = +1 points the tip to +z
module pin_hole(up) {
    r = (pin_d + pin_clr) / 2;
    translate([x0 - 1, hy, hz]) rotate([0, 90, 0])
        linear_extrude(x1 - x0 + 2)
            hull() { circle(r); translate([-up * r * 1.414, 0]) square(0.01, center = true); }
}

module base_knuckles() {
    difference() {
        for (i = [0 : 2 : knuckles - 1]) {
            s = seg_start(i);
            hull() {
                axis_cyl(s, seg, knuckle_r);
                translate([s, hy, 0]) cube([seg, hinge_off + 0.01, hz]);
            }
        }
        pin_hole(1);
    }
}

// ---------- lid (modelled closed) ----------
// one slice of the wedge blade between two points along the curved edge;
// extra > 0 grows it in every direction (used for the base clearance cut)
module blade_seg(c, i, extra) {
    ya = by0 + i * (by1 - by0) / N - (i == 0 ? extra : 0);
    yb = by0 + (i + 1) * (by1 - by0) / N + (i == N - 1 ? extra : 0);
    tt = blade_tip + 2 * extra;
    tr = blade_root + 2 * extra;
    hull() for (y = [ya, yb]) {
        translate([c - tt / 2, y, edge_z(y) - extra]) cube([tt, 0.01, 0.01]);
        translate([c - tr / 2, y, base_h + extra]) cube([tr, 0.01, 0.01]);
    }
}

module blade(c) {
    for (i = [0 : N - 1]) blade_seg(c, i, 0);
}

// everything the blade (plus clearance) passes through while opening
module blade_sweep(c) {
    for (i = [0 : N - 1], a = [0 : sweep_step : 120 - sweep_step])
        hull() {
            rotate_lid(a) blade_seg(c, i, blade_gap);
            rotate_lid(a + sweep_step) blade_seg(c, i, blade_gap);
        }
}

module lid() {
    difference() {
        union() {
            // plate rests on the walls when closed (= depth stop)
            translate([x0, lid_y0, base_h])
                cube([x1 - x0, inner_w + wall + tab - lid_y0, plate_t]);
            for (i = [1 : 2 : knuckles - 1]) {
                s = seg_start(i);
                hull() {
                    axis_cyl(s, seg, knuckle_r);
                    translate([s, lid_y0, base_h])
                        cube([seg, hy + knuckle_r - lid_y0, plate_t]);
                }
            }
            for (c = cuts) blade(c);
        }
        pin_hole(-1);   // lid prints flipped, so the tip ends up pointing up
    }
}

module rotate_lid(angle) {
    translate([0, hy, hz]) rotate([angle, 0, 0]) translate([0, -hy, -hz])
        children();
}

// ---------- output ----------
module base() { base_channel(); base_knuckles(); }
module lid_print() { rotate_lid(180) lid(); }   // flipped: plate on the bed

if (part == "assembled") {
    color("SteelBlue") base();
    color("Orange", 0.85) rotate_lid(lid_angle) lid();
    color("SaddleBrown", 0.6)
        translate([0, side_clearance, floor_t])
            cube([treat_length, treat_width, treat_thickness]);
}
else if (part == "base") base();
else if (part == "lid")  lid_print();
else { base(); translate([0, -10, 0]) lid_print(); }   // 10 mm apart on the bed
