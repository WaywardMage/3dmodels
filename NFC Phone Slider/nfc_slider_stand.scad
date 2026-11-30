// =====================================================================
//  NFC 3-position slider phone stand  -  LANDSCAPE  (Pixel 6a default)
//
//  Three printable parts:
//    1. cradle  - landscape cradle: phone rests on a bottom ledge, leans
//                 back on a plate, and butts against a left end stop so
//                 the antenna is always in the same place. A channel in
//                 the plate runs left-right directly behind the antenna.
//    2. slider  - bar in that channel with two 25 mm NFC tags (ON / OFF)
//                 in threaded pockets, each closed by a coin-screw cap, and
//                 an empty zone between them. A thumb tab
//                 rises above the top edge of the phone. ON and OFF are
//                 momentary: slide to a hard end stop and let go; two rubber
//                 bands (pins on the cradle, peg on the slider) pull it back
//                 to center, so no tag is ever left on the antenna.
//    3. stand   - desk base holding the cradle tilted back.
//    4. cap     - coin-slot screw cap (print 2). Unscrew with a coin to
//                 swap a tag; the cap sits flush with the slider face.
//
//  Phone orientation: screen facing you, phone TOP (camera end) on the
//  LEFT, buttons on the top edge, USB-C on the right end (low end stop leaves the port clear).
//
//  The channel is open toward the phone, so only the cap (cap_h) plus
//  ~0.65 mm of air separates each tag from the phone back.
//
//  Render one part:  openscad -D 'part="slider"' -o slider.stl nfc_slider_stand.scad
//
//  Cradle coordinates: X = along the phone's length (+X = right, seen from
//  the front), Y = up (0 = bottom edge of the phone), Z = 0 is the
//  cradle back (on the print bed), +Z points toward the phone/screen.
// =====================================================================

part = "print";   // "cradle" | "slider" | "cap" | "stand" | "assembly" | "print"
                     // "print" = every part laid out flat on one build plate

/* ---------------- Print layout ("print" mode) ---------------- */
bed_x   = 256;       // build plate size (Bambu A1 / P1 / X1 = 256 x 256)
bed_y   = 256;
bed_gap = 8;         // spacing between parts
slider_pos = 0;      // assembly preview: -1 = OFF, 0 = neutral, 1 = ON

/* ---------------- Phone ---------------- */
// Bare Pixel 6a: 152.2 x 71.8 x 8.9 mm. With a case, MEASURE the phone in
// its case and enter those numbers instead.
phone_l   = 152.2;
phone_w   = 71.8;
phone_t   = 8.9;
phone_cl  = 0.6;

// NFC antenna center, measured on the BACK of the phone (see README):
//   nfc_from_top    = distance down from the phone's top (camera) edge
//   nfc_side_offset = sideways offset from the phone's long centerline;
//                     positive = toward the button side (up, in landscape)
// The Pixel 6a antenna is in the upper-center of the back, just below the
// camera bar. 50 is a starting point: CALIBRATE IT, it matters most.
nfc_from_top    = 50;
nfc_side_offset = 0;

/* ---------------- Tags (coin-screw caps) ---------------- */
tag_d    = 25;
tag_t    = 1.0;      // measure your tags
tag_cl   = 0.2;
tag_floor= 1.2;      // slider plastic behind the tag (bed side)

// Coin-screw cap. The thread is a twisted off-center circle: a rounded,
// single-start thread that prints cleanly at 0.2 mm layers.
cap_h      = 2.0;    // cap thickness = plastic between tag and phone
thr_pitch  = 1.5;
thr_e      = 0.4;    // thread depth = 2 * thr_e
thr_cl     = 0.25;   // radial clearance; raise if the cap binds
coin_w     = 2.0;    // slot width (US quarter 1.75, nickel 1.95 mm)
coin_d     = 1.0;    // slot depth

// Slider travel between stops = how far a tag moves off the antenna. It
// must be far enough that the parked tag no longer reads (see README).
stop_pitch = 40;

/* ---------------- Structure ---------------- */
wall      = 2.6;
lip       = 0;       // overhang over the phone's front (screen) edge. Keep 0:
                     // with end stops on both sides the phone drops in from
                     // the front, and any overhang blocks it. The stand's
                     // tilt keeps the phone leaning back against the plate.
lip_t     = 2.0;     // bottom fence rises this far past the screen face
stop_h    = 18;      // height of the end stops (below the channel and the USB-C plug)
above     = 15;      // plate above the phone: label row + rubber-band row

floor_t  = 3.0;      // channel floor (back skin under the slider)
slider_h = tag_floor + tag_t + tag_cl + cap_h;   // 4.4
slider_w = 32;
slide_cl = 0.3;
slide_zc = 0.25;
recess   = 0.4;      // slider face sits this far below the plate face
end_len  = 6;        // slider length past each tag pocket
mast_w   = 10;       // stem joining the slider to the thumb tab
tab_w    = 20;
tab_h    = 10;
tab_fwd  = 3;        // tab sticks out this far in front of the screen

// Return-to-center rubber bands. Each band loops around an end anchor on
// the cradle and the anchor on the slider's stem, and is just taut at
// center: sliding one way stretches the far band, which pulls it back.
band_anchor = "pin"; // "pin"  = round posts with a cone head
                     // "hook" = stout rounded blocks with a 45 deg tab
                     //          around the top that the band hooks under
band_flat = 72;      // MEASURE: your band lying flat, end to end (half its loop)
band_r    = 3;       // pin / peg waist radius (6 mm posts: they print upright,
                     // so bending loads go across the layer lines)
band_zone = 4;       // waist height (room for both bands on the peg)
band_head = 1.2;     // 45 deg cone head that keeps the band on
hook_w    = 7;       // hook block along the band (X): the bending direction
hook_d    = 7;       // hook block across the band (Y)
hook_rr   = 1.2;     // corner radius (round corners don't cut the band)
hook_lip  = 1.2;     // 45 deg tab the band hooks under
hook_rim  = 0.6;     // flat rim on top of the tab

// Stand
tilt      = 68;      // degrees from horizontal
stand_w   = 110;     // across the phone (X)
stand_d   = 85;      // footprint depth
lift      = 8;       // cradle's bottom-back corner height above the desk
corner_u  = 24;      // and its distance back from the stand's front
base_t    = 6;
stand_cl  = 0.4;

$fn = 64;
eps = 0.01;

/* ---------------- Derived ---------------- */
pl = phone_l + 2*phone_cl;
pw = phone_w + 2*phone_cl;
pt = phone_t + phone_cl;

nfc_x = -phone_l/2 + nfc_from_top;          // phone top is at -X
nfc_y = phone_cl + phone_w/2 + nfc_side_offset;

slider_len = 2*stop_pitch + tag_d + 2*end_len;
pocket_d   = tag_d + 2*tag_cl + 0.4;
bore_z     = tag_floor + tag_t + tag_cl;               // thread starts here
cap_r      = pocket_d/2 + thr_e + 0.2;                 // male thread mean radius
bore_od    = 2*(cap_r + thr_e + thr_cl);
plate_t    = floor_t + slide_zc + slider_h + recess;
cradle_l   = pl + 2*wall;
plate_top  = pw + above;
cradle_h   = plate_t + pt + lip_t;
chan_hw    = slider_w/2 + slide_cl;                    // channel half-width
notch_hl   = stop_pitch + mast_w/2 + slide_cl;         // mast slot half-length
mast_x     = -nfc_x;   // mast offset on the slider, so the slot is centered on the cradle

band_y     = plate_top - 6;                            // band line (cradle Y)
band_pin_x = cradle_l/2 - 11;                          // anchors at +/- this X
band_z0    = plate_t + 0.6;                            // seat bottom (cradle Z)
is_hook    = band_anchor == "hook";
// seat outline the band wraps, its half-extents (seat / head) and perimeter
seat_hx    = is_hook ? hook_w/2 : band_r;
seat_hy    = is_hook ? hook_d/2 : band_r;
head_hx    = is_hook ? hook_w/2 + hook_lip : band_r + band_head;
head_hy    = is_hook ? hook_d/2 + hook_lip : band_r + band_head;
seat_perim = is_hook ? 2*(hook_w + hook_d) - 8*hook_rr + 2*PI*hook_rr : 2*PI*band_r;
// a loop around two identical convex seats d apart = 2d + one seat perimeter
function band_loop(d) = 2*d + seat_perim;
band_c     = 2*band_flat;                              // band's relaxed loop
band_ctr   = band_loop(band_pin_x)/band_c - 1;               // stretch at center
band_max   = band_loop(band_pin_x + stop_pitch)/band_c - 1;  // at full travel

echo(str("plate ", plate_t, " | cradle ", cradle_l, " x ", plate_top + wall, " x ", cradle_h,
         " | slider ", slider_len, " x ", slider_w, " x ", slider_h,
         " | antenna at X=", nfc_x, " Y=", nfc_y,
         " | cap bore OD ", bore_od, " (side wall ", (slider_w - bore_od)/2, ")"));
echo(str("BANDS (", band_anchor, "): stretch ", round(band_ctr*100), "% at center, ", round(band_max*100),
         "% at full travel | ideal band_flat ", round(band_loop(band_pin_x)/2/1.10), "-",
         round(band_loop(band_pin_x)/2/1.03), " mm"));
assert(band_ctr >= 0, "band_flat too long: band would be slack at center; use a shorter band");
assert(band_max <= 1.0, "band_flat too short: band would stretch past 100% at full travel");
assert((slider_w - bore_od)/2 >= 1.2, "slider too narrow for the cap thread; widen slider_w");
assert(cap_r - thr_e > pocket_d/2, "cap thread minor diameter must clear the tag pocket");
assert(band_anchor == "pin" || band_anchor == "hook", "band_anchor must be \"pin\" or \"hook\"");
assert(band_y + head_hy < plate_top - 1, "band anchors run off the top of the plate; raise `above`");
assert((cradle_l/2 - band_pin_x - head_hx) + (plate_top - band_y - head_hy) > 7.5,
       "band anchor clips the cradle's rounded corner; lower band_pin_x");
assert(band_y - seat_hy > pw + 3 + 2.25, "band line overlaps the OFF/ON labels; raise `above`");
assert(head_hx <= mast_w/2 + 0.5, "slider anchor is wider than the stem; shrink hook_w/hook_lip");
assert(nfc_y + chan_hw + 3 < pw, "channel runs past the top of the phone");
assert(stop_h < phone_cl + phone_w/2 - 7, "right end stop would block the USB-C plug; lower stop_h");
assert(nfc_y - chan_hw > stop_h, "end stop would block the channel; lower stop_h");

/* =====================================================================
   CRADLE  (print back-face down; no supports)
   ===================================================================== */
module cradle() {
    difference() {
        union() {
            translate([-cradle_l/2, -wall, 0]) cube([cradle_l, plate_top + wall, plate_t]);
            // bottom ledge (its front fence keeps the phone's bottom edge on it)
            translate([-cradle_l/2, -wall, 0]) cube([cradle_l, wall, cradle_h]);
            if (lip > 0)
                translate([-cradle_l/2, -eps, cradle_h - lip_t]) cube([cradle_l, lip + eps, lip_t]);
            // end stops: the left one locates the phone so the antenna lines
            // up; the right one keeps it from sliding out. Both stay low, so
            // the right one clears the USB-C port (centered on the end face).
            for (x = [-cradle_l/2, cradle_l/2 - wall])
                translate([x, -wall, 0]) cube([wall, stop_h + wall, plate_t + pt]);
            // rubber-band anchors
            for (s = [-1, 1]) translate([s*band_pin_x, band_y, plate_t - eps])
                band_anchor(band_z0 - plate_t + eps);
        }
        // slider channel, full length, open toward the phone
        translate([-300, nfc_y - chan_hw, floor_t]) cube([600, 2*chan_hw, plate_t]);
        // slot for the mast, from the channel out through the top edge.
        // Its ends are the hard stops at OFF and ON.
        translate([nfc_x + mast_x - notch_hl, nfc_y, -1]) cube([2*notch_hl, plate_top, plate_t + 2]);
        labels();
        // round the top corners
        for (s = [-1, 1]) translate([s*cradle_l/2, plate_top, -1])
            rotate(45) cube([10, 10, 2*plate_t + 2], center = true);
    }
}

module labels() {   // engraved just above the phone, beside the slot, below the band line
    ly = pw + 3;
    for (l = [["OFF", nfc_x + mast_x - notch_hl - 10], ["ON", nfc_x + mast_x + notch_hl + 8]])
        translate([l[1], ly, plate_t - 0.6]) linear_extrude(1)
            text(l[0], size = 4.5, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
}

module band_anchor(base) { if (is_hook) band_hook(base); else band_post(base); }

module rrect(w, d, r, h) {   // rounded rectangle slab, centered in XY
    linear_extrude(h) offset(r = r) square([w - 2*r, d - 2*r], center = true);
}

// Band hook: a stout rounded block. The band wraps its seat and hooks under
// a 45 deg tab around the top, which also pushes the band down into the
// seat. Root skirt spreads the load. Prints upright with no supports.
module band_hook(base) {
    top = base + band_zone;
    hull() {                                    // root skirt
        rrect(hook_w + 1, hook_d + 1, hook_rr + 0.5, eps);
        translate([0, 0, 0.5]) rrect(hook_w, hook_d, hook_rr, eps);
    }
    rrect(hook_w, hook_d, hook_rr, top + eps);  // pedestal + seat
    hull() {                                    // 45 deg tab
        translate([0, 0, top]) rrect(hook_w, hook_d, hook_rr, eps);
        translate([0, 0, top + hook_lip])
            rrect(hook_w + 2*hook_lip, hook_d + 2*hook_lip, hook_rr + hook_lip, eps);
    }
    translate([0, 0, top + hook_lip])
        rrect(hook_w + 2*hook_lip, hook_d + 2*hook_lip, hook_rr + hook_lip, hook_rim);
}

// Band post: a flared root skirt (spreads the load where a post would snap),
// a flange of height `base` that keeps the band off the surface, a filleted
// waist for the band, and a 45 deg cone head. Prints upright, no supports.
module band_post(base) {
    rh = band_r + band_head;
    f  = 0.6;                                   // waist fillet
    top = base + band_zone;
    rotate_extrude($fn = 48) polygon([
        [0, 0], [rh + 0.5, 0], [rh, min(0.5, base)], [rh, base],
        [band_r + f, base], [band_r, base + f],
        [band_r, top], [rh, top + band_head], [0, top + band_head]]);
}

/* =====================================================================
   SLIDER  (print bottom-down; same as installed orientation)
   ON tag at local -stop_pitch, OFF tag at +stop_pitch. Thumb tab to the
   RIGHT puts the ON tag on the antenna; LEFT = OFF; centered = neutral.
   Tags drop into threaded pockets on the phone-facing (top) side and
   are held by coin-screw caps. No print pause needed.
   ===================================================================== */
module thread(r, h) {   // right-hand helix: twisted off-center circle
    linear_extrude(h, twist = -360*h/thr_pitch, slices = ceil(h/thr_pitch*48), convexity = 4)
        translate([thr_e, 0]) circle(r, $fn = 96);
}

module cap() {   // print slot-side up
    difference() {
        intersection() {
            thread(cap_r, cap_h);
            // lead-in chamfer at the bottom
            cylinder(r1 = cap_r - thr_e, r2 = cap_r + thr_e + 0.6 + cap_h, h = cap_h + 0.6 + thr_e);
        }
        translate([0, 0, cap_h - coin_d + eps/2])
            linear_extrude(coin_d) square([2*cap_r - 3, coin_w], center = true);
    }
}

module slider() {
    mast_top = plate_top - nfc_y;               // local Y of the plate's top edge
    tab_z    = plate_t + pt + tab_fwd - floor_t; // tab reaches past the screen
    difference() {
        union() {
            translate([-slider_len/2, -slider_w/2, 0]) cube([slider_len, slider_w, slider_h]);
            translate([mast_x - mast_w/2, 0, 0]) cube([mast_w, mast_top + eps, slider_h]);
            // thumb tab above the plate's top edge
            translate([mast_x - tab_w/2, mast_top, 0]) cube([tab_w, tab_h, tab_z]);
            // rubber-band anchor; its seat lines up with the cradle anchors
            translate([mast_x, band_y - nfc_y, slider_h - eps])
                band_anchor(band_z0 - floor_t - slider_h + eps);
        }
        // tag pockets + threaded bores for the coin-screw caps
        for (s = [-1, 1]) translate([s*stop_pitch, 0, 0]) {
            translate([0, 0, tag_floor]) cylinder(d = pocket_d, h = tag_t + tag_cl + eps);
            translate([0, 0, bore_z]) thread(cap_r + thr_cl, cap_h + 1);
            translate([0, 0, slider_h - 0.5])    // entry chamfer
                cylinder(r1 = cap_r - thr_e + thr_cl, r2 = bore_od/2 + 0.5, h = 0.5 + eps);
        }
        // grip ridges on the front of the tab
        for (i = [-2:2]) translate([mast_x + i*3.5, mast_top + tab_h/2, tab_z])
            cube([1.2, tab_h + 1, 1.6], center = true);
    }
}

/* =====================================================================
   STAND  (side profile extruded across the width; prints base-down)
   Profile coords: u = depth (front -> back), v = height.
   Cradle point (Y, Z) lands at corner + R(tilt) * (Y + wall, Z).
   ===================================================================== */
function P(Y, Z) = [corner_u + cos(tilt)*(Y + wall) - sin(tilt)*Z,
                    lift     + sin(tilt)*(Y + wall) + cos(tilt)*Z];

y_sup = pw * 0.8;    // back support reaches this high up the cradle

module stand_profile() {
    B = P(-wall, 0);
    T = P(y_sup, 0);
    F = P(-wall, cradle_h + 2);
    difference() {
        polygon([[F[0], 0], [stand_d, 0], [stand_d, base_t], [T[0] + 10, T[1]], T, B, F]);
        // the cradle envelope
        translate([corner_u, lift]) rotate(tilt)
            translate([-stand_cl, -stand_cl]) square([400, 200]);
    }
}

module stand() {
    rotate([90, 0, 90]) translate([0, 0, -stand_w/2]) linear_extrude(stand_w) stand_profile();
}

function cradle_on_stand() =
    [[1, 0, 0, 0],
     [0, cos(tilt), -sin(tilt), corner_u + cos(tilt)*wall],
     [0, sin(tilt),  cos(tilt), lift     + sin(tilt)*wall],
     [0, 0, 0, 1]];

/* =====================================================================
   OUTPUT
   ===================================================================== */
module assembly() {
    color("dimgray") stand();
    multmatrix(cradle_on_stand()) {
        color("steelblue") cradle();
        color("orange") translate([nfc_x + slider_pos*stop_pitch, nfc_y, floor_t]) {
            slider();
            for (s = [-1, 1]) color("gold") translate([s*stop_pitch, 0, bore_z]) cap();
        }
        color("red", 0.6) translate([nfc_x, nfc_y, plate_t]) cylinder(d = 6, h = 0.3); // antenna mark
        %translate([-phone_l/2, phone_cl, plate_t]) cube([phone_l, phone_w, phone_t]);
    }
}

// All parts in print orientation, packed in two rows and centered on the bed.
//   row 1: cradle | stand (turned 90 deg)
//   row 2: slider | cap | cap
module print_layout() {
    g        = bed_gap;
    cap_or   = cap_r + thr_e;                         // cap outer radius
    stand_y0 = P(-wall, cradle_h + 2)[0];             // stand's front edge
    stand_dx = stand_d - stand_y0;                    // stand footprint once turned
    slid_top = plate_top - nfc_y + tab_h;             // slider tab tip (local Y)
    row1_h   = max(plate_top + wall, stand_w);
    W = max(cradle_l + g + stand_dx, slider_len + 2*g + 4*cap_or);
    H = row1_h + g + slider_w/2 + slid_top;
    echo(str("PRINT LAYOUT ", W, " x ", H, " mm on a ", bed_x, " x ", bed_y, " bed"));
    assert(W <= bed_x && H <= bed_y, "parts don't fit the bed: raise bed_x/bed_y or print in two plates");
    ox = (bed_x - W)/2;
    oy = (bed_y - H)/2;
    // [name, x, y, rotation about Z]; build_3mf.py reads these from the echo
    places = [
        ["cradle", ox + cradle_l/2,                   oy + wall,                 0],
        ["stand",  ox + cradle_l + g + stand_d,       oy + stand_w/2,            90],
        ["slider", ox + slider_len/2,                 oy + row1_h + g + slider_w/2, 0],
        ["cap",    ox + slider_len + g + cap_or,      oy + row1_h + g + cap_or,  0],
        ["cap",    ox + slider_len + 2*g + 3*cap_or,  oy + row1_h + g + cap_or,  0]];
    for (q = places) {
        echo(str("PLACE ", q[0], " ", q[1], " ", q[2], " ", q[3]));
        translate([q[1], q[2], 0]) rotate(q[3])
            if      (q[0] == "cradle") cradle();
            else if (q[0] == "stand")  stand();
            else if (q[0] == "slider") slider();
            else                       cap();
    }
}

if      (part == "cradle") cradle();
else if (part == "slider") slider();
else if (part == "cap")    cap();
else if (part == "stand")  stand();
else if (part == "print" || part == "plate") print_layout();
else assembly();
